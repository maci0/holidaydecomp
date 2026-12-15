# Provenance ledger

Append decisions and corrections with date, change, reason, evidence and validation scope. Keep current metrics in [STATUS.md](../STATUS.md).

## 2026-11-05 — reconstructed source restored

The separate repository initially carried the generator but omitted the generated reconstructed Pascal. The project owner requested the missing source and a decompilation tracker. Commit `19d1022` restored the tracked Pascal/project files, managed Rebrew stores, NE segment facts and cleanup preservation. Source-only and reference-dependent checks were reported separately.

Evidence: [source tree](../src/main), [cleanup test](../tools/test_project.py), [function store](../rebrew-functions.toml) and [status receipt](../status.json).

## 2026-11-05 — documentation and vault organized

The project owner requested a knowledge base like guild-rebrew and an Obsidian vault. The repository root is the vault; notes use ordinary relative links and one owner per topic. Local settings follow guild-rebrew's arrangement and remain ignored. Current source state is linked from the tracker, while historical notebooks are indexed without importing their old headline claims.

Validation: generated unit-map consistency, Markdown destination/anchor checks and idempotent vault-setting tests. Obsidian desktop rendering is not implied by those checks.

## 2026-11-05 — form source and resource build aligned

The project owner identified the missing forms. Readable layouts and an editable structured model now accompany the Pascal source, and the normal resource build consumes that model. The observed embedded `Icon.Data` value and standalone original application icon are omitted. Raw reference extraction remains a separate local research operation.

Evidence: [form model and callback index](../src/forms/README.md), [form codec tests](../tools/test_form_sources.py) and the subsequent current build receipt. Resource changes require a fresh measurement; earlier original-icon overlap is not reused.

## 2026-11-05 — address comment syntax tested

The project owner requested address comments using `//` if the old compiler accepted it. The pinned compiler rejected that syntax with Error 36; the brace-comment control compiled. The generator therefore emits `{ ADDRESS: MAIN 0x... }` from managed source bindings, with no identity invented for unbound helpers.

Evidence: [syntax receipt](evidence/comment-syntax.json), generator (`tools/gen_tree.py`, removed 2026-12-09), [annotation test](../tools/test_form_sources.py). NE layout metadata also makes zero-based indices and one-based segment numbers explicit.

## 2026-11-06 — thinterg grid readers 0:0x3ed1, 0:0x3f15

Landed bodies for ReadBoundedTileVisualVariant (G5510) and ReadBoundedTileOwnerId (G5514) following ReadBoundedStructureTileKind/3E0D/3E8D pattern: Integer params/result, signed guards, sentinel 0. Probe .scratch/probes/grid_readers.pas (unit BMATCHU) via tools/byte_match.py: 23/23 instructions, F1 1.00, 40-byte prefix (diff at grid address operand). Regenerated via tools/gen_tree.py patch, rebuilt, region 2 windows tail-matched. Tests: test_byte_match 17 ok, test_recovered_forms 15 ok, gen_tree --check ok.
## 2026-11-06 - baufen forwarders 1cff and 1d12 recovered

Recovered two empty scaffold stubs in BAUFEN via byte_match probes: RestoreBuildMenuCloseButton forwards to RestoreBuildMenuControlBitmap(1, A0) and ReleaseBuildRotationButton forwards to RestoreBuildRotationButton(A0). Both probes score shape F1 1.00 with full instruction agreement. Declarations retyped to single Pointer parameter on body evidence (les di,[bp+6], retf 4); callees retyped accordingly (RestoreBuildMenuControlBitmap to Word+Pointer, RestoreBuildRotationButton to Pointer). Changes made in tools/gen_tree.py and regenerated src/main/BAUFEN.PAS. Build passes (25435 lines, 192597 bytes code). Test suite shows 7 pre-existing native failures and no new failures vs clean tree.

Evidence: disassembly in .scratch/seg3.txt, probes .scratch/probe_1cff4.pas and .scratch/probe_1d12b.pas, build output bin/main/HOLIDAY.EXE.
## 2026-11-06 — AUKTION wrapper family re-probed

Probed native 5:0x3d25 (and twins 0x3d2f..0x3d89): 10-byte near thunks, push bp / mov bp,sp / push 1 / call 0x3cb1 / leave / ret. Current AUKTION.PAS already carries the hand-written bodies via gen_tree.py ({$F-} near, Proc5_3CB1(1)). Byte_match probes (.scratch/probe-3d25*.pas, tags seg5-3d25a..h) confirm shape: 5/6 instructions agree, prefix 3-6 bytes; the call operand is a near relative that differs by placement, and the Forms harness emits far calls. No generator change landed this round; the existing bodies remain the candidate. Validation: regen_build_compare segment 5 content 1,658B unchanged, test_synthetic_callers + test_form_sources pass (11 tests).

## 2026-11-06 — AUKTION 5:0x3e41 empty far frame landed

Probed native 5:0x3e41 (6 bytes, push bp / mov bp,sp / leave / retf 4): empty far frame with two unused Word parameters. Byte_match probe .scratch/probe-3e41.pas tag seg5-3e41final: shape F1 1.00, 4 of 4 instructions, 7-byte prefix. Generator note promoted from shape only to hand-written; Pascal body unchanged (already the correct empty far frame). Validation: build.sh clean, ne-compare segment 5, run_tests byte_match/synthetic/form_sources/project (32 tests).

## 2026-11-06 — AUKTION 5:0x3e3a empty far frame landed

Twin of 5:0x3e41, 7 bytes, same empty far frame. Probe .scratch/probe-3e3a.pas tag seg5-3e3afinal: shape F1 1.00, 4 of 4, 7-byte prefix. Same promotion. Validation: build.sh clean, run_tests (32 tests).
## 2026-11-06 - ANIM 0x6c5a and 0x6c8b recovered

Recovered two empty stubs in ANIM.PAS through tools/gen_tree.py: Proc17_6C5A (49 bytes, FAR retf 4, two Word params) and Proc17_6C8B (47 bytes, FAR retf, no params). Each clears the slot byte at +0x17 for I := 0 to $23 (PSlotArr22B(Slots), Pad[19] spelled B18) and zero-stores two Words at 0x6fce and 0x6ff2 (Pad6FCE[0] and Pad6FF2[0] via a local PWord6C cast). Probes in .scratch/probe6c5a and .scratch/probe6c8b scored shape F1 1.00 (17 of 17 instructions, 20-byte common prefix) with tools/byte_match.py against reference dfdfe07f7cc34cc1717c1a1419f2ab773a13d074e8bbcb0d33659c3e6575dd07; absolute data addresses remain wildcarded, so this is not a byte verdict. Whole-program rebuild via tools/regen_build_compare.py succeeded; ne-compare overlap unchanged at 197,998/672,992 bytes (segment 17 layout shifts with the new bodies, no segment became exact). tools/test_native_recovery.py failures (7) predate this change (verified by stash rerun); test_project.py passes after gen_status --measure.
Note: STATUS.md/status.json were refreshed with gen_status --measure to pass test_project.py; the refreshed measurement (197,998 bytes, rebuild 320,512) is lower than the committed baseline (213,642 bytes, rebuild 497,664) and does not reflect this change alone (local build environment difference). It is recorded honestly here, not as progress.
## 2026-11-06 — SOUND 20:0x0346 recovered

Sound unit native `MAIN 0x00140346` (132 bytes, 48 instructions) was an empty stub. Recovered as grid scan over MAP.G5514: outer I 0..$FA, inner J 0..$FA, if equal to first Byte formal then assign second. Tail calls DATWIN.Proc4_04B0(MAP.P6532) and UEBERMAP.Proc23_1624(1, 1, $F9, $F9, MAP.G723A). Byte_match probe matched instructions 0-33 (40 byte common prefix); whole-program build succeeds; status regenerated. Test suite: 7 pre-existing test_native_recovery failures unchanged (same set before change), test_project passes.

Evidence: `uv run --frozen python tools/byte_match.py --target 20:0x346 --source .scratch/cand0346c.pas`, `python3 tools/regen_build_compare.py`, source SOUND.PAS and generator tools/gen_tree.py.
## 2026-11-06 - HitTestOverviewControl body landed in UEBERMAP

Landed 23:0x02e9 in UEBERMAP.PAS via tools/gen_tree.py, regenerated with tools/regen_build_compare.py. Probe .scratch/cand-02e9.pas tag cand02e9c scores shape F1 0.97, 60 instructions against 56, 176 bytes against 164, enter 2 and retf 0xa exact, 32-byte common prefix. The four extra instructions are one les di, ptr [bp + 6] reload per grid access; the original reuses the A3 base with les di, ptr es:[di + 0x20e]. A2 is retyped from Byte to ShortInt because the original sign-extends it with cwde before shl ax, 3; Byte emits xor ah, ah instead. Body is Far1517(A0, A1, W0, W1, W2, W3) over F20E at F213, A2. Whole image ne-compare after: segment 23 content 41B, overall overlap 198082/672992 bytes; no byte-equality claim. Form tests pass.

## 2026-11-10 - merge work/holiday-micro-03-highscor into integrate/all

Kept both TPauseform bodies (PausebildClick and FormKeyDown as `Proc8_3BAC(Self)`), which main already carried; the only conflict was trailing whitespace on the FormKeyDown entry in `tools/gen_tree.py`, resolved to the line without it. Nothing dropped. Evidence: `git diff` of the conflict hunk, `tools/gen_tree.py` regenerated, `./build.sh`, `rebrew binary ne-compare --window 16` 198,445 bytes (unchanged), unittest suite with only the 7 known native failures plus the stale-status check.

## 2026-11-10 - merge work/holiday-micro-02-datwin into integrate/all (superseded)

Superseded: main already carries the 050B forwarder, 0697/06F1 projections, the TState4 fix (W408/W40A Integer pair) and the 074D writer with I5530/I5532 absolutes. The three `tools/gen_tree.py` hunks kept main's version, which contains the branch edits plus later work (TRecP L2C/B10F split, TView32C0, L6338 view); the branch only added a `.scratch` probe path to the 074D note, dropped because it names an untracked file. `rebrew-functions.toml` hunks differed only in `updated_at` timestamps; kept main's. Evidence: 3-way merge with conflicting hunks resolved to ours gives a tree identical to the previous integrate/all commit (`git diff HEAD --stat` empty), so build and tests are unchanged.

## 2026-11-10 - merge work/holiday-micro-07-map into integrate/all

Main already had the branch's code: StepOverviewVerticalScroll clamp body, DrawOverviewVerticalThumb signature, and direct StepOverviewVerticalScroll/StepOverviewHorizontalScroll lcalls in 216E and 28E5 with the Arm helpers removed. Conflicting note hunks for 20F2 and 216E kept main's shorter text (the branch versions added a `.scratch` probe path). Kept the branch's two non-conflicting notes: 200E records the `retf 4` / `les di,[bp+6]` retyping evidence, and 28E5 replaces main's stale note that still claimed the arms reuse Arm216E. Dropped the branch's STATUS.md/status.json (284,947-byte measurement from a 618,752-byte rebuild, not comparable) and its `updated_at` timestamps. Evidence: `./build.sh` and `rebrew binary ne-compare --window 16` 198,445 bytes (unchanged), unittest suite with only the 7 known native failures plus the stale-status check.

## 2026-11-10 - merge work/holiday-micro-09-dependencies into integrate/all

Main already integrated the branch's TRecP/TState4 record-layout regression and B10F guard (`tools/test_record_layout.py`, add/add conflict). The two files differed in one docstring line; kept the branch's `R.P112[107] at 0x223 => +0x17B`, since main's `R.P30[331]` names an index outside `P30: array[0..222]` and disagrees with the test's own probe source and expected-offset table. Evidence: `diff` of both stages, unittest suite with only the 7 known native failures plus the stale-status check, overlap unchanged at 198,445 bytes.

## 2026-11-10 - merge work/holiday-micro-05-sound into integrate/all (superseded)

Superseded: main already has 20:0x0D09 (LongInt absolute over G7050, ResetGlobals20 reading Pair0070[2]), 20:0x0D1C, and the 24BC volume / 2518 WAVEMIX bodies. The volume hunk kept main's `MAP.L6338`, the later reclassification of the 6338 slot as LongInt; the branch's `LongInt(MAP.P6338)` casts the retired Pointer view. The two note hunks kept main's condensed wording. Dropped the branch's status files and metadata timestamps. Evidence: 3-way merge with conflicting hunks resolved to ours gives a tree identical to the previous integrate/all commit, so build and tests are unchanged.

## 2026-11-10 - merge work/holiday-micro-04-option-start into integrate/all (superseded)

Superseded by main's "Integrate OPTION" commits: 12:0x04E2 (Proc3_35F0 on TRecP.L2C), 12:0x050B (Proc20_2453 on L2C), 0x0522/0x0583/0x054D byte setters, the 0534 copy, 0x0619 and the B10F carve are all present in `src/main/OPTION.PAS`. Conflicting hunks kept main's versions: TState4 W408/W40A Integer pair (branch still had `L408: LongInt`), `MAP.L6338 := A0.L2C` (branch wrote `MAP.P6338 := Pointer(...)` through the retired Pointer view), and main's setter notes. Dropped the branch's status files and metadata timestamps. Evidence: 3-way merge with conflicting hunks resolved to ours gives a tree identical to the previous integrate/all commit, so build and tests are unchanged.

## 2026-11-10 - merge work/holiday-micro-06-haus into integrate/all (superseded)

Superseded: main carries TFernseher tvimage X/Y forwarding and the tvleiimageMouseUp 9:2922 dispatch with the corrected outer else. The one conflicting body (in `tools/gen_tree.py`, `src/main/HAUS.PAS` and `tools/test_recovered_forms.py`) kept main's `Height := Integer(...)` restore, which uses the proven TControl.SetHeight call (virtual, retf 6); the branch still restored through the `UEBERMAP.Far17E1(..., Pointer(Self))` proxy that main's test now rejects. Evidence: 3-way merge with conflicting hunks resolved to ours gives a tree identical to the previous integrate/all commit, so build and tests are unchanged.

## 2026-11-10 - merge work/holiday-micro-08-auction-build into integrate/all (superseded)

Superseded: main already has Proc5_3E41 as the empty far frame popping two Words, the complete-virtual-extent check for a segment-final `retf` in `tools/byte_match.py`, and a chained-head resolver. Conflicts kept main's `chained_head_call_sites`/`internal_call_address_targets` in `tools/decompile.py`, which follows the whole loader chain to 0xFFFF; the branch resolves only the first far call. `tools/test_chained_head.py` on the branch is a strict prefix of main's (main adds the walk-through-non-call cases), and `tools/test_emit_chains.py` keeps main's counts (773 covered, 40 strict pairs) that the full walk produces. The `test_byte_match.py` hunk differs only in a docstring and comments around the same assertions; the 3e41 note kept main's wording without the branch's `.scratch` path. Evidence: 3-way merge with conflicting hunks resolved to ours gives a tree identical to the previous integrate/all commit, so build and tests are unchanged.

## 2026-11-10 - merge work/holiday-map-round-9 into integrate/all (superseded)

Superseded: main has the SetOverviewHorizontalThumb setter `(Value: Integer; var Obj: TOver23)` calling 281C, storing F1CA and calling 2785, exactly as the branch landed it. The `UEBERMAP.PAS` hunk is the neighbouring InitializeOverviewHorizontalScroll declaration, where main's `A2: Integer; var Obj: TOver23` replaces the branch's older `A2: Word; A3: Pointer`; the `gen_tree.py` hunk differs by a trailing tuple comma. Evidence: 3-way merge with conflicting hunks resolved to ours gives a tree identical to the previous integrate/all commit.

## 2026-11-10 - merge work/holiday-map-round-10 into integrate/all (superseded)

Superseded: main has both commits' content, the SetOverviewHorizontalThumb setter and the InitializeOverviewHorizontalScroll callers passing `A0^` for the `var TOver23` formal. The only conflict was a trailing tuple comma on the 25A8 entry in `tools/gen_tree.py`; kept main's. Evidence: 3-way merge with the conflicting hunk resolved to ours gives a tree identical to the previous integrate/all commit.

## 2026-11-10 - merge work/holiday-dependencies-round-14 into integrate/all (superseded)

Both sides reclassify the MAP 0x6338 slot from Pointer to LongInt. Kept main's form, `L6338: LongInt` with `P6338view: Pointer absolute L6338` for the two `BlockWrite(A0, P6338view, 4)` sites, already used by OPTION 12:0x0534 and SOUND 20:0x24BC. Dropped the branch's spelling, which keeps the name `P6338` and passes the LongInt to BlockWrite directly: an untyped `var` argument compiles to the same address push in both, so it is no better by bytes, and adopting it would rename every integrated use. No rebrew-data row names the slot. Evidence: `git grep P6338view\|L6338 HEAD` and the branch equivalent; 3-way merge with conflicting hunks resolved to ours gives a tree identical to the previous integrate/all commit.

## 2026-11-10 - merge work/holiday-micro-02-datwin-refresh into integrate/all

Kept the branch's 4:0x32C0 KleinbildMouseDown tail `TControl(PView32C0(Self)^.StoredFarPtr32C0).Refresh` and its TView32C0 comment naming the Refresh callee; dropped main's `Far22C6(PView32C0(Self)^.StoredFarPtr32C0^)`. The auto-merge had left both as duplicate keys in `_RECOVERED_METHOD_BODIES` (the later, main's, won). Both builds match all 52 non-call bytes of the 58-byte native body, but in main's build the far call is relocated to an empty local stub (`55 89 e5 c9 ca 04 00`), while in the branch's build it lands on a 19-byte body identical to native 30:0x22C6 (`5589e5c47e06065726c43d26ff5d48c9ca0400`), so the branch fixes the call operand. Whole-image overlap is unchanged at 198,445 bytes. Evidence: `.scratch/method_cmp.py THauptschirm KleinbildMouseDown 5 58` and `.scratch/call_target.py` against both builds, unittest suite with only the 7 known native failures plus the stale-status check.

## 2026-11-10 - merge work/holiday-haus-round-13 into integrate/all

Kept the branch's new TFernseher.tvleiimageMouseDown 9:0x288F body (main had an empty stub), its GetCursorPos (USER ordinal 17) import through WinProcs/WinTypes in HAUS's implementation uses, and its test. The tvleiimageMouseUp `Height :=` setter was already in main. Two fixes were needed:

- The branch tip does not compile: `PPoint9 = ^TPoint` sat in HAUS's interface type block, where WinTypes is not in scope (`HAUS.PAS(55): Error 19: Undefined type in pointer definition (TPoint)`, reproduced by building the branch tip alone). Moved `PPoint9` into the method's local `type` declaration, which also replaces the branch's inert `tvleiimageMouseDown_retired_local` key.
- Native pushes `[bp+0xc]` (X) and then `[bp+0xa]` (Y) before `lcall 1939`, so the call is `HandleMonitorTitleMouseDown(X, Y)`, matching the sibling `HandleMonitorImageMouseDown(X, Y)` and `HandleMonitorTitleMouseUp(X, Y)` handlers. The branch had `HandleMonitorTitleMouseDown(Y, X)`. Corrected it in the generator and in the branch's test; the rebuilt push order now matches native.

The body is a weak byte match, 16 of 147 bytes: the `PChar(Self) + offset` spelling reloads Self for every field where native uses one `les di`, and the longer body turns the short-circuit `jl` exits into `jge`/`jmp` pairs. Whole-image overlap went from 198,445 to 198,465 bytes. Evidence: `.scratch/method_cmp.py TFernseher tvleiimageMouseDown 10 147`, `./build.sh`, `rebrew binary ne-compare --window 16`, unittest suite with only the 7 known native failures plus the stale-status check.

## 2026-11-10 - status and metadata after merging the 13 blocked branches

Refreshed `rebrew-functions.toml` with `tools/gen_rebrew_functions.py` (21 rows from stub to candidate notes, from earlier lane merges plus 9:0x288F) and regenerated STATUS.md/status.json with `tools/gen_status.py --measure` after a fresh `./build.sh`. Overlap in exact 16-byte windows: main 197,998 bytes (same-offset 9,133, rebuild 320,512); integrate/all before these 13 merges 198,445; after 198,465 of 672,992 (same-offset 9,125, rebuild 321,536). The only change among the 13 that moved the overlap is the 9:0x288F body (+20 bytes); same-offset bytes fell by 79 because that body grows the image. Suite: 130 tests, the 7 known `test_native_recovery.py` failures, no others; ruff, metadata, status, forms and docs checks pass.

## 2026-11-10 - bump rebrew 6.20.0 to 6.30.0

Pinned `rebrew==6.30.0` in `pyproject.toml` (requirement and `[tool.uv.sources]` wheel URL), relocked with uv 0.13.6 (`uv lock`: rebrew 6.24.0 to 6.30.0, typer 0.27.3 to 0.29.0, new transitive pydantic, pydantic-core, pyyaml, annotated-types, typing-extensions, typing-inspection), and updated the README version line. Latest release per `gh release list -R maci0/rebrew` (v6.30.0, 2026-11-10). Regenerated STATUS.md/status.json after a fresh `./build.sh`: overlap 198,465 of 672,992 bytes, same-offset 9,125, rebuild 321,536, identical to the 6.20.0 merge result, so the bump moved no measurement. Suite: 130 tests, 1 failure (`test_build_menu_keyboard_binds_its_native_receiver_helper`, one of the 7 known baseline failures); the other 6 now pass with the uncommitted `tools/test_native_recovery.py` edits in the tree, so their change is not attributed to the bump.

## 2026-11-10 - bump rebrew 6.30.0 to 6.31.0

Pinned `rebrew==6.31.0` in `pyproject.toml` (requirement and wheel URL), relocked with uv 0.13.6 (`uv lock`: only rebrew changed), updated the README version line. Latest release per `gh release list -R maci0/rebrew` (v6.31.0, 2026-11-10). After a fresh `./build.sh` and `tools/gen_status.py --measure`: overlap 198,465 of 672,992 bytes, same-offset 9,125, rebuild 321,536, identical to 6.30.0. Suite: 130 tests, 1 failure (`test_build_menu_keyboard_binds_its_native_receiver_helper`), same as under 6.30.0.

## 2026-11-12 - bump rebrew 6.31.0 to 6.32.1

Pinned `rebrew==6.32.1` in `pyproject.toml` (requirement and wheel URL), relocked with uv 0.13.6 (`uv lock`: only rebrew changed), updated the README version line. Latest release per `gh release list -R maci0/rebrew` (v6.32.1, 2026-11-11). After a fresh `./build.sh` and `tools/gen_status.py --measure`: overlap 198,465 of 672,992 bytes, same-offset 9,125, rebuild 321,536, identical to 6.31.0. Suite: 130 tests, 1 failure (`test_build_menu_keyboard_binds_its_native_receiver_helper`), same as under 6.31.0.

## 2026-11-12 - rectangle flags and signed record predicates

G04 reviewed the 90 initially empty AUKTION/SEG24 bindings on `work/hd-g04`.
Recovered SEG24 004d (15/15 raw probe bytes), 005c (15/15), 03cc (27/27), and
03e7 (33/34, ENTER reserves six bytes rather than two). Each procedure has its
own commit and measurement in [findings](findings.md). These are isolated probe
results, not managed EXACT verdicts or whole-image equality. Nine native no-ops
were retained; all 77 remaining stubs have address-specific ABI/provider
blockers in the same findings entry. No other Pascal unit changed.

The frozen Delphi build succeeds. Ruff, the 15 patch-generator tests, metadata
freshness and docs checks pass. The final full suite ran 130 tests with eight
failures and one skip: seven native subtest failures also reproduced with the
unchanged af155c0 SEG24 baseline, plus the expected generated status-freshness
failure. A final native-only run after the last build reproduces the same seven
failures. STATUS.md and status.json were restored for coordinator regeneration.
Kuna rejects the NE file; signature scanning has no installed signatures.
No gameplay check or whole-file equality is claimed.

## 2026-11-12 - shared rectangle blits

Recovered five additional SEG24 procedures with genuine stock VCL/GDI calls:
011d (100 bytes, 36 normalized instructions), 04ed (101/37), 05d6 (144/52),
08cb (141/52), 01dc (198/70). Each complete isolated probe matches every
normalized instruction; calls differ, so none is raw equality. The two
conditional bitmap layouts, square extent and signed percentage arithmetic
remain distinct. Individual commits, native providers and commands are recorded
in [findings](findings.md). Initial routine-analysis labels for the remaining
stubs were corrected to a worklist, not accepted blockers.

## 2026-11-12 - logical data and whole-object dispatch

Committed logical iterated-segment expansion and complete internal call-chain
walks as separate tooling fixes with real-loader and malformed-input tests.
DGROUP expands 11641 stored bytes to 19074 logical bytes; data extraction and a
fresh 329216-byte build succeed. The seven baseline native assertions still
fail, unchanged. Updated the stale chain census after the map resolved 196
additional chains; all three byte-emission regression tests pass.

Recovered 24:19c0 (23 bytes / ten instructions), 24:00ba (42/17), 24:00e4
(50/21), and auction 5:24f1 (21/8), 5:35ee (36/14), 5:38f8 (84/24).
Complete probes agree outside documented call/data operands. Object dispatch
uses the whole receiver, VMT at +9, with no duplicated explicit Self argument;
addressless forwarding support remains uninstantiated and smart-linked away.
Native providers, storage extents, compiler receipts and limits are in
[findings](findings.md). No function match verdict is inferred from these notes.

## 2026-11-12 - segment 24 dispatch continuation 4

Recovered the individually committed 24:06fe, 24:06c7, 24:0958, 24:07fa entries using native-derived whole-object views. Complete isolated results, two bounded compiler gaps, actual callee/slot assertions and per-procedure build/test receipts are recorded in [findings](findings.md). No linked equality or stored byte verdict is inferred.

## 2026-11-12 - segment 24 dispatch continuation 8

Recovered the individually committed 24:0998, 24:0666, 24:0797, 24:1c1b entries using native-derived whole-object views. Complete isolated results, two bounded compiler gaps, actual callee/slot assertions and per-procedure build/test receipts are recorded in [findings](findings.md). No linked equality or stored byte verdict is inferred.

## 2026-11-12 - segment 24 dispatch continuation 11

Recovered the individually committed 24:0431, 24:0f10, 24:0e21 entries using native-derived whole-object views. Complete isolated results, two bounded compiler gaps, actual callee/slot assertions and per-procedure build/test receipts are recorded in [findings](findings.md). No linked equality or stored byte verdict is inferred.

## 2026-11-12 - segment 24 large controls 3

Recovered 24:0aec, 24:0fe3, 24:13b0, each in its own build-verified commit. Complete-body comparisons and all actual call/import bindings are documented in [findings](findings.md); direct-call operands remain layout dependent.

## 2026-11-12 - segment 24 large controls 5

Recovered 24:15f7, 24:19d7, each in its own build-verified commit. Complete-body comparisons and all actual call/import bindings are documented in [findings](findings.md); direct-call operands remain layout dependent.

## 2026-11-12 - auction selection and bounds

Recovered 5:08AC, 5:01D4 and 5:2AD7, one procedure per commit. Native signed table indexing, existing DS backing views and actual timer/callee signatures are retained. Complete isolated comparisons and main build receipts are in [findings](findings.md).

## 2026-11-12 - auction display and animation

Recovered 5:0476, 5:0221, 5:05A3 and 5:15EF, each in its own build-verified commit. Full Detailed-MAP bounded isolated bodies agree after explicit address/call exclusions. Existing storage ownership and native timer/bitmap transitions are preserved; measurements are in [findings](findings.md).

## 2026-11-12 - auction continuation 25f4

Recovered 5:3c90, 5:2449, 5:2506, 5:25f4, one procedure per build-verified commit. Native storage, stack cleanup and actual called interfaces are retained. Detailed-MAP bounded comparisons and exclusions are documented in [findings](findings.md).

## 2026-11-12 - auction continuation 2ecc

Recovered 5:361f, 5:1973, 5:1c4d, 5:2ecc, one procedure per build-verified commit. Native storage, stack cleanup and actual called interfaces are retained. Detailed-MAP bounded comparisons and exclusions are documented in [findings](findings.md).

## 2026-11-12 - auction continuation 2b9f

Recovered 5:1ce0, 5:2208, 5:33d0, 5:2b9f, one procedure per build-verified commit. Native storage, stack cleanup and actual called interfaces are retained. Detailed-MAP bounded comparisons and exclusions are documented in [findings](findings.md).

## 2026-11-12 - auction continuation 3079

Recovered 5:2b24, 5:2c18, 5:2c62, 5:3079, one procedure per build-verified commit. Native storage, stack cleanup and actual called interfaces are retained. Detailed-MAP bounded comparisons and exclusions are documented in [findings](findings.md).

## 2026-11-12 - auction continuation 394c

Recovered 5:34a2, 5:2d67, 5:2f4e, 5:394c, one procedure per build-verified commit. Native storage, stack cleanup and actual called interfaces are retained. Detailed-MAP bounded comparisons and exclusions are documented in [findings](findings.md).

## 2026-11-12 - final auction group 4

Recovered 5:3d93, 5:3cb1, 5:3a68, 5:3b7c, one native procedure per build-verified commit. Current external Word ABIs remain unchanged; explicit local views preserve real argument values. Complete code extents, six bounded compiler gaps and timer fixtures are recorded in [findings](findings.md).

## 2026-11-12 - final auction group 8

Recovered 5:3dd0, 5:08e7, 5:190d, 5:0c82, one native procedure per build-verified commit. Current external Word ABIs remain unchanged; explicit local views preserve real argument values. Complete code extents, six bounded compiler gaps and timer fixtures are recorded in [findings](findings.md).

## 2026-11-12 - final auction group 13

Recovered 5:0dde, 5:1940, 5:1b77, 5:26e4, 5:1e23, one native procedure per build-verified commit. Current external Word ABIs remain unchanged; explicit local views preserve real argument values. Complete code extents, six bounded compiler gaps and timer fixtures are recorded in [findings](findings.md).

## 2026-11-12 - native object ownership 5

Migrated 24:00B3, 24:00BA, 24:00E4, 24:0116, 24:011D, one reviewed native source claim per build-verified commit. Canonical old-object methods, constructor ABI, actual VMT providers and required static base-call compatibility are measured in [findings](findings.md); support remains addressless and unmatched.

## 2026-11-12 - native object ownership 10

Migrated 24:003E, 24:0002, 24:02A2, 24:01DC, 24:0181, one reviewed native source claim per build-verified commit. Canonical old-object methods, constructor ABI, actual VMT providers and required static base-call compatibility are measured in [findings](findings.md); support remains addressless and unmatched.

## 2026-11-12 - native object ownership 15

Migrated 24:05D6, 24:0725, 24:0559, 24:072C, 24:19C0, one reviewed native source claim per build-verified commit. Canonical old-object methods, constructor ABI, actual VMT providers and required static base-call compatibility are measured in [findings](findings.md); support remains addressless and unmatched.

## 2026-11-12 - native object ownership 20

Migrated 24:1930, 24:08CB, 24:0958, 24:0998, 24:083B, one reviewed native source claim per build-verified commit. Canonical old-object methods, constructor ABI, actual VMT providers and required static base-call compatibility are measured in [findings](findings.md); support remains addressless and unmatched.

## 2026-11-12 - native object ownership 25

Migrated 24:0AEC, 24:191B, 24:1922, 24:1929, 24:09EB, one reviewed native source claim per build-verified commit. Canonical old-object methods, constructor ABI, actual VMT providers and required static base-call compatibility are measured in [findings](findings.md); support remains addressless and unmatched.

## 2026-11-12 - native object ownership 30

Migrated 24:04ED, 24:0552, 24:0431, 24:039D, 24:0316, one reviewed native source claim per build-verified commit. Canonical old-object methods, constructor ABI, actual VMT providers and required static base-call compatibility are measured in [findings](findings.md); support remains addressless and unmatched.

## 2026-11-12 - G04 final lane audit

Closed the original 77-entry continuation list: all 81 initial non-no-op identities have candidate bodies, with nine genuine native no-ops retained. Completed thirty guarded native ownership transitions, including eleven constructors/destructors. Final isolated AUKTION checks verify 665 actual call targets and eleven initialized data regions; six caller code-generation gaps and the stock loader's $40/0 mode difference remain explicit. Whole-suite verification has the seven established native failures, intentional stale-status failure and one missing legacy-fixture skip, with no new failures. Metadata and form checks pass. Commands, hashes, source extents, compatibility support and runtime limits are recorded in [findings](findings.md).
## 2026-11-12 — DATEN flag initializer

Recovered `2:2FA9` through the generator, retaining the native signed-byte loop and flag index 22. Isolated Delphi probe: 13/13 instructions, F1 1.00, 21/37 prefix; complete non-address bytes and the +22 displacement relationship checked. Whole build succeeds but the procedure is unlinked. Native suite has seven failures reproduced with the unchanged baseline; status freshness is also expected to fail while coordinator-owned status stays untouched. See [findings](findings.md#daten-flag-initializer-2026-11-12).

## 2026-11-12 — DATEN flag file I/O pair

Recovered `2:2FCE` and `2:2FEA` with file-reference arguments and 24-byte buffers. Both complete probes have 15/15 instructions, F1 1.00 and 9/28 prefixes; non-operand bytes checked independently. The `{$I+}` writer control adds an I/O-test call absent in the native; local `{$I-}` retains the native error-check behavior. Whole builds succeed, but no native linked verdict is claimed. See [findings](findings.md#daten-flag-block-writer-2026-11-12).

## 2026-11-12 — DATEN flag switch and selection refresh

Recovered `2:2BC4` and `2:2C20` after reviewing callee bodies and rejecting same-offset candidates with incompatible near returns and stack cleanup. Probes match 10/10 and 6/6 instructions respectively; complete non-operand bytes checked. Whole builds succeed. Scope remains source candidates, with no promoted raw verdicts. See [findings](findings.md#daten-flag-switch-2026-11-12).

## 2026-11-12 — withdraw encoded-data reset association

Withdrew the `2:0F96` candidate after the coordinator reported iterated NE initialization data. The probe's instruction shape was valid, but the DataVal view used encoded offsets and did not establish the native storage operands. Restored the stub and removed the now-unused DATEN/DataVal edge through the generator; refreshed managed metadata. The loader correction belongs to another lane. [Correction and exact addresses](findings.md#correction-byte-reset-requires-expanded-initialized-data-2026-11-12).

## 2026-11-12 — DATEN wrappers 15D2, 169D and 1715

Recovered the three four-byte forwarders to native empty `24:0725` followed by sound 9. Complete callee bytes and original atype-2 chains establish both providers. The two-Word source API keeps argument values but lowers to two pushes rather than LES/PUSH ES/PUSH DI: 25 compiled bytes versus 24 native, actual wrapper shape F1 0.7368. An unrelated library routine selected by the automatic shape search is explicitly rejected as the source measurement. Whole builds and tool tests pass.

## 2026-11-12 — DATEN wrappers 17F0 through 1919

Recovered `17F0`, `1808`, `1820`, `1919` with their chain-bound segment-24 empty callees and sound codes 8, 10, 9, 9. The same measured pointer-load codegen gap remains; complete parameter cleanup and both provider identities are preserved. Each procedure has its own build, test and source commit; no byte verdicts were promoted.

## 2026-11-12 — recover indexed grid reader and related procedures

Recovered source through the generator after complete native review; latest identity `0:3D54`. Whole builds and byte-match tool tests pass. Probe scope and excluded operands are recorded in [findings](findings.md); isolated agreement is not a native linked verdict.

## 2026-11-12 — recover buffer record initialization and related procedures

Recovered source through the generator after complete native review; latest identity `2:3006`. Whole builds and byte-match tool tests pass. Probe scope and excluded operands are recorded in [findings](findings.md); isolated agreement is not a native linked verdict.

## 2026-11-12 — write record buffer state and related procedures

Recovered source through the generator after complete native review; latest identity `2:3EE7`. Whole builds and byte-match tool tests pass. Probe scope and excluded operands are recorded in [findings](findings.md); isolated agreement is not a native linked verdict.

## 2026-11-12 — release the three screen buffers and related procedures

Recovered source through the generator after complete native review; latest identity `2:0765`. Whole builds and byte-match tool tests pass. Probe scope and excluded operands are recorded in [findings](findings.md); isolated agreement is not a native linked verdict.

## 2026-11-12 — release graphic and hide form and related procedures

Recovered source through the generator after complete native review; latest identity `0:3CEC`. Whole builds and byte-match tool tests pass. Probe scope and excluded operands are recorded in [findings](findings.md); isolated agreement is not a native linked verdict.

## 2026-11-12 — stock WinProcs memory helpers

Reviewed complete native bodies and KERNEL imports for 0:3F59, 0:3F7B and 0:3FAC. A fresh compiler probe and same-invocation map identify a matching 117-byte stock WinProcs contribution. Retired the incorrect source claims with digest guards, removed duplicate scaffold bodies and recorded LIBRARY origin through the owner API. Original provider attribution remains unresolved; no game progress or raw verdict is claimed. Metadata refresh now preserves reviewed library origin, with a rejecting regression test. See [findings](findings.md#stock-winprocs-globalallocptr-2026-11-12).

## 2026-11-12 — enable controls when dialogs allow and related procedures

Recovered source through the generator after complete native review; latest identity `2:2A0C`. Whole builds and byte-match tool tests pass. Probe scope and excluded operands are recorded in [findings](findings.md); isolated agreement is not a native linked verdict.

## 2026-11-12 — advance animation timer on panel input and related procedures

Recovered source through the generator after complete native review; latest identity `0:39B7`. Whole builds and byte-match tool tests pass. Probe scope and excluded operands are recorded in [findings](findings.md); isolated agreement is not a native linked verdict.

## 2026-11-12 — clear the tile state and refresh views and related procedures

Recovered source through the generator after complete native review; latest identity `2:122F`. Whole builds and byte-match tool tests pass. Probe scope and excluded operands are recorded in [findings](findings.md); isolated agreement is not a native linked verdict.

## 2026-11-12 — restore the application and control group and related procedures

Recovered source through the generator after complete native review; latest identity `2:2A5A`. Whole builds and byte-match tool tests pass. Probe scope and excluded operands are recorded in [findings](findings.md); isolated agreement is not a native linked verdict.

## 2026-11-12 — draw the pressed control caption and related procedures

Recovered source through the generator after complete native review; latest identity `2:1432`. Whole builds and byte-match tool tests pass. Probe scope and excluded operands are recorded in [findings](findings.md); isolated agreement is not a native linked verdict.

## 2026-11-12 — draw the text insertion caret and related procedures

Recovered source through the generator after complete native review; latest identity `2:172F`. Whole builds and byte-match tool tests pass. Probe scope and excluded operands are recorded in [findings](findings.md); isolated agreement is not a native linked verdict.

## 2026-11-12 — initialize screen buffers and control pointers and related procedures

Recovered source through the generator after complete native review; latest identity `2:064A`. Whole builds and byte-match tool tests pass. Probe scope and excluded operands are recorded in [findings](findings.md); isolated agreement is not a native linked verdict.

## 2026-11-12 — load the fixed-width record table and related procedures

Recovered source through the generator after complete native review; latest identity `2:36F8`. Whole builds and byte-match tool tests pass. Probe scope and excluded operands are recorded in [findings](findings.md); isolated agreement is not a native linked verdict.

## 2026-11-12 — initialize the fixed-width event table and related procedures

Recovered source through the generator after complete native review; latest identity `2:3AB4`. Whole builds and byte-match tool tests pass. Probe scope and excluded operands are recorded in [findings](findings.md); isolated agreement is not a native linked verdict.

## 2026-11-12 — preserve the native control receiver while saving and related procedures

Recovered source through the generator after complete native review; latest identity `2:0799`. Whole builds and byte-match tool tests pass. Probe scope and excluded operands are recorded in [findings](findings.md); isolated agreement is not a native linked verdict.

## 2026-11-12 — read the native text configuration and related procedures

Recovered source through the generator after complete native review; latest identity `2:000E`. Whole builds and byte-match tool tests pass. Probe scope and excluded operands are recorded in [findings](findings.md); isolated agreement is not a native linked verdict.

## 2026-11-12 — write the native map buffers and related procedures

Recovered source through the generator after complete native review; latest identity `0:0243`. Whole builds and byte-match tool tests pass. Probe scope and excluded operands are recorded in [findings](findings.md); isolated agreement is not a native linked verdict.

## 2026-11-12 — mode dispatch and start-screen restore

Recovered 2:2C8B and 2:25DC after closing their constructor segments from code relocations and class names, independently of iterated DGROUP. Whole builds and matching-tool tests pass. Complete probe comparisons retain the two measured forwarding gaps; no raw linked verdict is recorded. The local filename ABI view costs four stack bytes and remains explicit until the foreign declaration is typed. See [findings](findings.md).

## 2026-11-13 — reviewed foreign return ABIs

Recovered 2:1129, 2:14C1, 2:14F7 and 2:1931 after reading the foreign callees' complete bytes and resolving Pointer, Boolean AL and LongInt DX:AX contracts. Local stack-only callable views keep their providers unchanged. All four caller candidates build and have measured instruction/CFG receipts; their source providers still contain unrecovered bodies, and no linked match or gameplay-completeness claim is made. See [findings](findings.md) for each gap and the exact scope.

## 2026-11-13 — complete lane frontier review

Reconciled all 79 initial empty definitions: 52 recovered bodies, three stock library identities, three measured native empty bodies and 21 documented/managed blockers. The remaining twenty data procedures require the canonical expanded logical owner; the other entry is program startup outside these units. Confirmed the iterated-data representation defect and independent-cell aliasing counterexample without changing the loader. Every implemented procedure has its build, measured probe scope and follow-up recorded in [findings](findings.md). STATUS artifacts are regenerated only for local validation and restored before commits for integration to regenerate.

## 2026-11-13 — resume against expanded logical data

Applied the two authorized shared fixes, preserving G04's conflict text in findings. Regenerated DataVal at 19,074 logical bytes and resumed from the smallest callback. Typed views share existing storage; the first linked callback's operand is verified against the complete byte pool. Findings distinguish the historical blockers from this resumed work.

## 2026-11-13 — logical mode tables and first form show

Recovered 2:2B4C, 2:2BE1 and 0:2254 using canonical zero-allocation views over expanded DGROUP. Complete linked measurements verify pool-relative operands and preserve the four-byte foreign receiver forwarding gap in 2:2BE1. The other two bodies agree outside explicit address operands. Builds and matching tool checks pass; see [findings](findings.md).

## 2026-11-13 — orientation, categories and transition dispatch

Recovered 2:254D, 2:2493, 2:26FA and 2:2820 after logical owner and callee/VMT review. The category return agrees outside data operands; the three transition/refresh bodies retain measured forwarding differences. Expanded VMT fixup chains resolve the actual draw provider rather than encoded selector words. Whole builds and matching tool checks pass, with foreign source ABI limitations kept explicit in [findings](findings.md).

## 2026-11-13 — arithmetic, membership and name buffers

Recovered 2:0FAA, 2:129E, 2:1AE2, 2:08D7 and 2:0414 from logical owners and complete native bodies. The two growth routines and name loader agree outside address operands; the score and control reader retain explicitly measured ABI/codegen changes. The compact control set is three bytes plus alignment padding. Full string spans and all existing pool bytes are retained. Builds and matching tool checks pass; see [findings](findings.md).

## 2026-11-13 — state streams, event timing and setup

Recovered 2:0B02, 2:0D4C, 2:3084 and 0:17BC after complete native span, record, callee and logical-cell review. Both 27-span streams and the 1759-byte setup validator agree outside address operands; the event scheduler retains measured foreign argument-setup expansion. Logical flags share one initialized pool, with no copied storage. Builds, matching tool checks and documentation checks pass; see [findings](findings.md).

## 2026-11-13 — complete reader, timer and native startup

Recovered the 111-span main reader, complete timer Tag machine and native HOLIDAY program block. The reader agrees outside address operands; timer retains a measured 47-byte expansion; startup retains only the three explicit pool touches beyond its 512 native bytes. VMT class names, native module imports, shared MAP output slots and the complete logical initialized pool are checked independently. Removed five eager form creations absent from native startup, and kept the dynamically unreachable credit layout in a separate compile-only test fixture. The initial 79 identities now contain 73 candidate bodies, three stock helpers and three native empties, with no active lane blockers. See [findings](findings.md) for measurements and remaining foreign-provider limits.

## 2026-11-13: integrate work/hd-g01

Merged into `integrate/all2` after work/hd-g04. Conflicts: `tools/gen_tree.py` method locals/bodies and the unit `uses` hook kept both lanes (G04 Auktion/Sabo entries plus G01 Hintergrund/DummyForm; WinTypes for unit 5 and Dialogs for unit 0); `tools/test_emit_chains.py` kept the merged G04 counts (969 covered, 20 pairs, 23 siblings); `tools/test_logical_segments.py` took G01's superset (typed constant-pool view test). The merged tree failed to compile because G04 retyped SEG24 entries (`Proc24_0116/05D6/07FA/08CB/19C0` to `(Pointer; var)`) and `AUKTION.ScheduleAuction` to `(Selector, Amount: LongInt)` while G01's DATEN callers passed split words. Rewrote those nine DATEN calls to the typed forms and dropped the unused `TPointerWords2`/`TWordPair2` local types. Native evidence: 2:1432 and 2:152D push `[bp+0Ch]`, `[bp+0Ah]`, then `les di,[bp+6]; push es; push di` (the typed form; the `Seg/Ofs` form emits a second `les`), and 2:3084 pushes each LongInt field after one address computation (`push es:[di+1Ah]; push es:[di+18h]`). `DATEN` calls to `Proc24_0958/0998` keep G01's function-pointer shortcut. Gate: `./build.sh`, `gen_tree.py --check`, unit tests with only the known native and status failures.
## 2026-11-12 - data-window button callback

Recovered THauptschirm.ButtonImageClick at 4:0x1946 from the original segment fixup to DATEN.Proc2_2C20. Fresh Delphi build passes; complete callback comparison agrees on 8/12 raw bytes, with four far-call operand differences. Recovered-form tests pass. No stored byte verdict claimed; status snapshots are left for integration. Kuna rejects the NE input (details in findings).

## 2026-11-12 - animation sort-entry writer

Recovered near Proc17_3083 using the existing SortSlots17 table and Pad7004 backing span at +$38. Isolated near probe: 55 bytes, 22/22 instruction shapes, F1 1.00, 7/55 raw byte prefix; the exported control has the wrong far return. Full build and 18 recovered-form tests pass. Production retention remains unverified while 30BA is empty; no stored byte verdict or startup root added.

## 2026-11-12 - bounded animation slot initializer

Recovered Proc17_0153's first-free slot initialization over $24..$2E, with two LongInt arguments replacing four Word placeholders at the same stack width. Isolated Delphi probe: 207 bytes, 60/60 instruction shapes, F1 1.00, raw prefix 20/207. The 19 recovered-form tests pass. Absolute operand placement and production retention still need verification; no match verdict assigned.

## 2026-11-12 - animation dispatch wrapper

Recovered Proc17_2C04 with its LongInt argument and Boolean return; preserved ten argument bytes. The native relocation chain resolves the forwarded call to 17:0x0324. Branch-form probe matches 17/17 instruction shapes, 45/55 raw bytes, with only DS/far-call operand differences. Locked full build and 20 recovered-form tests pass. No raw or managed byte verdict assigned.

## 2026-11-12 - guarded form show

Recovered Proc4_0480 through the existing P6612 receiver view. Native helper 30:0x56E1 matches compiled TForm.Show over its complete 29 bytes except far-call operands; rejected TControl.Show, which has a different callee despite identical wrapper shape. Wrapper: 11/11 shapes, 22/30 raw bytes, only DS/call operand differences. Locked build and 21 recovered-form tests pass.

## 2026-11-12 - application minimize forwarder

Recovered Proc4_049E using Application.Minimize. The entire 90-byte native helper matches the compiled method outside direct far-call operands. Wrapper: 8/8 shapes and 12/18 raw bytes, with only DS/call operand differences. Locked build and 22 recovered-form tests pass; no match verdict claimed.

## 2026-11-12 - end-form hide releases

Recovered TEndeform.FormHide using two non-owning views of MAP.Pad6616 and DATEN.Proc2_29CC. Both native releases resolve to a 27-byte TObject.Free helper that is raw-identical in the probe. Callback: 13/13 shapes, 18/34 raw bytes; only DS and call operands differ. Locked build and 23 recovered-form tests pass. The final data refresh callee is still a stub.

## 2026-11-12 - animation shutdown and baseline control

Recovered Proc17_88BB's nine FreeMem calls with native sizes and release order. Probe: 149 bytes, 40/40 shapes, 77/149 raw bytes; only DS/call operands differ. Compiled FreeMem is raw-identical over the entire 32-byte helper. Full check of the earlier seven procedures ran 137 tests with seven native failures reproduced on a clean af155c0 build, plus the expected status-freshness failure; ruff passed. Current recovered-form suite passes 24 tests. Details and baseline receipts are in findings.

## 2026-11-12 - animation allocation and initialization

Recovered Proc17_868C's nine allocations and complete bounded initialization. Probe: 559 bytes, 166/166 shapes, 441/559 raw bytes; only DS and call operands differ. Compiled GetMem is raw-identical over its complete 26-byte helper. Locked build and 25 recovered-form tests pass. The near file loader 80A7 remains a stub; native data contents were not inferred from encoded DGROUP bytes.

## 2026-11-12 - animation removal and sound selection

Recovered Proc17_68F1's random removal and six-kind sound dispatch. Probe: 132 bytes, 46/46 shapes, 92/132 raw bytes; the six relative jump-table destinations also agree. System.Random's entire 29-byte helper matches raw. Locked build and 26 recovered-form tests pass. Removal remains before the kind read; no raw procedure verdict claimed.

## 2026-11-12 - heading client-height restore

Recovered THauptschirm.UeberschriftbildMouseUp with the existing $1DA flag and saved DS:$157A view. Complete native setter matches TForm.ClientHeight outside one far-call operand. Callback: 12/12 instruction shapes, prefix 16/33; locked build and 27 recovered-form tests pass. Saved initial data contents remain subject to the separate iterated-DGROUP loader correction.

## 2026-11-12 - animation row lookup

Recovered Proc17_4BFA as a Byte function with signed Pred7c row indexing and 19-byte stride. The complete native grid callee identifies THINTERG.ReadBoundedTerrainSlopeKind's Integer result; the Boolean-shaped far stub is not used. Probe: 16/16 shapes, 37/45 raw bytes, only DS/call differences. Locked build and 28 recovered-form tests pass. No allocation count or table contents inferred.

## 2026-11-12 - small-image mouse release

Recovered THauptschirm.KleinbildMouseUp through the existing non-owning receiver view, adding the observed virtual slot $20 without constructing a synthetic game object. Probe: 21/21 shapes, 54/58 raw bytes, only the Refresh operand differs. Its 19-byte TControl.Refresh helper matches raw. Locked build and 29 recovered-form tests pass; the actual virtual callee identity remains unknown.

## 2026-11-12 - close-button press dispatch

Recovered THauptschirm.CloseBildMouseDown with a non-owning view of receiver $2F1 and stored pointer $1A0, reusing the evidenced slot-$1C contract. Probe: 21/21 shapes, 54/58 raw bytes, only Refresh operand differs. Locked build and 30 recovered-form tests pass. Actual receiver initialization and virtual callee identity remain unresolved.

## 2026-11-12 - close-button release dispatch

Recovered THauptschirm.CloseBildMouseUp with the press handler's existing non-owning view and the observed slot $20. Probe: 21/21 shapes, 54/58 raw bytes, only Refresh operand differs. Locked build and 31 recovered-form tests pass. No actual virtual callee identity is claimed.

## 2026-11-12 - corner-image press

Recovered THauptschirm.eckimageMouseDown through the canonical SEG24.Proc24_0797 declaration after reviewing its complete 99-byte native body. Uses the existing $19C pointer and borrowed $40C record, then TControl.Refresh. Probe: 20/20 shapes, 48/56 raw bytes, only direct-call operands differ. Locked build and 32 recovered-form tests pass; the SEG24 helper body remains unrecovered.

## 2026-11-12 - button-image mouse history

Recovered THauptschirm.ButtonImageMouseMove with its Shift byte, gated coordinate history, and resolved no-argument BAUFEN.ClearMouseHistoryHold call. Probe: 16/16 shapes, 30/50 raw bytes; history offsets 0/2/4/6/8 are independently checked. Locked build and 33 recovered-form tests pass. The BAUFEN helper source remains a separate dependency.

## 2026-11-12 - main-image mouse history

Recovered THauptschirm.HauptbildMouseMove and shared the existing history view without new storage. Probe: 24/24 shapes. Complete production callback comparison: main 55/75 and button 30/50 raw bytes, only DS/call operands differ; the button frame is preserved. Locked build and 34 recovered-form tests pass.

## 2026-11-12 - selected-player and compass update

Recovered near RotateMapAndRefreshCompass after reviewing both native callees. Current shared declarations require a Byte-to-Word conversion and selector/offset pair; argument bits match native, while two extra instructions leave a 33-byte candidate against 27 native bytes, F1 0.9166667, prefix 6/27. The exact gap and removal condition are recorded at the call and in findings. Full build retry, 35 recovered-form tests, and metadata check pass. No other unit changed.

## 2026-11-12 - sorted animation dispatch

Recovered Proc17_38C4's signed sorted loop, active-slot gate, and renderer arguments. Native 3A19 reads only the fourth argument's low byte; narrowing its formal preserves cleanup and all four EREIGN literal-zero callers compile unchanged. Probe: 81/81 shapes, 193/219 raw bytes, only DS/call differences. Locked build and 36 recovered-form tests pass. Renderer behavior and caller placement remain unverified.

## 2026-11-12 - borrowed keyboard frame and checkpoint

Recovered ScrollMapFromKeyboard using the caller-proven SS parent frame, retaining the B407 gate, five calls, and near six-byte cleanup. Three measured spellings select a 109-byte cached-frame candidate against native 94 bytes, F1 0.704225; the default matcher had selected a library body, so actual candidate measurements are recorded separately. Locked build and 37 recovered-form tests pass. At the prior twenty-procedure checkpoint, 150 tests reproduce the seven baseline native failures plus expected status freshness, with no new failures; imports remain exactly the clean baseline's module list and 224 ordinal APIs.

## 2026-11-12 - message-pump field save and restore

Recovered ToggleModeButtonFromKeyboard with exact four-byte field save/clear/restore and the existing B5FBE byte write. Verified the complete 23-byte Application.ProcessMessages helper outside one far-call operand and the final refresh's zero-argument interface. Probe: 27/27 shapes, 77/95 raw bytes, only DS/call differences. Locked build and 38 recovered-form tests pass; inner object class and live keyboard parent remain unresolved.

## 2026-11-12 - heading bitmap reload

Recovered RestoreMainWindowImageStrips with its Pointer argument, two control widths and compiler-managed filename concatenation. Probe: 30/30 shapes, 68/92 raw bytes, only verified address operands differ; the 13-byte filename literal is identical. Complete 415-byte TPicture.LoadFromFile, exception descriptor, callback and code-segment exception class establish the library call identity separately. Locked build and 39 recovered-form tests pass. Root allocation extent, file-loading behavior and live retention remain unverified.

## 2026-11-12 - timer enable and restored height

Recovered ActivateMainWindowAfterStartup through TTimer.Enabled and TControl.Height after rejecting the incompatible TControl.Enabled body. Both complete setters are verified, and the native timer-update callee was read. Probe: 16/16 shapes, 31/43 raw bytes, only DS/call differences. Locked full build and 40 recovered-form tests pass. No other unit changed; runtime timer/layout behavior remains unverified.

## 2026-11-12 - main form show callback

Recovered THauptschirm.FormShow's four-byte save/clear/message-pump/restore and final drawing call. Read the complete zero-argument final callee and reused the established message helper identity. Probe: 25/25 shapes, 73/89 raw bytes, only DS/call differences. Locked build and 41 recovered-form tests pass; the borrowed object's class and live form behavior remain unverified.

## 2026-11-12 - heading cursor and double-click state

Recovered UeberschriftbildMouseDown with the precise double-click bit, borrowed TPoint cursor cell, relative coordinates and ClientHeight=16. USER ordinal 17 is checked in both import chains. Probe: 27/27 shapes, 53/75 raw bytes, only verified address operands differ. Locked build and 42 recovered-form tests pass; live dragging remains unverified.

## 2026-11-12 - heading drag bounds

Recovered UeberschriftbildMouseMove with signed 16-bit differences promoted after subtraction and the original min(bound,max(0,delta)) order. Caller probe: 54/54 shapes, 79/127 raw bytes, only verified addresses differ. Both 58-byte comparison helpers and both 34-byte VCL setters match raw across all six call sites. Locked build and 43 recovered-form tests pass. Live window-position behavior remains unverified.

## 2026-11-12 - four-buffer release and storage owners

Recovered Proc4_3F02's four exact-size releases. Code-wide references and allocation writes establish the two missing four-byte pointer cells; DATWIN now owns each once, with CLI-managed data rows. A scratch extent-only expansion confirms they are beyond initialized DGROUP; no loader edit or data bytes were copied. Probe: 20/20 shapes, 37/69 raw bytes, four complete FreeMem callees raw-identical. Locked build and 44 recovered-form tests pass. The prior 157-test checkpoint reproduces only the eight known failures; raw-link placement and buffer lifecycle remain unverified.

## 2026-11-12 - text buffer allocation and selection

Recovered Proc4_3EA6's four allocation writes, near loader call and sixth-row Pascal-string assignment. Native helper bytes disprove a fixed-byte Move interpretation. A typed 24-row table removes the measured PChar arithmetic gap: 30/30 shapes, 50/92 raw bytes, only address operands differ. Four GetMem callees and the 36-byte string helper match raw. Locked build and 45 recovered-form tests pass; the near loader and live file behavior remain to be recovered.

## 2026-11-12 - miscellaneous text loader

Recovered near Proc4_3DC4 using Text operations, exact blank-line order, one LongInt and 24/35 short-string rows. Complete helper reviews and a private probe establish the retained file argument, I/O mode, near return and $204 frame; an unused byte preserves the observed counter gap. Probe: 81/81 shapes, 158/226 raw bytes, only verified addresses differ; filename literal identical. Locked build and 46 recovered-form tests pass. Assets were not copied, and live loading/path contents remain unverified.

## 2026-11-12 - cursor-to-compass wrapper

Recovered ShowInfoBoxAtCursor's cursor, two-Word grid output, relative coordinates and exact argument order. Read both native callees plus the complete 971-byte output writer. The external compass header still spells its Pointer as two Words; Seg/Ofs preserves the interface but adds one four-byte LES. Actual probe: 83B vs 79B, F1 0.981818; normalized diagnostics earn no byte claim. Locked build and 47 recovered-form tests pass. Header correction and live conversion remain outstanding.

## 2026-11-12 - ending-form drag movement

Recovered EndeImageMouseMove with mode=2 and left-button gates, borrowed cursor cells and its own form geometry. Probe: 56/56 shapes, 90/130 raw bytes, only verified addresses differ. All six complete comparison/setter callees match raw. Locked build and 48 recovered-form tests pass; live drag behavior remains unverified.

## 2026-11-12 - signed ending bounds test

Recovered near PointInEndMenuRegion as Boolean with two signed coordinates and a signed-byte index. Mouse callers establish an eight-row minimum borrowed view; complete 53-byte inclusive bounds callee matches raw. Row-base spelling removes four extra additions: 28/28 shapes, 65/77 raw bytes, only address operands differ. Locked build and 49 recovered-form tests pass. Rectangle contents remain unverified pending the other lane's iterated-data correction.

## 2026-11-12 - ending button restore dispatch

Recovered RestoreReleasedEndMenuButton and repaired its local callees' byte/Pointer/value-string declarations from complete native bodies. Case spelling and dereferenced-pointer forwarding remove the measured memory-compare/receiver-forwarding gap. Final probe: 36/36 shapes, 66/82 raw bytes, only DS/call differences. Locked build and 50 recovered-form tests pass. Callee bodies and live button rendering remain unverified.

## 2026-11-12 - main heading text renderer

Recovered DrawMainWindowHeading through the main-form image and first existing text row, preserving unused inputs and the native signed-width view. The complete 1,413-byte GFX renderer confirms the existing twenty-byte argument contract. Probe: 17/17 shapes, 36/46 raw bytes, only DS/call differences. Locked build and 51 recovered-form tests pass; live rendering and data contents remain unverified.

## 2026-11-12 - normal ending-button text painter

Recovered DrawReleasedEndMenuButtonCaption through the established renderer and borrowed bounds view. Compiler-managed value-string copying reproduces the $100 frame and native ten-byte cleanup. Probe: 52/52 shapes, 109/121 raw bytes, only row/call address differences. Locked build and 51 existing recovered-form tests pass; the full-body assertion checks the ABI without a duplicate source-shape test. Live rendering/data contents remain unverified.

## 2026-11-12 - pressed ending-button text painter

Recovered DrawPressedEndMenuButtonCaption with its byte/value-string/Pointer contract, compiler-managed copy and native 3/2 offsets. Probe: 52/52 shapes, 111/123 raw bytes, only row/call address differences. Locked build and 51 existing recovered-form tests pass; live rendering/data contents remain unverified. The preceding 165-test checkpoint reproduces only the eight known failures, with ruff passing.

## 2026-11-13 - ending rectangle restore

Recovered RestoreEndMenuButtonBackground's inclusive rectangle copy through actual bitmap/image canvas properties. Complete getters, VMT class names, two callbacks, finally descriptor and GDI ordinal establish the operands independently. Caller probe: 75/75 shapes, 154/190 raw bytes, only verified addresses differ. Locked build and 51 existing recovered-form tests pass. Live restoration/data contents remain unverified.

## 2026-11-13 - ending press bitmap dispatch

Recovered DrawPressedEndMenuButton with the original source bitmap choices, inclusive copy, zero source coordinates and two pressed-text rows. The byte/Pointer interface and native 1/4/6 caller contract are explicit; no fallback or storage is invented. Probe: 111/111 shapes, 217/271 raw bytes, only address differences. Locked build and 51 existing recovered-form tests pass. Live presses/data contents remain unverified.

## 2026-11-13 - timer-disable callee repair

Replaced PauseMainAnimationTimer's empty local callee with the proven TTimer.Enabled=False property on the existing main-form component. Probe: 10/10 shapes, 17/23 raw bytes, only DS/real-call differences; complete setter identity checked. Locked build and 51 existing recovered-form tests pass. Live timer behavior remains unverified.

## 2026-11-13 - timer-enable callee repair

Replaced ResumeMainAnimationTimer's placeholder call with TTimer.Enabled=True and removed the unused DATWIN support stub after checking all source callers. The independent START definition is unchanged. Probe: 10/10 shapes, 17/23 raw bytes, only DS/real-call differences. Locked build and 51 existing recovered-form tests pass; live timer behavior remains unverified.

## 2026-11-13 - ending mouse-down feedback

Recovered EndeImageMouseDown's left-button gate, 1/5/7/2 hit priority, press indices, refresh/audio order and relative drag setup. Explicit Self-address forwarding removes the measured three-byte call gap. Final probe: 89/89 shapes, 179/247 raw bytes, only address differences. Locked build and 51 existing recovered-form tests pass. Live clicks, audio and data contents remain unverified.

## 2026-11-13 - ending keyboard actions

Recovered FormKeyDown's busy gate, hide/timer path, Enter file action and final form action. Complete native external callees establish string/Pointer semantics despite their current two-Word declarations. A local typed view preserves the actual symbol and four-byte argument without new storage. Actual probe: 149B vs 135B, F1 0.929293, frame $104 vs $100; no raw match claimed. Locked build and 51 existing recovered-form tests pass. External header corrections and live file behavior remain outstanding.

## 2026-11-13 - ending mouse-release actions

Recovered EndeImageMouseUp's feedback, release tests, timer/file actions, drag height and left-only mode clear. Actual probe: 348B vs 334B, F1 0.9709543568, with the known fourteen-byte external-ABI adaptation. Independent paired-instruction diagnostics verify all thirteen branch destinations and the filename literal; no raw match claimed. Locked build and 51 existing recovered-form tests pass. External header corrections and live behavior remain outstanding.

## 2026-11-13 - initial ending text

Recovered DrawEndMenuCaptions's two normal button labels and two direct text rows with native colors, positions and widths. Pointer declaration preserves four-byte cleanup; no current external caller changes. Probe: 56/56 shapes, 112/152 raw bytes, only data/call address differences. Locked build and 51 existing recovered-form tests pass. Live layout/data contents remain unverified.

## 2026-11-13 - ending form setup and bitmap lifetime

Recovered FormShow's timer/form prelude, signed centering, bounds, two bitmap lifetimes, file names, background copy and initial labels. Caller probe: 165/165 shapes, 288/422 raw bytes; filename literals and class bindings checked. Complete virtual file-helper comparison exposes a real $40/$00 stream-open mode difference in the pinned library. Locked build and 51 existing recovered-form tests pass. No library was patched; external form suppression, file-sharing parity and live rendering remain unverified.

## 2026-11-13 - animation coordinate projection

Recovered near Proc17_30BA's four orientations, shared intermediates and two far var outputs. Integer parity casts remove four unintended LongInt operations: final 288/288 shapes, 692/878 raw bytes, DS displacements only. Locked build and 51 existing recovered-form tests pass. The preceding 165-test checkpoint and import comparison reproduce only known failures and baseline imports. Live projection/context initialization remain unverified.

## 2026-11-13 - terrain wrapper callee repair

Replaced Proc17_4C27's unresolved bounds and zero-return terrain placeholders with actual GFX/DARSTELL symbols, removing the unused local stub. The terrain header's missing Byte return requires a typed stack view: measured 56B vs native46, F1 0.7647058824, no raw match claimed. Locked build and 51 existing recovered-form tests pass. Owning-header repair and live terrain behavior remain outstanding.

## 2026-11-13 - animation sprite capture

Recovered Proc17_3496's canvas capture, sprite extents, terrain branches, projected rectangle, pixel copy and sort offsets. Existing allocation sizes bound the non-owning slot/sprite views. Explicit type labels recover the native jump table: 207/207 body shapes, 497/657 raw bytes, all 55 destinations checked. Locked build and 51 existing recovered-form tests pass. External terrain behavior and initialized values remain unverified.

## 2026-11-13 - main origin refresh wrapper

Recovered DATWIN RecenterMainMapViewport with evidenced signed origin arguments, existing overview/state receivers and six established callees. The 85B probe has 31/31 shapes and 51/85 raw bytes, with only DS/call operands differing. Locked build and 51 recovered-form checks pass. Live redraw and remaining dependent game bodies remain unverified.

## 2026-11-13 - vertical scrollbar background

Recovered DATWIN RestoreVerticalMapScrollbarBackground using the existing bitmap owner and image canvas, preserving two low-word position evaluations and SRCCOPY. Complete position getter and library evidence establish the operands. Probe: 108B, 43/43 shapes, 80/108 raw bytes; only DS/call addresses differ. Locked build and 51 recovered-form checks pass. Live drawing remains unverified.

## 2026-11-13 - horizontal scrollbar background

Recovered DATWIN RestoreHorizontalMapScrollbarBackground with established bitmap/image owners, LongInt position truncation and SRCCOPY. Probe: 108B, 43/43 shapes, 80/108 raw bytes, DS/call operands only. Locked build and 51 recovered-form checks pass. Live drawing remains unverified.

## 2026-11-13 - vertical scrollbar thumb

Recovered DATWIN DrawVerticalMapScrollbarThumb's two bitmap raster passes and Refresh, reusing existing owners and verified library bindings. Probe: 151B, 59/59 shapes, 117/151 raw bytes, DS/call operands only. Corrected the preceding getter extent notes to 188B. Locked build and 51 recovered-form checks pass; live drawing remains unverified.

## 2026-11-13 - horizontal scrollbar thumb

Recovered DATWIN DrawHorizontalMapScrollbarThumb's raster passes and image Refresh with existing storage and established library operands. Probe: 151B, 59/59 shapes, 117/151 raw bytes, DS/call operands only. Locked build and 51 recovered-form checks pass; live drawing remains unverified.

## 2026-11-13 - orientation scrollbar update

Recovered DATWIN RefreshMainMapScrollbars with all local callees resolved and existing Pointer callers preserved. Measured 220B/68 instructions vs native213B/67, F1 .9037037; the remaining structural gap is a four-byte receiver cache. The complete operand/CFG audit checks all nine branches. Locked build and 51 recovered-form checks pass; live orientation and initialized flag values remain unverified.

## 2026-11-13 - vertical scrollbar sizing

Recovered DATWIN InitializeVerticalMapScrollbar's four geometry setters and complete background copy through established owners and library calls. The physical twelve-byte signature remains intact. Probe: 186B, 63/63 shapes, 142/186 raw bytes, DS/call operands only. Locked build and 51 recovered-form checks pass; live resizing remains unverified.

## 2026-11-13 - horizontal scrollbar sizing

Recovered DATWIN InitializeHorizontalMapScrollbar's geometry and background capture with established bitmap/image owners and library calls. Probe: 186B, 63/63 shapes, 142/186 raw bytes; only DS/call operands differ. Locked build and 51 recovered-form checks pass. Live resizing remains unverified.

## 2026-11-13 - indexed control layout

Recovered private near DATWIN ApplyMainControlLayoutRow, preserving six argument bytes, signed row index and zero-to-Show rule. All three complete visibility library bodies and their shared setter edge were verified outside calls. Probe: 112B, 40/40 shapes, 78/112 raw bytes, table/call operands only. Locked build and 51 recovered-form checks pass; initialized rows and live layout remain unverified.

## 2026-11-13 - main form geometry

Recovered DATWIN ApplyMainWindowLayout's signed centering and all child/scrollbar layout calls through established receivers. The native body's 253B excludes the following thirteen-byte filename literal. Probe: 85/85 shapes, 187/253 raw bytes, DS/call operands only. Locked build and 51 recovered-form checks pass; live layout and initialized rows remain unverified.

## 2026-11-13 - main image mouse release

Recovered HauptbildMouseUp's shift normalization, real cursor setter, MENU action and compass gate. Complete direct callees establish the physical event ABI. Probe: 93B, 32/32 shapes, 77/93 raw bytes, DS/call operands only. Locked build and 51 recovered-form checks pass; the attempted full checkpoint was interrupted and live interaction remains unverified.

## 2026-11-13 - initialized animation storage dependency

Resolved the leaf/frame/movement types and complete terrain/file callees for ANIM 0002, 4C55, 4F4F, 6CBA, 6EE7, 8950 and 8A07. Their remaining shared blocker is the missing single initialized owner for logical DS 33F0/34E0/3C2E/3C42 in the current encoded-only extraction. No duplicate globals or raw encoded values were introduced. Resume those seven after the separately owned loader fix is integrated and DATAVAL regenerated. Other lane procedures continue independently.

## 2026-11-13 - vertical scrollbar release

Recovered NSScrollBildMouseUp's two arrow restores, drag state clears and timer Tag reset. Probe: 295B, 101/101 shapes, 245/295 raw bytes, DS/call operands only. Locked build and 51 recovered-form checks pass. The preceding committed image preserves all 224 baseline ordinal pairs; full-suite completion and live interaction remain unverified after interruption.

## 2026-11-13 - horizontal scrollbar release

Recovered WOScrollBildMouseUp's independent arrow restoration, flag clears and repeat Tag reset through established storage and VCL/GDI bindings. Probe: 295B, 101/101 shapes, 245/295 raw bytes, DS/call operands only. Locked build and 51 recovered-form checks pass; live interaction remains unverified.

## 2026-11-13 - vertical scrollbar press

Recovered NSScrollBildMouseDown's arrow/page/thumb branches, exact Shift gate, typed grab offset and repeat tags through established bitmap owners and movement callees. Probe: 528B, 182/182 shapes, 444/528 raw bytes, DS/call operands only. Locked build and 51 recovered-form checks pass; live dragging and remaining movement dependencies remain unverified.

## 2026-11-13 - vertical scrollbar drag

Recovered NSScrollbildMouseMove with native signed widths, clamping, scaling and four-byte local. Complete System multiply/divide bodies establish the arithmetic callees. Probe: 276B, 96/96 shapes, 264/276 raw bytes; every non-call byte agrees. Locked build and 51 recovered-form checks pass; live dragging and remaining delta dependencies remain unverified.

## 2026-11-13 - horizontal scrollbar drag

Recovered WOScrollbildMouseMove's Integer local, native padding, signed scaling and shared previous-position update. Probe: 245B, 84/84 shapes, 233/245 raw bytes; every non-call byte agrees. Locked build and 51 recovered-form checks pass. Live dragging and remaining shared movement dependencies remain unverified.

## 2026-11-13 - horizontal scrollbar press

Recovered WOScrollBildMouseDown with its actual bitmaps, eighteen-pixel page steps, repeat tags and typed grab state. Probe: 528B, 182/182 shapes, 444/528 raw bytes, DS/call operands only. Locked build and 51 recovered-form checks pass. Live interaction and remaining shared movement dependencies remain unverified.

## 2026-11-13 - reserved animation kind reset

Corrected Proc17_6C8B from byte18 to the evidenced kind byte17, reusing the existing forty-byte slot view. Probe: 47B, 17/17 shapes, 41/47 raw bytes, DS displacements only; field offsets remain unmasked. Locked build and 51 recovered-form checks pass. Live reserved-slot behavior remains unverified.

## 2026-11-13 - animation redraw refreshes

Bound both Proc17_7FB1 refreshes to the actual inherited VCL method and removed the unused empty placeholders. Probe: 181B, 53/53 shapes, 111/181 raw bytes, DS/call operands only; both complete 19-byte Refresh providers are raw-identical. Locked build and 51 recovered-form checks pass. Live redraw and remaining population logic remain unverified.

## 2026-11-13 - oriented map movement

Recovered ScrollMainMapViewport's four signed transforms, clamping, origin update and actual animation/map dispatch. Native var-record ABI preserves eight argument bytes; all three owned callers were updated and checked, two in the linked image and the currently unlinked keyboard helper in an isolated probe. Body: 633B, 234/234 shapes, 527/633 raw bytes, mode/call operands only. Locked build and 51 recovered-form checks pass; external map shift, population and live scrolling remain unverified.

## 2026-11-13 - native no-op and regression checkpoint

Verified five DATWIN empty bodies as genuine native no-ops and retained their already-correct Pascal. Four match all seven stored bytes in isolated compiler bodies; the final body matches six stored bytes plus its evidenced zero-filled return immediate. No loader/catalog edits. The completed 168a21b checkpoint runs 165 tests with exactly the prior eight failure identities and one skip; Ruff passes and all 224 baseline import pairs remain unchanged. Live gameplay and whole-file identity remain unverified.

## 2026-11-13 - main image press and centering

Recovered HauptbildMouseDown's actual modifier branches, dispatch providers, compass state and centered right-button movement through the new var-state callee. Probe: 354B, 119/119 shapes, 290/354 raw bytes, DS/call operands only. Locked build and 51 recovered-form checks pass. Live interaction and external dispatch/render dependencies remain unverified.

## 2026-11-13 - keyboard movement static link

Replaced ScrollMapFromKeyboard's explicit SS-frame workaround with a compiler-nested procedure and captured actual Self. The generator retains one source/metadata owner and emits the helper once under the keyboard method. Probe improves 109B/38 instructions to native94B/33, with 68/94 raw bytes and DS/call operands only. Locked build and 51 recovered-form checks pass; the parent keyboard body and live interaction remain unfinished.

## 2026-11-13 - keyboard direction static link

Nested RotateMapAndRefreshCompass with its Byte argument and implicit BP Word, retaining one generator/metadata owner and actual callees. Best body remains33B vs native27, F1 .9166667; the two accounted external-header adaptations explain all remaining non-address differences. Locked build and 51 recovered-form checks pass. External header convergence and the parent keyboard body remain unfinished.

## 2026-11-13 - keyboard mode static link

Nested ToggleModeButtonFromKeyboard with a Byte mode and implicit BP Word, preserving its callback save/pump/restore behavior and actual redraw binding. Probe: 95B, 27/27 shapes, 77/95 raw bytes, DS/call operands only. Locked build and 51 recovered-form checks pass. The parent keyboard body and live mode changes remain unfinished.

## 2026-11-13 - main keyboard dispatch

Recovered FormKeyDown with its native static-link helpers, exact modifier/key groups, guarded ending window, direction-bank owners and Word-wrapped timer adjustments. Probe and full linked body: 1035B, 423/423 shapes; linked raw agreement992/1035, only proven DS/table bases and direct-call operands excluded. Complete nested and library-provider audits pass. Locked build and 51 recovered-form checks pass. Live keyboard/debug behavior and raw image identity remain unverified.

## 2026-11-13 - animation footprint cleanup

Recovered ANIM6975 with signed coordinate ABI, footprint traversal and exact ordered kind exceptions. Complete direct callee bodies/signatures reviewed; reused existing owners. Isolated probe:567B,189/189 shapes,501/567 raw bytes, DS/direct-call operands only. Full build and51 recovered-form checks pass; current incomplete caller chain does not link this provider, so no full-image or live occupancy claim is made.

## 2026-11-13 - lane ownership audit and checkpoint75

Resolved the remaining direct-call fixups and decoded complete game/library callee extents, BP operands and return cleanup. Fifteen ANIM stubs need canonical initialized tables after the iterated-DGROUP fix; the main timer needs the92B menu rectangle owner, and initialization needs the real mouse near-VMT/type providers. Exact dependencies and follow-ups are in findings. The lane census has seventeen recorded blockers, six verified native no-ops, and zero unclassified empty native bodies. Existing DATWIN0550 matches all8 native bytes in a probe. Full checkpoint:165tests, same8 baseline failure identities,1skip; Ruff, metadata/form freshness and docs pass. All224 baseline import pairs remain unchanged. No live gameplay or raw whole-image claim; status files remain frozen for integration.

## 2026-11-13 - logical loader integration and animation reset

Cherry-picked authorized7060484/1e435ed as b417ce0/4e8df64; the findings conflict took G04's version as instructed. Logical tests and19074-byte regenerated DataVal confirmed. Added a non-owning67B typed view of initialized3C00 and implemented0002. Probe10B,5/5 shapes,8/10 raw bytes, DS-only difference; locked build and focused checks pass. Prior table blockers are being replaced with logical-owner implementations; live gameplay remains unchecked.

## 2026-11-13 - animation binary serialization

Recovered8950 save and8A07 load in separate commits, eight ordered blocks each, shared existing owners and var-file ABI. Scoped I- preserves the native unchecked-I/O sequence. Both probes have183 logical bytes/92 matching shapes/135 raw bytes equal outside proven address operands;8A07 uses its verified zero-filled return tail. Each locked build and59 focused checks pass. Live save/load remains unchecked.

## 2026-11-13 - orientation maps and main initialization

Recovered4C55,6EE7 and6CBA in separate measured commits using typed views of the verified contiguous logical initializer and existing frame heaps. Probes451/452/557B with147/160/195 matching instruction shapes; only proven data/call operands differ. Recovered2501's real mouse VMTs and complete initialization; var receiver removes39B of redundant loads, leaving844B vs826 with an entirely accounted18B typed-constructor bridge gap. VMT fixups, filenames and all other bytes audited. Each locked build and59 focused checks pass; external constructor bodies and live gameplay remain unfinished. P7376/P737A unchanged.

## 2026-11-13 - animation routing and paired projection

Recovered5386,75DE and4F4F in separate commits. Probes920/930/1031B with313/320/325 matching instruction shapes, including all24 route dispatch targets and exact Byte/result ABI. All non-address bytes agree; paired projection retains its native LongInt parity and duplicate branch arms. Corrected the generated line limit before amending75DE. Each locked build and59 focused checks pass. Live routing and external dependencies remain unchecked.

## 2026-11-13 - animation dispatch, frames and text inputs

Recovered7A14,70AB and80A7 in separate commits. Dispatch has1233B vs1231,
with the entire2B typed coordinate-call bridge gap accounted and all74
jump targets verified. Frame/text probes1331/1509B match463/571 instruction
shapes outside proven address operands. Initialized row/count views reuse
the verified19074-byte logical copy; no duplicate storage. Each locked
build and59 focused checks pass. Live rendering/loading remains unchecked.

## 2026-11-13 - timer recovery and terrain restoration

Recovered5F3E with2091B/663 exact instruction shapes outside proven
addresses, and the full main animation timer with1615B vs1541 and shape
F1 .957486. The timer's typed tooltip bridge, pointer caches, hide-helper
inline and date-result ABI adaptation remain explicitly measured gaps.
Logical menu/hint owners and native callee bodies verified; each locked
build and59 focused checks pass. Live timer/terrain behavior unchecked.

## 2026-11-13 - final renderer and spawn recovery

Recovered3A19 and0324 in separate commits, clearing the final two logical
owner blockers. Linked sizes4295 vs4285 and10410 vs10464 have fully
accounted typed-provider bridge gaps; all other bytes agree outside
verified addresses. Audited262 direct branches,189 jump-table entries
and39 near initializer calls across the two bodies. The logical vehicle
stride is18B, with36AA an interior coordinate view. Each locked build
and59 focused checks pass. No live rendering/spawning or raw image claim.

## 2026-11-13 - completed lane verification

All17 logical-owner recovery procedures committed; six native no-ops
retained and no unclassified empty native bodies. Final full suite169
checks has the same8 established failures and1skip; corrected chain
fixture passes. Ruff, metadata/forms/docs freshness and59 focused checks
pass. All224 baseline imports unchanged, no extras vs reference. Status
files left frozen and uncommitted. Whole-image bytes differ and live
play remains unchecked; timer's74B codegen gap stays explicit.

## 2026-11-13 - ending window pointer operands

Verified native4:3A78 and4:3D9F both load the far pointer at6EEE,
then push its segment from6EF0 before its offset from6EEE. An actual-MAP
compiler probe proves Pad1751 starts at6EEA, so corrected both index5
reads to4 in separate commits. Linked348/149B bodies retain their existing
14B adapter gaps; only two LES addresses per body change by minus1.
Each locked build and59 focused checks pass. Live ending actions unchecked.

## 2026-11-13: integrate work/hd-g03

Conflicts: `tools/gen_tree.py` kept both lanes (G03's `_NESTED_FREE_DECLARATIONS`, THauptschirm/TEndeform locals and bodies beside the merged G04/G01 entries; implementation `uses` keeps unit 5 DATAVAL, unit 24 WinProcs, unit 4 WinProcs/WinTypes and unit 17 WinProcs). `tools/test_emit_chains.py` and `tools/test_logical_segments.py` kept the merged versions (G03 carried only the shared G04 cherry-picks). Cross-lane compile fixes, each checked against native call setup with `.scratch/near.py`/`around.py` disassembly: G04 replaced the legacy `SEG24.Proc24_00BA/00E4/011D/0559/083B` names with `TControl24.Slot0C/Slot10/Slot18`, `TToggle24.Proc24_0559` and `TButton24.Proc24_083B` (same ADDRESS bindings 18:00BA, 18:00E4, 18:011D, 18:0559, 18:083B), so G03's DATWIN VMT constants and constructor views now take those method addresses. G03 retyped `ANIM.Proc17_0153(Position, Value: LongInt)`: G04's AUKTION 5:3A68/5:3B7C now pass `LongInt(P), Cost` (native pushes `[bp-8]`, `[bp-0Ah]`, `[bp-2]`, `[bp-4]`) and G01's DATEN 2:19F1 passes `Position, 5000` (native `push es:[di+3]; push es:[di+1]; push 0; push 1388h`). G01's THINTERG Timer1Timer now calls `DATWIN.Proc4_2501(DATWIN.TState4(MAP.P6532^))` and `DATWIN.ActivateMainWindowAfterStartup(@DATWIN.TState4(MAP.P6532^))`; native 0:34FA and 0:3929 both emit `les di,[6532h]; push es; push di`, and the rebuilt THINTERG emits that sequence for both (a plain `MAP.P6532` argument emitted two word pushes instead). `MAP.Pad1751[4]` stays in DATWIN. Gate: build, generator check, unit tests with only the known failures.
- 2026-11-12: Restored GFX 6:2E89's two near calls to 2D80/2E48 through the generator. Full Delphi build succeeds; isolated 11-byte probe agrees on all six instruction shapes, with zero exact occurrences. Callees remain scaffolds. Kuna rejects the NE container; project disassembly remains the evidence source.

- 2026-11-12: Restored GFX 6:1DAA and GELD 14:20E7 forwarders with unchanged native frame widths; isolated probes measure 12/12 and 14/14 instruction shapes respectively, zero exact occurrences. Whole-program builds succeed. Audited the remaining 83 native-named empty definitions in the lane and recorded per-identity operand/formal triage in findings. Independently rebuilt the untouched baseline and reproduced all seven native-recovery failures.

- 2026-11-12: Recovered GFX fixed-size buffer allocation, release, and file-transfer wrappers using inspected runtime heap and DOS read/write bodies. Strict probe checks preserve all non-call bytes; local I-minus restores the native unchecked transfer path. Remaining operand observations are triage, not established blockers until callees and storage have been investigated.

- 2026-11-12: Recovered the GFX three-buffer allocation/release/read/write family and cursor field transfers, preserving pointer widths, individual Byte/Word transfer sizes and native unchecked I/O. Strict probes compare all non-call bytes. Direct-head NE segment chains resolve additional previously unprojected callees without changing shared tooling; earlier unresolved-operand notes remain triage rather than established blockers.

- 2026-11-12: Restored the exact near marker for GFX 6:2E89 after its explanatory note had changed the generated calling convention. Added a native-return regression check that rejects the previous far declaration and passes the corrected private near wrapper; isolated probe agreement remains separate from generated ABI validation.

- 2026-11-12: Consolidated native 6:108B onto its existing managed symbol Proc6_0108B, replacing the incorrect two-parameter procedure with a String-return function and removing the unbound duplicate. Built-in Insert reproduces all 99 native instruction shapes; strict checks retain 245/273 bytes and separately verify the zero literal. A native-protocol regression rejects the prior bound procedure and duplicate, then passes the corrected source. 6:11A0 remains assigned to G04.

- 2026-11-12: Recovered grouped integer formatting and adjusted Word decimal conversion with the native String-result ABI, then indexed byte access/removal, thirteen setup allocations, the eleven by sixty-one coordinate grid, and the twelve-call loading root. Strict isolated comparisons preserve every non-call/non-mapped-data byte; generated near conventions and complete whole-program builds are checked separately. The intentionally empty GELD mouse-move callback agrees on all eight linked bytes. No raw equality is claimed for the isolated candidates.

- 2026-11-12: Restored both published credit-image mouse callbacks using OPTION's existing old-object type. Near VMT slots 1C and 20, receiver offsets, argument bytes and short circuit branches match in the actual linked methods (90/94 bytes excluding the sole direct call). Its relocation points to the exact 19-byte native Refresh body. Removed four unbound aliases and added a regression that failed against the old empty method.

- 2026-11-12: Restored text-buffer cleanup, the loading progress sequence, native cursor transitions, and the finance window collapse path. Strict probes caught the pointer push form and the different numeric value of the stock hourglass constant before landing; corrected sources retain native operands. EREIGN 18:2C1F callees are resolved, but its initialized logical table is outside the current encoded DATAVAL output, a concrete dependency on G04's loader work.

- 2026-11-12: Recovered information/status image clearing and the information String display path using public form fields and stock canvas methods. Complete strict probes preserve all non-call and non-mapped-data bytes, including the BitBlt raster operation and String copy frame.

- 2026-11-12: Recovered status String display, credit resource closing and forwarding, and finance heading refresh. Native callees, fields and call order are verified separately from byte shape; every candidate has a fresh complete whole-program build and selected regression checks.

- 2026-11-12: Recovered signed information styling and indexed/tile status messages, preserving the tile-kind twelve skip, unsigned 127 boundary and separately checked space literal. Complete probes retain all non-call/non-mapped-data bytes. The finance shared-menu caller is behaviorally correct but four bytes longer due to MENU's existing two-Word pointer declaration. Full suite: 133 tests, the same seven independently reproduced native baseline failures plus expected generated-status freshness; no additional failures.

- 2026-11-12: Recovered the real calendar object constructor, resolving its ten-byte instance and eight-byte nonvirtual VMT header through expanded data, caller pushes, helper bytes and a compiler size assertion. The complete 222-byte probe preserves all 170 non-address bytes and the filename content. Rebound the managed symbol through the reviewed binding-history owner and taught the project binder to retain qualified constructor symbols; 28 selected checks pass.

- 2026-11-13: Recovered font bitmap initialization and nine-grid allocation/release. The font VMT identity is checked through the native and compiled class-name/instance-size fields, and its virtual LoadFromFile slot and filename remain verified. Heap sizes, pointer-pair relationships and private near returns pass complete strict probe comparisons; each body has its own full build and commit.

- 2026-11-13: Restored both fixed-width font table reads using standard Text I/O and numeric conversion. The full 423-byte discovery span includes a separately identified nine-byte neighboring filename pool; all 315 non-address bytes agree. Expanded the native near-return regression to eight GFX helpers so isolated probe conventions cannot hide a generated far declaration.

- 2026-11-13: Restored ten bitmap canvas handle assignments, the terrain height/kind predicate, and finance state refresh. Complete probes preserve all non-call and mapped-data bytes. Read the stock setters to distinguish Height from Width; the finance refresh uses Height. Each procedure has an independent build, comparison, regression run and commit.

- 2026-11-13: Recovered the finance heading/menu release methods and heading drag method, removing numeric aliases rather than leaving parallel implementations. Linked-method tests verify all non-address bytes, complete stock control setters/Refresh bodies, and the GetCursorPos import ordinal. Each complete isolated probe reaches shape F1 1.00; raw executable equality remains unachieved.

- 2026-11-13: Recovered pressed finance item drawing, both terrain scaling variants, and finance heading mouse-down. Exact instruction shape and complete strict byte checks preserve loops, frame slots and virtual dispatch operands. A separate callee check caught and corrected the earlier finance Visible/Enabled identity error; Enabled is now verified from its compiled body.

- 2026-11-13: Restored finance object dispatch (all 376 bytes exact in its isolated probe), finance file input, all 22 bitmap loading stages, and shutdown resource order. Filename/class VMT checks and stock integer-reader/callee comparisons verify operand identities separately from relocation masking. Shutdown retains a documented ten-byte gap from five externally owned Word-pair pointer declarations. No raw linked equality is claimed.

- 2026-11-13 (G05): recovered GELD MenuImageMouseDown, FormKeyDown and selection painting from their complete native bodies and call frames. The expanded native six-byte item/mode tables have explicit GELD literal owners in managed data metadata. Isolated strict comparisons check 186/222, 304/360 and 336/366 non-call/non-address bytes respectively, plus all literal bytes. Published handler and linked selection regression checks pass; full images still differ and no raw linked match is claimed.

- 2026-11-13 (G05): recovered GFX credit setup with its native VMT and constructor argument protocol, the Byte-to-String name lookup, EREIGN site-coordinate testing and event spawning. Expanded logical initialized data supplies canonical typed literals, with managed ownership notes for later DATAVAL/ANIM/DATEN integration. Credit setup retains a measured22-byte gap; name/site/spawn strict probes check78/92,180/198 and1840/2358 non-call/non-address bytes plus complete literals and jump destinations. No normalized comparison is counted as raw equality.

- 2026-11-13 (G05): replaced the existing text renderer's six empty SDK stand-ins with resolved stock canvas/handle/Refresh and GDI34 calls, retaining its measured one-byte jump gap. Finished lane triage: twelve remaining caller bodies require precisely evidenced cross-lane value-returning prototypes or DATWIN's shared737A pointer export; GFX11A0 remains G04-owned and native0AD5 is genuinely empty. Full140-test check reproduces only seven baseline native failure records plus expected STATUS freshness; Ruff, metadata, forms and documentation checks pass.

- 2026-11-13 (G05): integrated only the three authorized G04 loader/call-map/declaration commits, retaining both findings on append conflicts and regenerating GFX from G04's exact11A0 declaration. Eight loader/call-map tests pass. After ownership transfer, recovered11A0 with205/205 shapes and414/570 actual non-call/non-address bytes; recovered01FC and270F using typed current-ABI views, with13-byte and minus-one-byte code gaps respectively. Company/tax bank bounds come from complete DATEN allocator/loader bodies; managed spans and aliases preserve the existing MAP/DATAVAL owners. Other lanes' bodies/declarations remain untouched.

- 2026-11-13 (G05): restored finance caption drawing, mode-label redraw and the published image-release method. Strict probes verify394/460,439/485 and552/845 actual bytes, plus all branch destinations and bounded logical tables. Retained51-byte, zero-byte and minus-two-byte code-size gaps are documented separately from operand identity. The737A tail view remains provisional until DATWIN.P737A integrates; other units stay untouched.

- 2026-11-13 (G05): corrected the calendar lookback hidden String result, restored finance graph painting and four history rings, then recovered the visible-grid event scan. Complete strict probes check128/140,1048/1262,1162/1293 and1402/2220 actual bytes, plus all branch destinations and event direction tables. Native history allocation3C28 establishes all four block extents. Full builds and35 focused checks pass per body; shared return and MAP backing gaps remain explicit.

- 2026-11-13 (G05): completed finance setup and restored actor path updates and placement previews. Strict probes check2007/2662,2758/3851 and3199/4667 actual bytes, all reachable branch/table targets,62 constructor words and15 resource filenames. Full native allocators establish actor, path, transition, blueprint, dimension and property extents. Current linked data confirms both complete preview-set backing spans; the preview code is smart-linked out pending caller recovery, with no artificial root. Thirty-six focused checks pass; constructor/return-view gaps and cross-lane dependencies remain explicit.

- 2026-11-13 (G05): recovered the complete worker event state progression at18:2CE5. The strict full-body check verifies7608/9498 actual bytes,222 branch destinations,14 distinct far-callee bindings and complete logical timing/frame/direction/site tables. Full build and37 focused checks pass. Eighteen redundant address calculations and15 current-ABI return views retain a165-byte code gap; THINTERG3E51's newly evidenced Integer result remains an owning-lane integration dependency.

- 2026-11-13 (G05): audited all150 native entries in the three lane units and repaired the metadata-only binding of the existing TObj14.Pick method at14:0BE5. Its fresh isolated probe matches all166 bytes exactly; the body itself is unchanged. Final source census: GFX91 candidates, GELD48 candidates plus one native no-op, EREIGN10 candidates; no unbound entries or empty recovery bodies remain. Shared integration contracts remain explicit and no raw-link equality is claimed.

- 2026-11-13 (G05): verified the authorized direct-head call-map correction explains the emitter census change, replaying the previous mapper against the same native image before updating its fixed-count regression. All11 focused chain/loader checks pass. Final148-test suite retains only seven independently reproduced native baseline failure records plus expected STATUS freshness, with one skip; Ruff,1304 metadata bindings,23 forms and27 documentation pages pass their checks. Lane source census remains91/48/10 candidates and one GELD native no-op, with no body blockers.

## 2026-11-13: integrate work/hd-g05

Conflicts: `tools/gen_tree.py` kept both lanes in `_MEASURED_TYPES`, method locals and bodies (G05 Geldmenuform beside G04/G01/G03 entries); the GFX free-body hunk took G05's recovered `Proc6_11A0` and `Proc6_13DA(Value: LongInt): String` over the shared declaration-only stubs. `rebrew-data.toml` kept both lanes' new rows (no duplicate keys). `tools/gen_rebrew_functions.py` kept the merged version: its reviewed-metadata path binds G05's `TObj14.Pick` (14:0BE5) from the stored symbol, so G05's `NAMED_NATIVE_BODIES` table is not needed. Shared test files kept the merged G04 versions. Cross-lane compile fixes: G05's GELD/GFX VMT constants now name G04's `TControl24.Slot08/0C/10/18` methods (same ADDRESS bindings); G05's word-ABI calls to the SEG24 constructors `TButton24.Proc24_083B`, `TToggle24.Proc24_0559`, `TLabel24.Proc24_02A2` (GELD 14 setup, GFX 6:3C42) go through typed-constant word views, a marked shortcut until GELD/GFX declare their derived object types, so those call sites use an indirect far call instead of the native direct one. G03's DATWIN 4:1E9B now calls `GFX.Proc6_22DE('')` (native `mov di,1E7Dh; push cs; push di`, a code-segment literal) and `GFX.Proc6_228D(Scratch.DateText)` (same pushes as before). G01's DATEN 2:2C8B calls `GELD.CloseFinanceWindow(@GELD.TFar14L(MAP.G6F04^))` (native `les di,[6F04h]; push es; push di`). `test_credit_mouse_dispatch_preserves_native_slots` now reads TCreditform from the same compile-only credit probe as the instance-layout test, because G01's native startup no longer creates that form. Gate: build, generator check, unit tests with only the known failures.
- 2026-11-12: HIGHSCOR 8:0x0FB0 now clears the two native word cells through existing MAP storage. Frozen Delphi build succeeds; isolated comparison measures shape F1 0.93, not byte identity. Unchanged-source native control reproduces seven failures with these local inputs; see findings.

- 2026-11-12: HIGHSCOR 8:0x154D reset wrapper measures eight-of-eight instruction shape; START 11:0x0DB1 reorder loop measures 21-of-21 with the native 60-byte extent. Both reuse existing storage and retain native return widths. Isolated shapes exclude addresses; neither result claims raw byte identity or full-program linkage.

- 2026-11-12: Recovered all eight START byte-order selection callbacks (0DED through 13CE), one procedure per commit. Each full 215-byte probe has 62/62 instruction shapes; native row omissions were checked independently. A separate build of the complete generated START record confirms all twelve F17C/row field offsets, so the probes are not relying only on reduced scratch records. No raw-byte verdict or new reachability root is claimed.

- 2026-11-12: Recovered HIGHSCOR object/buffer release and linked-list cleanup/insertion/lookup, preserving native allocation sizes and the Fehler!! fallback. Recovered the map-file scan and cached list refresh; the pointer-head clear now also matches all instruction shapes, superseding the earlier extra-XOR candidate. Each body has its own build, measurement and commit.
- 2026-11-12: Recovered START shutdown and three mode callbacks, with native field offsets checked against the generated record. Strict isolated byte controls preserve field/stack offsets and constants; call and global address operands remain separate.
- 2026-11-12: Recovered the date-menu editor key callback with its native 14-byte cleanup. A native regression test rejects the old image and checks 48 non-operand bytes in the rebuilt published method; 49 focused tests pass. Full check retains seven reproduced baseline native failures and stale status, with one skipped test. Iterated-DGROUP and unresolved action bodies remain limitations.

- 2026-11-12: Recovered both date-menu pointer forwarders and START's 27-object release, preserving F3460-first ordering. A temporary root against the actual generated source checks all 304 non-call release bytes and all 27 Free callees; it is not added to the game. Main-tree build and 49 focused tests pass; data/call placement remains separate.

- 2026-11-12: Recovered the 777-byte score sorter and its complete 4690-byte packed heap layout from allocation, strides and field accesses. The actual-source probe checks 699 non-operand bytes and all nine string-copy callees. Individual string swaps preserve clipping and untouched tails; no original DATA interpretation or new storage is used.

- 2026-11-12: Recovered score insertion, pause close sequence, and score-form hide. Actual-source controls check stack/field/virtual-slot bytes; score hide retains one documented extra pointer reload. Main-tree builds and 49 focused tests pass per body; whole images continue to differ.

- 2026-11-12: Recovered both score close forwarders, four-line hint loading, score-column clearing, sixteen highscore text rows, score-buffer allocation and forty startup text reads. Actual-source byte controls preserve all field/stack offsets and filename contents with address operands excluded; one function per build, focused test run and commit.

- 2026-11-12: Recovered Help.bmp setup, all six scenario callbacks and the byte-valued numeric selection callback. A temporary expansion/control resolves native near-VMT 1492 to complete callee bodies; no loader change was made. Actual-source controls retain field/virtual-slot bytes and reject the former string-array conversion and wrong Tag-field assumption.

- 2026-11-13: Recovered both file-list scroll callbacks with 58/66 fixed bytes each, and the loading-form launcher with one measured pointer reload gap. Logical DATA plus constructor evidence resolves the scroll virtual slot and the code-resident TLadenForm class identity. Main-tree builds, 49 focused tests per body, and documentation checks pass.

- 2026-11-13: Recovered menu hit testing, both text offsets, bitmap rectangle restoration, bitmap-dialog opening and both caption helpers, with per-body actual-source controls and focused tests. Verified all four remaining native seven-byte no-ops against distinct rooted call targets; their empty source is intentional. No game-execution or whole-image identity claim is made.

- 2026-11-13: Recovered map loading, file-list selection and startup display. Actual-source controls retain the string ABI, selected-row fields and forty display offsets; extra procedure-pointer storage and receiver reloads are measured compiler gaps. Main-tree builds and 49 focused tests per body pass; whole-image identity remains unverified.

- 2026-11-13: Recovered file saving, pause setup, pressed-menu rendering, highscore rows and highscore display, one measured procedure per commit. Pause/menu/rows retain native sizes with all instruction shapes; saving/display retain explicitly checked local-pointer/reload gaps. Actual-source controls and 49 focused tests pass per body; whole images remain different.

- 2026-11-13: Final G07 lane audit accounts for all 75 original empty bodies: 67 recovered, four native seven-byte no-ops verified, and four concrete dependencies recorded separately (DS:737A storage and three relocated near-VMT initializers). Final frozen make check: lint passes; 131 tests, eight failures and one skip. Exact failure-case comparison with `.scratch/baseline-tests.log` reproduces all seven baseline native cases; the sole added case is expected status freshness because STATUS.md/status.json are intentionally not committed by this lane. Independent metadata, 23 form-layout and documentation checks pass. Receipts: `.scratch/final-check.log`, `.scratch/final-lane-audit.json`; runtime game execution and whole-image byte identity remain unverified, with the measured rebuilt image differing from the reference.

- 2026-11-13: Took only the authorized G04 loader commits 7060484/1e435ed; findings append conflicts retained incoming G04 evidence and existing lane receipts. Recovered the four formerly blocked HIGHSCOR bodies separately: 3DC7 239/230 bytes, 355F 475/461, 12BE 611/615, 2BF0 1324/1306 (candidate/native). Added exactly one four-byte MAP pointer owner for DS:737A..737D through the generator and managed metadata. Fifteen source-owned VMT records preserve 94 symbolically relocated slots; independent provider pools, actual constructor-call targets, passed DS offsets and all seven score mode mappings are checked. Main builds and 57 focused tests pass per body. G04 provider-name integration and runtime execution remain separate.

- 2026-11-13: Final resolved-lane audit: 71 recovered bodies plus four verified native no-ops cover all 75 original stubs; no lane blockers remain. Updated only the stale emitter-count fixture after the authorized resolver fix; all eleven chain/loader tests pass with unchanged per-word assertions. Full make check retains exactly seven reproduced baseline native failures plus expected status freshness (135 tests, one skip); lint and independent metadata/forms/docs checks pass. Shared provider integration and runtime execution remain unverified.

## 2026-11-13: integrate work/hd-g07

Conflicts: `tools/gen_tree.py` kept both lanes (G07 TDateimenue locals/body beside G05 Geldmenuform; implementation `uses` keeps G07's unit 8 DataVal/WinProcs/Dialogs and G01's TDUMMYFO/unit 0 and 2 DataVal edges). `tools/test_native_recovery.py` kept G05's finance test and G07's Dateimenue key test. `rebrew-data.toml` kept both lanes' rows except one duplicate: G03 (`DATWIN.P737A`) and G07 (`MAP.G737A`) both claimed `MAIN.0x0022737a`. Kept G03's DATWIN row as the single owner, removed G07's MAP declaration (the last MAP variable, so no later MAP cell moves) and its data row, and pointed HIGHSCOR 8:3DC4's tip-row view at `DATWIN.P737A` (HIGHSCOR already uses DATWIN). Cross-lane compile fixes: G07's HIGHSCOR VMT constants now name G04's `TControl24` slot methods and `TPercent24`/`TButton24`/`TExtendedToggle24` constructors (same ADDRESS bindings); TDateimenue.FormHide (8:1525) calls `SEG24.TList24(PDate8(Self)^.Scroll).Proc24_039D`, and the rebuilt body now starts `xor ax,ax; push ax; les di,[bp+6]; add di,293h; push es; push di` like native. Callers of G07's typed HIGHSCOR/START entries (`InitializeContextHintWindow/3183/3DB1` from G05 GFX 6:36E5/6:3974, `ShowProgressWindow` and `Proc11_1A30/3B61` from G01 THINTERG 0:2466, `Proc8_3A45` and `Proc11_1A30` from G01 DATEN 2:2C8B/2:25DC) now pass `@T(ptr^)`; every native site emits `les di,[ptr]; push es; push di`. Gate: build, generator check, unit tests with only the known failures.
### 2026-11-12: HAUS pointer helper

Recovered the return type and body at 9:392d; a Forms probe reproduced all 21
bytes with no masks. Whole-project build passed; provenance and main-image
linkage remain separate questions. See [the finding](findings.md#2026-11-12-haus-length-prefixed-pointer-advance).

### 2026-11-12: OPTION selection and lane blocker review

Recovered OPTION 12:01dc selection/forwarding with 10/10 probe instruction
shapes and no raw equality claim; added a native branch/call-chain regression.
Confirmed the three native empty callbacks as full seven-byte raw matches in
the rebuilt image. Reviewed all remaining empty HAUS/OPTION identities and
recorded 73 preliminary dependency investigations in [the findings](findings.md#2026-11-12-haus-and-option-remaining-native-dependencies).
Native-test baseline control reproduced seven failures before the OPTION edit;
source/layout and byte-matcher checks are separate from those failing native checks.

### 2026-11-12: OPTION flag wrappers through track 3

Recovered the shared near flag helper and the first 3 far callbacks through
12:024e, preserving the receiver Byte reference and literal ordinal.
Each wrapper built and measured 10/10 probe instruction shapes; native call
placement remains distinct from raw equality. See [findings](findings.md#2026-11-12-option-shared-track-flag-helper).

### 2026-11-12: OPTION flag wrappers through track 7

Recovered the shared near flag helper and the first 7 far callbacks through
12:02a2, preserving the receiver Byte reference and literal ordinal.
Each wrapper built and measured 10/10 probe instruction shapes; native call
placement remains distinct from raw equality. See [findings](findings.md#2026-11-12-option-shared-track-flag-helper).

### 2026-11-12: HAUS recovery through 25ea

Recovered the HAUS allocation/file operations through 9:25ea, each in
a separate build/measurement commit. Native schema/loop regressions check
the source against reference operands. Probe instruction agreement remains
separate from raw operand and whole-image equality; see [findings](findings.md).

### 2026-11-12: HAUS recovery through 3098

Recovered the HAUS allocation/file operations through 9:3098, each in
a separate build/measurement commit. Native schema/loop regressions check
the source against reference operands. Probe instruction agreement remains
separate from raw operand and whole-image equality; see [findings](findings.md).

### 2026-11-12: HAUS recovery through 3339

Recovered the HAUS allocation/file operations through 9:3339, each in
a separate build/measurement commit. Native schema/loop regressions check
the source against reference operands. Probe instruction agreement remains
separate from raw operand and whole-image equality; see [findings](findings.md).

### 2026-11-12: HAUS recovery through 387c

Recovered the HAUS allocation/file operations through 9:387c, each in
a separate build/measurement commit. Native schema/loop regressions check
the source against reference operands. Probe instruction agreement remains
separate from raw operand and whole-image equality; see [findings](findings.md).

### 2026-11-12: television close helpers

Recovered 9:034f and 9:26b7 after reviewing the stock MPlayer/Controls callees.
Probes measured 34/34 and 19/19 instruction agreement; the first routine's
inventory extent includes a two-byte literal after RET, so no complete raw
118-byte match is claimed. The conditional helper retains its Word cleanup
and post-call flag recheck. See [findings](findings.md#2026-11-12-conditional-television-stop-at-926b7).

### 2026-11-12: television movement and house reset

Recovered the 9:1599 hit test, 9:2955 cursor dragging and 9:2a05 reset caller
with complete probe instruction agreement (28/28, 57/57 and 7/7). Checked
the 9:0a54 grouped argument layout separately; its body remains a scaffold.
Native chain and stack evidence, probe limits and runtime dependencies are
recorded in [findings](findings.md).

### 2026-11-12: OPTION song selectors through 3

Recovered the far song callbacks through 12:0479, preserving the
Word ordinal and receiver Byte reference. Each measured 10/10 probe
instruction shapes. The shared 12:02b7 ABI is checked; its body is still
a scaffold. See [findings](findings.md).

### 2026-11-12: OPTION song selectors through 7

Recovered the far song callbacks through 12:04cd, preserving the
Word ordinal and receiver Byte reference. Each measured 10/10 probe
instruction shapes. The shared 12:02b7 ABI is checked; its body is still
a scaffold. See [findings](findings.md).

### 2026-11-12: OPTION animation toggles

Recovered 12:05cb, 0656, 06ba and 071e in separate measured commits.
All instruction shapes agree (25/25 or 30/30); source flag and peer offsets
are checked against native code. SDK refresh and native callee ABI evidence
and remaining scaffold dependencies are in [findings](findings.md).

### 2026-11-12: options and television closure

Recovered the fifteen-object release at 12:231c (79/79 probe instructions),
options closure at 12:0e80 (25/25), and television closure at 9:077a (82/82).
The options ABI repair also corrects both pointer-forwarding callers to
18 bytes/eight instructions. See [findings](findings.md) for operand limits.

### 2026-11-12: stock TypInfo review through GetStrProp

Fresh SDK probes establish the native RTTI helper bodies, including complete
inline float tables. Removed duplicate HAUS placeholders and retired their
source claims through locked, digest-checked metadata writes. These are
library evidence, not game source recovery. See [findings](findings.md).

### 2026-11-12: stock TypInfo review through SetMethodProp

Fresh SDK probes establish the native RTTI helper bodies, including complete
inline float tables. Removed duplicate HAUS placeholders and retired their
source claims through locked, digest-checked metadata writes. These are
library evidence, not game source recovery. See [findings](findings.md).

### 2026-11-12: image buttons and options text

Recovered 9:1939 (92/92 probe instructions) and 12:0ed0 (494/494),
preserving the shared button latch, relative cursor and all 26 text-field
destinations. The ten RTTI helper source claims were separately retired
after complete stock SDK comparisons; those are library evidence and do
not count as game source recovery. See [findings](findings.md).

### 2026-11-12: load and save orchestration

Recovered 9:2a19 and 9:2bae after checking every serializer's native
cleanup and parameter cells. Probes expose the existing foreign Word-ABI
forwarding gaps (409/405 and 454/452 bytes) rather than claiming equality.
Both project builds and file-header/order regressions pass. See
[findings](findings.md) for serializer and second-view limitations.

### 2026-11-12: television keyboard and nested media stop

Recovered the wired 9:26f6 callback and moved its existing 9:26b7 helper
into the correct nested scope. Native BP links, near cleanup and all key
branches are retained. The helper matches 19/19 probe instructions; the
callback retains a measured foreign-ABI forwarding gap. Reviewed metadata
rebinding and Rizin second-view limitations are in [findings](findings.md).

### 2026-11-13: television rendering and mouse controls

Recovered 9:087f, 1a4b and 15e6 with full probe instruction agreement
(161/161, 82/82, 139/139). Recovered 9:1794 with the measured four-byte
foreign-ABI receiver gap. All project builds and focused regressions pass.
The value-template formatter uses the verified custom GFX function through
a local ABI view, with its distinct measured gap. See [findings](findings.md).

### 2026-11-13: queue window and video startup

Recovered 9:12e9 with measured 699/688-byte gap and 9:01bd with 135/135
probe instruction agreement. Verified coordinate and SDK callees against
their own native bodies. Builds, NE comparisons and focused regressions pass;
[findings](findings.md) retain initialized-data and root-provider limits.

### 2026-11-13: event dispatch, playback timer and options state

Recovered 9:0a54 with the measured 18-byte foreign-ABI gap, 9:1b3e with
381/381 probe instruction agreement, and 12:0789 with 525/525 agreement.
The options VMT contracts were cross-checked using logical expanded data,
constructor instructions and native slot bodies. Full builds and focused
regressions pass. [Findings](findings.md) retain data-owner/runtime limits.

### 2026-11-13: completed HAUS/OPTION lane audit

All 78 starting native identities are accounted for: 63 recovered game
bodies, ten retired stock helpers, three raw-equal native no-ops and two
concrete initialized-data owner blockers (9:2d72 and 12:02b7). Their
callee bodies, logical data extents and bounded follow-ups are in
[findings](findings.md#2026-11-12-haus-and-option-remaining-native-dependencies).
The successful combined build supersedes the initially misreported full
build receipts; the missing uses edge and Delphi source constraints were
fixed in separate commits. Final make check runs 169 tests with exactly
the prior eight baseline/expected failures and one skip; no new failure
remains. Metadata, forms, lint and docs checks pass. Some bodies are
smart-linked out of the current program, so isolated shape measurements
remain separate from linked identity and live execution.

### 2026-11-13: logical data integration and last two empty bodies

Cherry-picked only G04 7060484 and 1e435ed as authorized. The first pick
had an append conflict in findings; its evidence text was kept intact
alongside the G08 receipts. Code applied without conflict. Logical-segment
tests pass and DATAVAL covers both 256-byte map headers and all seven
13-byte track-name rows. Landed 9:2d72 (129 bytes, 55/57 positional shapes,
F1 .98) and 12:02b7 (408 bytes, 130/130 shapes) separately. Their complete
backing spans equal the logical native bytes in the rebuilt DGROUP. Both
locked builds, NE comparisons and focused regressions pass; no raw linked
byte identity or live I/O/media execution is claimed. All 78 starting
identities now reconcile to 65 bodies, ten retired stock helpers and three
native no-ops. See [findings](findings.md) for the exact receipts.

### 2026-11-13: logical category and final follow-up validation

The logical view exposed the deferred 9:0a54 category-content mismatch:
its old shared alias used $18d0 rather than native $199e. Landed a typed
view over the actual DATAVAL payload, verified the full 206-byte span in
the linked DGROUP and rejected the old payload. The measured 2215/2197-byte
foreign-ABI gap remains. No other direct DATAVAL source-shift exception
was found in the lane. Rechecked smart-link removal through exact native
caller identities; the missing source edges are outside HAUS/OPTION, and
no replacement entry roots were added.

The imported resolver legitimately changes chain coverage from 773 to 969
of the same 1973 chains. A same-image counterfactual reproduced the old
fingerprint, then the test was updated without dropping any operand/link
assertions. Final make check: 175 tests, the exact eight earlier baseline/
expected failures and one skip, no new failure. Build, logical segments,
focused native contracts, metadata, forms, lint and docs checks pass. The
65/10/3 disposition covers all 78 initial identities with no remaining
empty game body. [Findings](findings.md) contains measurements and limits.

## 2026-11-13: integrate work/hd-g08

Conflicts: `tools/gen_tree.py` kept both lanes' method locals (G08 TFernseher.FormKeyDown beside G05/G07 entries); `tools/gen_rebrew_functions.py` kept the merged HOLIDAY binding and G08's StopTV (9:26B7) binding plus G08's retired-binding rows; `tools/test_native_recovery.py` kept G05/G07's tests, G08's tests and both helpers (`_credit_image`, `_rebuilt_data`); shared emit/segment tests kept the merged versions. Cross-lane fixes, each checked against native call setup with `.scratch/near.py`: G08 HAUS/OPTION callers of already-merged typed entries now pass `var F: file` directly to 14 file readers/writers (native 9:2A19 emits `lea di,[bp-180h]; push ss; push di`), `@DATWIN.TState4(MAP.P6532^)` to `DATWIN.RecenterMainMapViewport` (native 9:0A54/9:1794 `les di,[6532h]; push es; push di`), `@Byte(MAP.G6EE0^)` to `HIGHSCOR.Proc8_2579` (12:0175) and `@Byte(MAP.G71F2[16]^)` to `GFX.Proc6_3C42` (12:01AB, native `les di,[7232h]`); the then-unused far-word views (`MainWords`, two `MainParts`, `SourceParts`, `Parts` and their record types) were removed. Merged callers of G08's typed HAUS/OPTION entries: `HAUS.QueueNewsMessage(A0,A1,A2: Word; A3,A4,A5: LongInt; Flag: Boolean)` from G04 AUKTION (15 calls; `A.Amounts[0]`, `DateValue` or `Record6536^.L204`, native 5:08E7 pushes `es:[di+206h]`, `es:[di+204h]` after one `les`) and G01 DATEN 2:3084 (9 calls; `LongInt(...Data)`, `LongInt(P)` or `PLong2(@MAP.W5530)^`, native one address computation per LongInt); `HAUS.SaveTerrainMapToFile(PPath2(@MAP.TileAnchorA[$1E2])^)` from THINTERG (native `mov di,5272h; push ds; push di`); `OPTION.Proc12_0789/0E80(OPTION.TRecP(...^^))` from DATEN (native `les di,[6EDCh]`). Test updates: G08's source-text assertions follow the typed call text, and `test_qualified_bindings` builds complete binding-history events because G08's generator validates them with Rebrew's `retired_binding`. Gate: build, generator check, unit tests with only the known failures.
## 2026-11-12 — schluss reset and callback pass

Recovered the three pointer/counter resets at `13:$19AC/$19BE/$19D0`,
reusing MAP storage through absolute aliases. Each complete isolated reset
probe agrees on 9/9 instructions; none is a raw-byte match. Recovered the
published `$198A` key callback with a complete 17-byte comparison excluding
only its four-byte call operand. Reviewed runtime `33:$019C/$033C` and
recovered the `$2435` disposal loop (22/22 probe instructions). Native
integration baseline control reproduces seven existing failures across five
tests. [Finding receipts](findings.md) retain inputs, limits and next steps.

## 2026-11-12 — nested cleanup and scalar table contracts

Recovered the other two small disposal loops, the parent-list disposal and
the signed node lookup in SCHLUSS. Complete probes preserve the respective
22/30/38-instruction bodies; an additional byte check includes stack slots,
branches and cleanup while excluding only observed data/call operands.
Recovered SEG15's `$057A/$014C` numeric getters and `$075F` random initializer.
Caller review used the existing NE chain walker for later sites omitted by
the direct-head map. No raw segment-34 data was interpreted; integration
reported iterated DGROUP data as a pending loader issue in another lane.
[Finding receipts](findings.md) retain the narrower evidence scopes.

## 2026-11-12 — scalar ABI and cleanup dependencies

Completed the remaining numeric getter/setter, corrected the storage views
for observed index eight, and recovered the two-period Real/Sin/Round
calculation. Both SEG15 state frees and the tile gate were measured; the
nested SCHLUSS lists now call the runtime free directly. Parent-node
initialization matches all 84 instructions and 225 non-data/call bytes.
Form cleanup retains a measured three-byte receiver reload gap. Named
stock-library controls distinguish Stop/Eject/Close and reject Rewind.
Current ordinal imports remain identical to the local baseline (224), with
17 reference imports still missing. [Receipts](findings.md) state each scope.

## 2026-11-12 — tile operand and generated calling scope

Cross-checked the tile gate's `$5508` load against GFX and the contiguous MAP
pointer declarations; corrected its binding to MapTileMid. Corrected four
near markers whose separator had caused far declarations in generated source.
Regression checks cover the native map slot and actual generated scope.
[Findings](findings.md) distinguish those checks from isolated probe scores.

## 2026-11-12 — parent lists and state allocation

Bound object cleanup to the measured TObject.Free provider, recovered tile
recount, full parent-list initialization, removal/renumbering and the 411-byte
state allocator. Each complete control preserves all non-call/data bytes;
raw images still differ. Verified money argument widths through native caller
pushes and a separate DCC witness. [Findings](findings.md) retain exact counts
and explicitly leave the money body as a stub.

## 2026-11-12 — binary list I/O and guarded transfers

Recovered list writers/readers through independently identified BlockWrite and
BlockRead providers, preserving packed offsets and native I/O behavior. Replaced
both nil-returning nested-list allocators with GetMem before recovering parent
attachment. Placement lookup and guarded debt increase/repayment preserve every
non-call/global-address byte in complete controls. The full check found only the
seven previously reproduced native failures plus excluded status freshness;
139 tests ran and Ruff passed. [Findings](findings.md) retain scope and limits.

## 2026-11-12 — low cells and placement constructors

Cross-checked code-typed Byte cells against a read-only expansion of iterated
DGROUP, without patching the loader or generated data units. Recovered balance
lookup, packed actor state, placement insertion and both coordinate constructors.
Named controls identify BringToFront and reject Show/SendToBack. Each complete
control preserves all non-call/global-address bytes; current initial data and
whole-executable identity remain open. [Receipts](findings.md) give exact scopes.

## 2026-11-13 — coordinate lookup and teardown

Recovered dispatch-selected lookup/flag update and packed placement removal.
Bound both nested removers directly to FreeMem, rejecting an early-Exit spelling
that added a receiver reload, then recovered both coordinate removers and their
parent backreference cleanup. Every retained complete control preserves all
non-call/global-address bytes. [Findings](findings.md) record the counts,
uninitialized-result behavior and current initial-data limitation.

## 2026-11-13 — coordinate records and lexical frames

Corrected the stored-slot view from pointers to coordinate pairs after reading
the actual DATEN callee. The constructor control remains byte-identical to its
previous compiled control. Recovered slot cleanup with a measured three-byte
code/four-byte unused-frame gap under the existing two-Word interface; a record
parameter control removes that gap. Recovered the line-skip runtime binding and
the cell-clear helper's true lexical-parent context while keeping its parent
main classified as empty. [Findings](findings.md) separate controls from raw
matches and preserve all current limitations.

## 2026-11-13 — form receivers and map removal

Recovered highscore activation with a measured two-byte receiver-interface
gap, form display setup with 35/65 non-address bytes equal, and map removal
bookkeeping with 444/474 equal. Recovered published mouse press using the
existing dispatch type after checking expanded VMT relocation chains and
both callees. Its 201/205 comparison preserves every indirect operand;
the remaining four bytes are the direct Refresh call. No raw procedure
match is claimed. [Findings](findings.md) record the controls, private-field
geometry and outstanding initialization/layout limitations.

## 2026-11-13 — numeric projection and ending media

Recovered the matrix projection using record assignment after rejecting an
explicit Move binding to the wrong stock helper. Recovered media finish
and startup with typed form references and verified native field offsets,
property setters, virtual focus slot, playback callees, path bound and code
literal. Expanded relocation-backed device tables and exception names
confirm Open's excluded operands. [Findings](findings.md) distinguish the
272/306, 143/197 and 166/234 caller comparisons from raw byte equality.
The broader 143-test run retains the eight documented baseline/status
failures; no new failure was observed.

## 2026-11-13 — playback timer, event checks and state streams

Recovered the published timer, signed coordinate-based periodic event checks,
and nine-block state writer/reader. Complete comparisons retain 203/267,
284/330 and 146/200 bytes respectively outside verified address operands.
The stream controls independently resolve all nine runtime calls, preserve
all transfer extents and local I/O-check scope, and include the reader's
loader-zero-filled return byte. [Findings](findings.md) retain the physical
199-byte/virtual 200-byte distinction and all execution/layout limitations.

## 2026-11-13 — finance initialization and purchase effects

Recovered ordered finance/list initialization, saturating balance changes
and purchase dispatch. Complete controls retain 199/341, 537/639 and 158/200
bytes outside verified address operands. Foreign string interfaces require
a measured 20-byte/eight-frame-byte call-view gap; the menu's Word Kind
formal requires a measured two-byte widening gap. [Findings](findings.md)
record native callee ABIs, all edge/operand mappings and their integration
steps. No raw match or completed game execution is claimed.

## 2026-11-13 — complete dispatch span and statistic records

Extended the two placement dispatch views through native class 11 after
reading the classifier and expanded logical data. Their controls retain
244/262 and 230/248 non-address bytes. Recovered placement registration with
the complete 204-byte grouped statistic layout and allocator-bound parent/
global views. Its direct control retains 788/884 non-address bytes; the
existing foreign classifier declaration requires a documented four-byte
callback-frame gap. [Findings](findings.md) record all extents, callback ABI,
operand/edge checks and outstanding initialization/layout limits.

- 2026-11-13: Recovered SCHLUSS static ending renderer 13:$1340 from native code and expanded VMT evidence; measured 595-byte/200-instruction agreement and 533 unchanged non-address bytes.

- 2026-11-13: Recovered SCHLUSS parent merge and ending playback selection, plus SEG15 line refresh and typed placement inspection. Direct controls reproduce 646/798/542/501 native bytes respectively; the parent merge retains a measured four-byte code/frame gap for the existing external record-return entry. Literal contents, case targets, native output semantics and focused checks were verified.

- 2026-11-13: Recovered SEG15 line-placement caller, removal statistics, map-cell registration and complete demolition dispatcher. Measured direct native sizes 744/907/778/2662 bytes; demolition and its 156-byte nested helper also agree in the retained full-source probe. Corrected the existing 22-byte removal forwarder's near annotation and reran the focused checks; the broader 144-test run retains seven known native failures, expected generated-status freshness failure and one skip.

- 2026-11-13: Completed the remaining SCHLUSS native setup bodies: ending text loader 13:$0288 and bitmap/object setup $09A5. Direct controls reproduce 1783/1141 bytes and 688/465 instructions; retained full-source call views have measured +26/-2 code-byte gaps. Verified the lexical skip helper, case table, bitmap literals, constructor stack slots and six bounded existing VMT views. All native empty bodies in SCHLUSS and SEG15 are now implemented; absolute layout, shared initialization and full execution are still unverified.

- 2026-11-13: Removed four unused addressless aliases in separate verified commits after completing all native empty bodies in the two assigned units; no native coverage credit was taken for alias deletion.

## 2026-11-13: integrate work/hd-g09

Conflicts: `tools/gen_tree.py` `_MEASURED_TYPES` took G09's unit 13 (SCHLUSS) entry and kept G05's unit 14 (GELD) entry, each changed only by its owner since the merge base, plus G09's new unit 15 entry; method locals/bodies and interface `uses` kept both lanes. Cross-lane fixes checked against native call setup with `.scratch/near.py`. G09's SEG15 callers of typed ANIM/EREIGN entries: 15:0002 pushes `es:[di+5]; es:[di+3]` after one `les`, so T44/T27 gain an overlay `XY: LongInt` variant over `X,Y` (layout unchanged) and call `EREIGN.Proc18_1A25(XY)`; 15:1D21 and 15:2396 push the two coordinate parameters as one stack LongInt (`[bp+12h],[bp+10h]` and `[bp+0Eh],[bp+0Ch]`), expressed as `XY: LongInt absolute Y` and `C2R2: LongInt absolute R2`; 15:280B uses `LongInt(At)`, `LongInt(Pos)` and a TNode `XY` overlay. SCHLUSS 13:01B3 calls `HIGHSCOR.Proc8_2579(@Byte(MAP.G6EE0^))` (native `les di,[6EE0h]; push es; push di`) and drops its far-word view and resolved shortcut note; SCHLUSS SEG24 constructor slots name G04's object constructors. Merged callers of G09's typed SEG15/SCHLUSS entries now pass LongInt amounts (`Proc15_01E7` from AUKTION, DATEN, DATWIN; `Proc15_0466` from THINTERG; `Proc15_05C6/061B` via `LongInt(Amount.Words)` from GELD; `Proc15_1D21` from AUKTION), `@F` to `Proc15_33E5/34AD` from HAUS, and `@Byte(...^^)` to `SCHLUSS.ShowQuitMovie` from DATWIN. Far-word views left unused by these rewrites were removed. Gate: build, generator check, unit tests with only the known failures.
## 2026-11-12 - recover DARSTELL bitmap blit

Recovered 10:0002 through local views of existing storage and stock canvas/BitBlt calls. A full 114-byte probe comparison preserves constants and field offsets while excluding call fixups and DS placements. The broad shape comparison alone missed swapped raster-operation words; the stricter regression caught and corrected them. The ordinary build succeeds and contains the same complete masked body; no raw-match verdict is assigned. Kuna rejects the NE container.

## 2026-11-12 - recover menu forwards and accounting arithmetic

Recovered MENU 0BE9 (16 bytes) and 0123 (41 bytes), plus ABRECHNE 0829 (58 bytes), with complete retained-probe checks distinguishing excluded DS/call operands from literal constants, fields and stack cleanup. Both menu entry points remain unlinked in the ordinary build. Added no synthetic startup roots. Detailed scopes and commands are in findings.md.


## 2026-11-12 - withdraw the encoded coordinate binding

The iterated-data report was cross-checked: native DS:$12C0 has coordinate pairs in the logical expansion and unrelated values in the encoded stream. Withdrew 10:0002's DataVal.Pair12AA alias and restored its stub pending G04's loader fix and regeneration of logical storage. Its complete-body code-generation receipt remains evidence, but it does not prove a valid data operand. Other retained procedures do not read the encoded coordinate table.

## 2026-11-12 - identify stock Printers bodies

Classified eighteen DARSTELL tail stubs as library-derived using complete-body comparisons against a stock PRINTERS.DCU probe and its same-invocation Printers CODE map range. Twelve preserve every byte outside DS and far-call operands; the other six retain the reviewed address/near-call differences documented in the origin receipt. Preserved library origin during metadata regeneration. No verdict or original linked-provider claim was added.

## 2026-11-12 - recover accounting table and scalar clamps

Recovered ABRECHNE 0709 (109 bytes), 097F (73 bytes) and 0907 (120 bytes). Complete retained-probe checks preserve signed indexing, clamp constants and the native subtraction after division, and check DS field offsets relative to G4AEE. Bounded native relocation-chain walks resolve the System arithmetic and GFX min/max callees. The whole program builds; retained-probe agreement is separate from linkage and no managed byte verdict was assigned.

## 2026-11-12 - recover record and list accounting

Recovered ABRECHNE 0A56 (181 bytes), 05D9 (83 bytes) and 0B0B (355 bytes). Full retained-probe checks preserve record strides, signed divisor branches, field offsets and list traversal. Neighbor-relative operand checks bind the dynamic pointer cells and shared cursors without copying data. The 0B0B probe also preserves both near-call displacements. No actual linked equality or new verdict is claimed.

## 2026-11-12 - recover filtered totals and menu adjustment

Recovered ABRECHNE 0660 (86 bytes), 00A2 (146 bytes), 0134 (158 bytes) and MENU 01B2 (131 bytes), with complete retained-probe comparisons and neighbor-relative global checks. The MENU change preserves its signed gate, mode order and two distinct LongInt fields. Scalar initialized-data flags were cross-checked individually against logical iteration expansion: $72 agrees at zero, but $71 differs (encoded 9 versus logical 0). No new body relies on the invalid $71 initializer.


## 2026-11-12 - restore near-return source bindings

Restored the generator's literal near markers on seven recovered ABRECHNE bodies after note edits had unintentionally exported them. Added a native-return/interface check so a retained fixture's forced calling convention cannot hide a generated-unit ABI mismatch. The isolated code-generation receipts remain valid for their stated probe inputs; full unit exposure is now verified separately.

## 2026-11-12 - recover bounded coordinate search

Recovered ABRECHNE 179F (169 bytes) and 1848 (418 bytes), and retained the behaviorally correct 1A52 pair forwarder with its measured 50-versus-47-byte compiler gap. Complete retained-probe comparisons cover signed bounds, descriptor strides, ring order and conditional output stores, with relative global checks and independent generated calling-convention checks. The 1848 probe retains the four near calls literally. No raw linked equality is claimed.

## 2026-11-12 - recover menu cleanup and scalar gate

Recovered MENU 014C (52 versus native 51, documented unused local-frame gap), 1B24 (279 bytes) and 02BC (29 bytes), and identified the intentional 0E8B no-op with seven literal probe bytes. Recovered ABRECHNE 062C (52 bytes) using an individually cross-checked initialized flag. Complete retained probes verify pointer fields, block sizes, call order and relative global operands. Stock TObject.Free is also checked literally. Whole builds pass; no raw linked equality or new byte verdict is claimed.

## 2026-11-12 - recover flag streams and bounded arithmetic

Recovered MENU 3C3C (49 bytes) and 3C6D (48 stored bytes plus the proven one-byte NE allocation tail), DARSTELL 264D (74 bytes), and ABRECHNE 0EA1/0DE9/0D10 (150/184/217 bytes). Complete retained-source probes distinguish address operands from literal IO payloads, signed endpoint arithmetic and LongInt evaluation order. All new bodies build. A clean main build independently reproduces the seven native-layout test failures also seen on this lane; the asset-free baseline receipt records that evidence without weakening the tests.

## 2026-11-12 - recover bounds lifetime and pair updates

Recovered ABRECHNE 582F/57DC (69/83 bytes), 1A81 (105 bytes) and 01D2 (181 executable bytes, with the following 16-byte jump table explicitly owned by 0297). Retained 19EA at 106 versus native 104 bytes with the sole high-byte-clear gap documented and checked against a native-derived expectation. Complete probes verify table extents, pointer roots, stack slots and copy order; full builds pass. No raw linked equality or new byte verdict was assigned.

## 2026-11-12 - recover accounting callers and selected-object actions

Recovered ABRECHNE 1AEA (97 bytes with traced predecessor-call placement differences), 1B4B (172 bytes with six literal near calls), 0C6E (172 versus native 162 through a verified existing-entry return view), and 0002 (160 bytes). Recovered MENU 017F (55 versus 51, one receiver reload) and 31ED (41 bytes with a documented LEA/PUSH reorder). Complete retained-source checks cover every candidate byte with explicit gaps; a separate actual-unit retention build verifies the return view's far callback and provider fixup. No raw linked equality or new byte verdict was assigned.

## 2026-11-13 - recover board-copy contracts and accounting input

Recovered ABRECHNE 15DD/16BE as 268-byte candidates versus native 225 while preserving all native used locals, with the complete 43-byte return-view/capture/reload gaps checked explicitly. Recovered MENU 3195 (88 bytes) and ABRECHNE 55EE (494 bytes, frame 514), including full filename content, table extents, line handling and all global operands. Strengthened anchor checks to require complete DS-field sets; all 43 lane tests passed against retained binaries after verifying unchanged compiler inputs. Broad checks reproduce the same seven native baseline failures plus intentional status freshness, with metadata and form snapshots current. No raw linked equality or new byte verdict was assigned.

## 2026-11-13 - recover menu adjustment and rendering table lifetime

Recovered MENU 0235 as a 165-byte candidate versus native135 with the full30-byte callback/capture/branch gap explicitly checked. Recovered DARSTELL 2D4C/2DF8 (172/178 bytes) with all eleven allocation roots, native sizes and release order verified. Complete retained-source probes and generated calling conventions pass; whole builds succeed. No raw linked equality or new byte verdict is claimed.

## 2026-11-13 - recover terrain and calibration streams

Recovered DARSTELL 075E (179 bytes) with its actual Byte return and signed coordinate contract, and 271B (1,585 bytes, frame524) with all eleven table dimensions, read temporaries and filename literal checked. Recovered ABRECHNE 539F/54C0 (289 bytes each) with the full1,099-byte stream layout and all thirteen addresses verified. Recorded the shared DS004C initializer discrepancy without changing the loader or inventing storage. Fresh probes, interfaces and whole builds pass; no raw linked equality or new byte verdict is claimed.

## 2026-11-13 - recover mode conditions and rectangle redraw

Recovered ABRECHNE 042B (231 bytes) and0297 (388 executable bytes plus the following sixteen-byte table owned by042B), checking complete dispatch tables and actual near providers. Corrected DARSTELL 26C8 (56 bytes) to use native signed clamps and the actual near0E68 contract, then recovered21F9 (610 bytes, frame14) with four orientation formulas and verified terrain/range/span targets. Fresh full-body, global, calling-convention and whole-build checks pass; no raw linked equality or new byte verdict is claimed.

## 2026-11-13 - recover published menu mouse events

Recovered actual Tumenuform.BildMouseMove/BildMouseUp bindings as207/354-byte candidates versus native196/275. Full native-derived checks cover their11/79-byte gaps, callback contracts, real published entries, cursor import and literal window setters. Corrected the item dispatch field to a DS-relative Word while retaining278-byte stride; removed unused free aliases. Rebuilt-unit and probe checks pass, as do sixteen form checks. The prior8073431 tree's185-test receipt reproduces only the seven native baseline failures plus intentional status freshness and one skip. No raw linked equality or new byte verdict is claimed.

## 2026-11-13 - recover selector repaint and published press behavior

Recovered MENU0BFB as666 versus native656 with its actual Byte-to-String label contract, all five globals, underscore prefix, near cleanup and ten-byte callback gap checked. Recovered actual BildMouseDown as616 versus native537, preserving selection, DS press dispatch, dragging and double-click height behavior. Full rebuilt-entry checks bind its actual666-byte repaint target; all three mouse handlers, repaint, conventions and sixteen form checks pass together. Whole builds succeed with expected NE inequality; no raw linked equality or new byte verdict is claimed.

## 2026-11-13 - recover menu keyboard and real hide provider

Bound MENU0E92 to actual TForm.Hide, checking its17-byte wrapper and19-byte stock provider. Recovered published FormKeyDown as730 versus native647 with the full83-byte dispatch/branch gap, four globals, actual near repaint and58-byte minimum provider checked. Fresh full-body probes and rebuilt published entries pass; all three mouse handlers and sixteen form checks remain passing. No raw linked equality or new byte verdict is claimed.

## 2026-11-13 - recover visibility and accounting expiry

Recovered MENU2831 (423 bytes), DARSTELL245B (498 bytes) and ABRECHNE5212 (245 bytes), with complete native-derived bodies, global operands, Boolean returns and real range/terrain or far provider identities checked. Recovered ABRECHNE5307 as153 versus native152; its sole added PUSH byte supplies the proven-unused static-link slot. Fresh probes, generated calling conventions and whole builds pass. No raw linked equality or new byte verdict is claimed.

## 2026-11-13 - recover menu text and calibration persistence

Recovered MENU1141 (602 bytes, frame768) with eleven intermediate ShortString reads and the literal umenu.txt prefix checked. Recovered DARSTELL2EAA/313A (656 bytes each), checking all thirty transfers, every global address and the actual DOS40 write versus DOS3F read provider entries. Fresh probes, return conventions and whole builds pass. The shared logical-coordinate blocker for0074 is recorded with its resolved drawing contracts. No raw linked equality or new byte verdict is claimed.

## 2026-11-13 - recover menu presentation and initialization tables

Recovered MENU0EA8 as733 versus native655, preserving frame256 and explicitly checking its78-byte DS-view gap; a far var receiver removed27 more reload bytes. Recovered145F as1727 versus native1733, with sixteen bitmap resources, six symbolic VMT rows,43 real method targets and constructor cleanups verified in both contexts. Static constructor views add eight support-data bytes while shortening six calls; no native selectors are copied. Updated the no-op receiver and retained its literal7-byte body. Four published event checks, sixteen form checks,23 snapshots and whole builds pass. No raw linked equality or new byte/data verdict is claimed.

## 2026-11-13 - preserve native menu painting dispatch

Replaced six manual menu painting dispatch views with the existing old-object call-view pattern. MENU0EA8 now emits655 versus native655; complete normalized bytes and226/226 instruction shapes agree in both probe contexts. Control builds measure exactly78 fewer code bytes and no added data. Tightened VMT slot checking with a failing-operand negative control; all71 lane checks pass. Whole build succeeds; this routine remains unlinked, with no raw linked equality or new verdict claimed.

## 2026-11-13 - recover weighted accounting updates

Recovered ABRECHNE4F64 as684/native686 with two static call views and51 checked DS sites; its existing period owner retains the documented logical-data initializer gap. Recovered0F37 as1702/native1702 with frame236, complete normalized bytes,23 bound near calls,28 far calls and576/576 shapes checked in both contexts. Record assignment selects the actual native fast-copy provider. Fresh targeted checks, generated conventions, metadata1304 and whole builds pass. No raw linked equality or new verdict is claimed.

## 2026-11-13 - resolve rendering redraw helper targets

Repaired DARSTELL2697/26AE/2700 to call native near0E68 with its real six-byte cleanup, and restored signed Integer guards in the first two. Complete23/26/14-byte probes agree after only the verified near-call rebase, with10/12/8 matching instruction shapes. Fresh targeted checks, generated conventions and whole builds pass. No raw linked equality or new verdict is claimed.

## 2026-11-13 - recover viewport scrolling and menu rows

Recovered DARSTELL0144 as1562/native1562, checking52 far bindings including15 actual GDI BitBlts, six globals and573/573 shapes. Recovered MENU02D9 as2316/native2320 with complete normalized bodies, eight literal color-table reads,74 far sites and four bound formatter call views; its eight support-data bytes and read-only four-byte color owner are explicit. Fixed an older pair of tests sharing a build tag after the78-check parallel run exposed the race; both affected checks pass after renaming. Fresh targeted checks, metadata1304 and whole builds pass. No raw linked equality or new verdict is claimed.

## 2026-11-13 - recover line editing and complete layered drawing

Recovered MENU3216 as2598/native2598 with its Boolean result, five Byte inputs, three var outputs, six globals and57 bound calls checked;1004/1004 shapes agree. All79 lane checks pass after the earlier fixture-name repair. Recovered DARSTELL0E68 over its full canonical4943 bytes, with1645/1645 shapes,73 global cells, two address immediates, every layer and twenty BitBlts checked. Corrected only the scratch/convention extent used for the known mid-call false prologue; canonical metadata was already4943. Both probes and a complete normalized body in rebuilt HOLIDAY.EXE pass. Whole build succeeds; no raw linked equality or new verdict is claimed.

## 2026-11-13 - recover complete accounting phases

Recovered ABRECHNE1BF7's48 phases,4368 instructions and native frame8/near ret2. Fresh minimal and Forms probes emit13145/native13165 bytes, with20 static far call views and24 support-data bytes. Complete normalized operands, all branches,105 global cells,13 near and30 far provider identities are checked; CLI reports4347/4368 shapes. Existing globals retain the shared logical-data initializer gap. The whole build succeeds, and this body remains smart-linked out; no raw linked equality or new verdict is claimed.

## 2026-11-13 - close lane verification

At08e5137 the lane contains70 recovered game bodies:36 ABRECHNE,11 DARSTELL and23 MENU; eighteen DARSTELL tail routines retain reviewed Printers library origin. All81 lane checks pass. Fresh make check completes211 tests in319.761s with the same seven recorded native baseline failures, intentional status freshness failure and one skip; no new failure. Ruff and separate metadata1304, generated Pascal27, asset-free forms23 and documentation checks pass. Remaining game stubs are1:0512 and10:0002/0074, with resolved callee contracts and concrete shared logical-DGROUP backing blockers recorded in findings. No raw linked equality or new verdict is claimed.

## 2026-11-13 - resolve logical data and recover the final three bodies

Integrated authorized G04 commits7060484/1e435ed as5cf7665/898e308; the sole conflict was appended findings, preserving G04's loader evidence alongside the existing lane notes. Logical-segment checks pass. Reused read-only G03/G05 storage approaches without new owners. DARSTELL0002 emits114/native114 bytes,44/44 shapes;0074 emits208/native208,79/79 shapes; ABRECHNE0512 emits194/native199,70 instructions and65/70 shapes from five bound call views. Complete checks validate operands, calls, branches and logical initializers. The anchored0512 receiver uses Pad1751[4]; G03's[5] selects the following byte in this layout and is recorded for coordinator review. Whole builds pass; no raw linked equality or new verdict is claimed. The previously skipped check is test_compiled_method_offset_uses_internal_relocation: build/HOLIDAY-empty-frame.EXE was absent.

## 2026-11-13 - verify completed logical-data integration

At e11dc3a, fresh make check completes218 tests in307.554s: the same seven documented native baseline failures, intentional status-freshness failure and one skip, with no new failure. All84 lane checks pass in that run. Corrected two signed-versus-unsigned16-bit address assertions and the stale call-chain census after the G04 resolver update; focused checks pass and the interrupted stale-count run is excluded. Metadata1304, generated Pascal27, asset-free forms23, ruff and docs checks pass. The lane now contains73 implemented game bodies (37 ABRECHNE,13 DARSTELL,23 MENU), with no remaining non-noop game stub blocker. The eighteen Printers routines retain reviewed library origin; no raw linked equality or new verdict is claimed. The skipped published-method integration check requires the absent build/HOLIDAY-empty-frame.EXE fixture.

## 2026-11-13: integrate work/hd-g10

Conflicts: `tools/gen_tree.py` `_MEASURED_TYPES` kept the merged units 13, 14, 15 and 17 and took G10's unit 16 (MENU), each changed only by its owner since the merge base; method locals/bodies kept both lanes. `tools/gen_rebrew_functions.py` kept the merged version, whose LIBRARY-kind handling covers G10's only change there; shared emit/segment tests kept the merged versions. Cross-lane fixes checked against native call setup with `.scratch/near.py`: MENU VMT rows and constructor bridges name G04's SEG24 methods; MENU 10:017F passes `@DATWIN.TState4(P6532^)` (native single `les di,[6532h]`); MENU 10:31ED passes `Point: SEG15.TLinePoint15` as the typed var output (native `lea di,[bp-4]; push ss; push di`) and drops its instruction-order shortcut; ABRECHNE 1:5212 passes `Current.Value` to `SEG15.Proc15_203D` (native `push [bp-2]; push [bp-4]`); MENU 10:014C now calls `Proc2_1931(Pointer(Entries^[Index]), 1)` (native `push es:[di+2]; push es:[di]` with a `push bp; mov bp,sp` frame), for which G01's DATEN 2:1931 declares its formal `A0: Pointer` instead of an untyped `var` (same far-pointer ABI; the body's `PItem2(@A0)^` becomes `PItem2(A0)^`, both `les di,[bp+6]`). Merged callers of G10's typed entries: HAUS passes `F` to six ABRECHNE/DARSTELL/MENU file procedures, GELD 14:01E8 passes `MENU.TOuter16(...^^)` and DATEN 2:08D7 passes `@Byte(...^^)` (native `les di,[6FB4h]`). `tools/test_g10.py` probe stubs follow the typed signatures; the active-selection, menu-navigation and menu-selection tests now compare against unadapted native bytes because the typed calls removed the deviations they encoded; mouse callback checks expect G04's recovered SEG24 entry bytes in the whole build; DATAVAL parsing joins typed `NAME_Lxxxx` pool pieces; the menu-initialization probe stubs SEG24 methods under their native offsets. Gate: build, generator check, unit tests with only the known failures.
## 2026-11-12 - baufen four-mode forwarding

Recovered 3:2265 through the generator with an untyped var address, preserving the native les/push-es/push-di form. Complete 19-byte probe: 9/9 shapes, 11-byte prefix; call operands remain unverified. Full build passes, overlap unchanged at 198,465/672,992; source/form/caller checks pass. Captured the eight baseline suite failures before editing and the unsupported NE input in Kuna. See findings for commands and reference hash.

## 2026-11-12 - overview setters and object coordinate selector

Recovered the six-mode BAUFEN forwarder (9/9 shapes, call operands unresolved), overview vertical range setter and whole-region dispatch (native receiver reuse still differs), and OBJEKT's 19:00ef selector. The selector's complete 209-byte probe passes after only ten coordinate displacements are rebased by one common delta; a regression test checks stack operands and branch bytes without masking them. Corrected the procedure declaration to a LongInt result and preserved native strict ties and the undefined out-of-range fallback. Full build succeeds; current content overlap is 198,486/672,992 with 9,116 same-offset bytes. These are local body/overlap measurements, not raw linked equality.

## 2026-11-12 - overview vertical scroll dependencies

Recovered the vertical value setter (14/14 shapes), position refresh (receiver reload gap), and paired vertical interpolation functions. Typed var receivers remove the mapper reload gaps: each complete 188-byte body agrees on all 176 bytes outside its three runtime call operands. Regression tests compile the actual generated bodies and record layout and pass for both directions. These remain candidates without raw-link placement/provider proof; all procedure commits retain separate receipts in findings.

## 2026-11-12 - overview receiver reuse and timer controls

Resolved receiver reload gaps in 1e4a, 1e25 and 1a49 using typed var receivers and updated all local callers. Their complete bodies agree outside only the explicit call operands. Recovered all four NS/WO scroll timer start/stop controls; complete-body regression tests pass for their non-binding bytes, form field offsets and actual Enabled callees. Recorded the 3660 direction-table integration dependency after reading the two OBJEKT users and all immediate callees; no contents were inferred from unexpanded DGROUP. The full-suite run was interrupted after reporting the known failure pattern and is being rerun; specific selector, interpolation and timer comparisons passed.

## 2026-11-12 - selector check timeout ownership

The full-suite retry hit an outer selector-test timeout while compiler jobs were taking minutes. Rebrew already bounds the Docker compiler run at 180 seconds; the test's independent 180-second parent timeout could kill Rebrew before its own cleanup/reporting completed. Removed that redundant outer timeout so compiler failure remains a test failure with Rebrew's cleanup and diagnostics. Ruff passes. Earlier complete-body selector/interpolation/timer checks passed; the current full-suite retry is still running and is not reported as verified.

## 2026-11-12 - deterministic native regression harnesses

Correction to the preceding timeout entry: 180 seconds is the public compiler API default; this project's configured compiler budget is 300 seconds. The checks now read that existing budget and call compile_ne directly, retaining fresh sibling inputs and the pinned Docker toolchain. Combined the two mapper bodies into one proven minimal harness and the four timer bodies into another, retaining all seven native body comparisons while reducing compiler starts from thirteen to three. The selector API check passed (82.344s); both combined overview checks passed (151.032s). Ruff and docs checks pass. The interrupted/obsolete full-suite retry remains a partial run, including known failures and the superseded selector outer-timeout error; it is not a successful whole-suite result.

## 2026-11-12 - baufen forwarding and object destination search

Recovered 3:39b3's existing-global address forwarding (all nine non-binding bytes agree) and 19:03b3's randomized destination search. The latter's complete 228-byte body agrees on all 204 bytes outside its four calls and four Slots displacements; the actual Word Random callee was checked separately. Corrected the source view to W1 at +2 rather than W2 at +4. Combined the actual object helper regression bodies into one compiler run; both pass with canonical record declarations. Full builds and source checks pass. No isolated result establishes application linkage or final global/provider placement.

## 2026-11-12 - vertical drag and build-menu hit testing

Recovered the bound overview vertical drag callback, preserving all 120 bytes outside its two calls. Recovered the 169-byte build-menu rectangle hit gate, preserving all 165 bytes outside its graphics call; the actual predicate agrees on all 53 bytes. Read the owning initializer/destructor and checked their 512-byte heap calls before declaring the two-row rectangle table view. Actual generated-body regressions and full builds pass. The C-only type binder cannot register the Pascal table; no managed type store was edited. Raw application placement and final providers remain unverified.

## 2026-11-12 - build-menu reset, refresh and cursor wrappers

Recovered 3:399a with all 19 non-global bytes preserved, 3:29f7 with all 24 non-call bytes preserved, and cursor wrappers 3:3d8d/3dad with all 26/35 non-call bytes preserved. Read their complete immediate callees, resolved USER ordinal 17 through import chains, and corrected the private near helper's eight-byte ABI. The cursor fixture initially exported that helper and produced a far call; keeping it private makes the strict regression pass. All combined checks and full builds pass. The complete 134-test suite after hit/reset retains exactly eight baseline failures and one skip; separate lint, metadata, forms and docs checks pass. Raw application equality and shared helper bodies remain unverified.

## 2026-11-12 - native empty callbacks, reset, text and media helpers

Verified both native seven-byte empty callbacks without adding behavior. Recovered the 54-byte state reset using a local view of existing storage, the two 45-byte text forwarders using the initializer/destructor's full 2,560-byte string-table extent, and the 49/60-byte gated media helpers using the existing background form. Complete-body comparisons pass outside only explicit call/global operands; actual Stop/Eject/Close callees agree outside their nested calls. Combined generated-body checks and full builds pass. No raw linked placement, native caller-provider fixup resolution for media edges, or unrecovered shared helper body was claimed.

## 2026-11-12 - block I/O and native segment zero fill

Recovered the five-field save/load helpers using existing MAP.Pad7044 storage and stock System block I/O. Default Delphi I/O checking added five calls; scoped I- preserves the native behavior and restores I+ afterward. Complete caller and runtime comparisons pass outside only explicit bindings. The load's final return byte comes from NE minimum-allocation zero fill: 111 file-backed bytes plus one zero, with no inventory repair. Recorded the range selectors' separately owned logical-data dependency after checking their signed pair types and current split owners. The latest full suite retains exactly eight baseline failures and one skip; new helper checks and full builds pass.

## 2026-11-12 - shared text body and complete call-headed chains

Recovered the shared 207-byte rectangle text body; all 203 bytes outside its one call agree. Investigating that call exposed a map bug: resolving a type2 call head skipped later links of the same native relocation chain. Corrected only that resolver path and added failing-then-passing terminal/cycle/direct-precedence coverage. Native records now independently resolve the text and media edges previously left open. Emitter coverage rises to 969 of 1,973 native chains, with 20 strict split pairs and 23 remaining siblings; updated its stale snapshot and verified its operand rules. The 135-test suite retains exactly eight baseline failures and one skip; specific new comparisons, build and lint pass. The separately owned NE loader remains unchanged.

## 2026-11-12 - heading drag and horizontal mapper dependencies

Recovered the bound heading-drag callback with all 112 non-binding bytes preserved, exact 58-byte min/max and 34-byte setter bodies, and USER ordinal 17. A full-build namespace collision was fixed by placing WinTypes before Graphics. Resolved the horizontal inverse's reversed argument declaration and both mappers' incorrect 110-byte row view: each complete 221-byte body now agrees outside its three runtime calls, using the canonical 176-byte grid rows. Updated all five local forward-mapper calls and removed the obsolete view. Actual generated-body comparisons, runtime CPU/error-binding checks and full builds pass. Geometry allocation bounds and final linked placement remain separate unresolved facts.

## 2026-11-13 - build-menu selection, dragging and buffer release

Recovered the 121-byte selector through initializer-owned twelve-word mode tables, preserving all 113 non-call bytes. Recovered the 134-byte drag callback with existing four-byte point owners, preserving all 92 non-binding bytes and checking actual math/setter bodies plus USER ordinal 17. Recovered the 141-byte six-buffer release followed by Hide, preserving all 113 non-call bytes; verified the nested visibility setter rather than relying on a generic wrapper match. Prefix offsets and existing data owners remain unchanged. Actual generated-body regressions, full builds and source/docs checks pass; final placement, remaining setup/redraw bodies and nested providers are not claimed.

## 2026-11-13 - caption, reset binding and MIDI volume

Recovered the overview caption body with all 139 non-binding bytes preserved and an explicit minimum resource-bank prefix. A canonical BSS layout probe exposed a one-byte error in the earlier reset alias: Pad1751 is word aligned. Added a failing field-address regression, corrected offsets within its 26-byte owner, and verified the green result against both named boundaries. Recovered MIDI scaling with all 94 non-binding bytes preserved; an initial waveform spelling exposed the limits of masked matching, and native/compiled chains now both require MMSYSTEM ordinal 212. Full builds and actual-body checks pass. The latest full suite retains exactly eight baseline failures and one skip; resource extents, setup and final placement remain separate open facts.

## 2026-11-13 - scroll release and build-menu rectangles

Recovered the bound vertical scroll release callback, preserving all 194 non-call bytes, with native restore/Refresh/timer edges checked. The expanded overview fixture also compares the existing 363-byte restore body on all 343 non-call bytes. Recovered the 154-byte build-menu rectangle restore, preserving all 126 non-call bytes; checked the actual Handle getter and native/compiled GDI ordinal 34. Reused existing receiver storage throughout. Read the complete music-start/cycling callees and established the seven string[12] entries; their absent logical-data backing is recorded as an integration dependency. Full builds and targeted regressions pass; raw linked equality and runtime UI/audio behavior are not claimed.

## 2026-11-13 - nested keyboard context and native mode bindings

Recovered the 60-byte overview nested pan helper in its actual parent stack context, preserving all 48 non-call bytes. Replaced the mode painter's empty SDK wrappers and corrected its receiver alias plus all five local calls; its 442-byte body preserves all 400 non-binding bytes and all five dispatch entries. Recovered the bound 415-byte keyboard callback, preserving all 359 non-binding bytes and checking eight near calls plus mode/close/forward bindings. The actual full image retains the parent and preceding helper with those same measured bodies. Full builds and targeted checks pass; no raw linked equality or runtime interaction claim is made.

## 2026-11-13 - toggle drawing and build-menu text dependencies

Recovered the overview toggle's 173-byte pressed-state callback, preserving all 137 non-call bytes with stock Refresh and native sound identity checked. Recovered the 422-byte build-menu mode restore, preserving all 394 non-call bytes and updating its five callers; three forwarding wrappers now bind the measured helper and retain all 15 non-call bytes each. Recovered the 223-byte text row, preserving all 215 non-call bytes, its by-value string frame and renderer arguments. Reused existing table and receiver storage throughout. Full builds and targeted regressions pass within their stated binding exclusions; whole-image comparisons still report differences. No raw linked equality or runtime UI/audio claim is made.

## 2026-11-13 - list rows, logical limits and shared bitmap storage

Recovered the 276-byte list-row renderer with all 264 non-call bytes preserved and the measured rectangle callee bound. A completed 135-test suite retains exactly eight baseline failures and one skip. Independently expanded iterated DGROUP records in scratch to reject encoded row-limit aliases: logical limits are 7/11, while the encoded views are 27749/25975. Recorded that separately assigned data integration blocker for 1a43 after resolving its row renderer and receiver fields. Recovered the 240-byte shared-bitmap copy with all 218 non-binding bytes preserved; a canonical declaration probe proves the existing second-slot operand and array extent. Full builds and targeted checks pass. The loader remains unchanged; raw equality and runtime behavior are not claimed.

## 2026-11-13 - private bitmap variants

Recovered the 244-byte private bitmap copies at 1374 and 1e6d, each preserving all 224 non-call bytes. The complete native diff establishes that both use hit cell 10 while selecting existing fields 19c and 1a0 respectively. Corrected the 1374 forwarding receiver and verified all 13 non-call bytes of its 17-byte wrapper plus its actual destination. Source fields and coordinate operands stay unmasked; storage owners and allocation sizes remain unchanged. Full builds and targeted regressions pass; final placement and runtime drawing are not claimed.

## 2026-11-13 - regions four and six, overview toggle release

Recovered the 244-byte region-4 and region-6 bitmap copies, each preserving all 224 non-call bytes and the existing bitmap slots and coordinate cells. Recovered the bound 260-byte overview toggle release, preserving all 212 non-call bytes, its left-button cleanup and original hit test. Verified the complete 53-byte predicate, both 19-byte refresh callees and native/compiled GDI ordinal 34. Full builds and targeted regressions pass; the latest completed full suite retains exactly eight baseline failures and one skip. Raw linked equality and interactive UI behavior are not claimed.

## 2026-11-13 - paired bitmap captions

Recovered the 264-byte bitmap-and-caption helpers at 1f61 and 2069, each preserving all 240 non-call bytes. Native field, rectangle and caption displacements remain unmasked; the final calls bind the complete measured shared text body rather than a replacement stub. The existing bitmap owner and full hit/string tables remain unchanged. Full builds and targeted regressions pass. Final layout and interactive rendering are not claimed.

## 2026-11-13 - geometry ownership, image bounds and resource teardown

Recorded the map-drag callback's complete initialized geometry dependency after reading its direct callees and expanding native DGROUP in scratch: four twenty-byte records need a complete owner, including nonzero view-zero offsets. Recovered the 263-byte image-bounds helper with all 247 non-call bytes and all four exact 34-byte setter bodies. Recovered the 304-byte resource release with all 228 non-call bytes and verified Free, FreeMem and the nested visibility provider. Matched allocator/deallocator sizes establish six table cells, two twenty-two-cell grid rows and an opaque 256-byte buffer; corrected oversized view bounds and retained all prior body checks. Whole builds and targeted checks pass; independent shape F1 is 1.00 with zero raw occurrences. Runtime behavior and final layout are not claimed.

## 2026-11-13 - record bitmap, static labels and origin copy

Recovered the 293-byte record-selected bitmap body with all 261 non-binding bytes and independent checks of its existing bank and index owners. Recovered the 417-byte static label renderer with all 359 non-binding bytes, allocator/assignment-proven string extents, measured drawing callees and an interior title pointer view. Replaced empty SDK wrappers in the 233-byte overview origin copy and corrected its var slot contracts, preserving all 213 non-call bytes and proving its GDI import. Full builds and targeted regressions pass. No raw linked equality or runtime behavior claim is made.

## 2026-11-13 - build-menu display and state files

Recovered the 234-byte mode reset and 368-byte display sequence with all 198 and 306 non-binding bytes preserved, canonical global owners, measured VCL setters, signed minimum and drawing callees. Recovered the paired 336-byte state writer/reader, each preserving all 284 non-call bytes and binding all thirteen calls to the separately checked stock I/O provider. Native block sizes, order and unchecked I/O policy remain unchanged. Whole builds and targeted regressions pass; raw linked equality, interactive UI/audio and runtime file round trips remain unverified.

## 2026-11-13 - range arguments, layout refresh and hit gate

Corrected the horizontal range setter's first/third argument swap and preserved all 37 non-call bytes. Recovered the 674-byte overview layout refresh with all 598 non-call bytes and nineteen checked destinations, updating all four callers. The full 135-test suite retains the same eight baseline failures and one skip. Replaced the hit gate's empty predicate wrapper and used the compiler-proven var receiver, preserving all 160 non-call bytes and all 53 bytes of its predicate; updated thirteen calls. Recorded the dynamic-label export blocker only after reading the currency formatter's complete body and establishing its actual string-return contract. Whole builds and targeted regressions pass; no raw linked equality or runtime interaction claim is made.

## 2026-11-13 - menu release, heading press and vertical scrollbar

Recovered the 411-byte bound menu release with all 347 non-call bytes and exact helper bindings. Recorded the map-press callback's initialized geometry dependency after resolving its own callees and cursor import. Recovered the 472-byte heading press with all 392 non-binding bytes, the central-branch double-click flag, canonical bitmap/form owners, ClientHeight provider and both GDI/cursor imports verified. Recovered the 502-byte vertical scrollbar press with all 386 non-binding bytes and all twenty-eight call identities, additionally checking three existing drawing/delta dependencies. Whole builds and targeted regressions pass. No raw linked equality or runtime UI behavior claim is made.

## 2026-11-13 - build buffers, press routing and nested sprite clipping

Recovered the 467-byte build-menu initializer with all 399 non-binding bytes and checked allocators, setters and the Show chain. Complete loader evidence corrected the label buffer to ten 256-byte strings while retaining every measured caller offset. Recovered the 601-byte press callback with all 455 non-binding bytes, its independent title-drag branch, existing point/form owners and actual private close helper checked. Recovered the nested 691-byte sprite clipper with all 611 non-binding bytes in its captured stack context, verified heap record counts, the observed HDC prefix, clamp provider and six blit imports. Whole builds and targeted regressions pass. The preview parent is still empty; raw linked equality and runtime interaction/rendering remain unverified.

## 2026-11-13: preview parent, bitmap creation and overview restore

Recovered BAUFEN 0e4d with its real nested 0b9a call: 568/604 parent
bytes and 611/691 child bytes agree outside documented bindings; the
near-call displacement is unmasked. Recovered bound FormCreate 2d12:
476/656 bytes agree outside independently inspected call, VMT, path and
filename operands. Stock bitmap loading retains a measured file-sharing
mode difference (0 instead of native 40h). Native path capacity is 144,
with existing prefix/padding ownership checked by compiler probes.
Recovered UEBERMAP 50de: all 574/682 loaded-body bytes outside its 27
call operands agree, including the final NE zero-filled return byte.
Builds and dedicated regressions pass; these remain candidates without
raw linked equality or runtime execution claims. Full suite after the
preview pair retained the eight baseline failures and one skip.

## 2026-11-13: file loaders and remaining lane audit

Recovered UEBERMAP 41ad (543/715 non-binding bytes) and BAUFEN 080f
(715/907 non-binding bytes), preserving text records, shortstrings,
EOF termination, signed loop slots and real SDK conversions/reads.
Dedicated native regressions and full builds pass; independent shape
comparisons report F1 1.00 with zero raw occurrences. Recorded concrete
initialized-owner dependencies for BAUFEN 23f8/26b9/04e7 and OBJEKT
109f after reading the native operands and actual callees. BAUFEN near
39c2 additionally needs DARSTELL 075e exposed as the evidenced Byte
function rather than its current procedure. No other lane or shared
loader was changed. The remaining empty rows now have specific findings,
including the already measured intentional no-ops and duplicate private
close binding. No new EXACT/RELOC verdict or runtime claim was stored.

Final check after the file loaders: 140 tests in 32.156s, eight identical
baseline failure identities, one skip; Ruff and documentation checks pass.
The recorded failure receipt is `.scratch/check-after-files.log`.

## 2026-11-13: expanded logical data and first unblocked rows

Integrated authorized G04 loader/call-chain commits as da2ca28/ef94959.
Findings conflicts retain both append histories; the code conflict uses
G04. Logical segment and internal-call tests pass; generated DataVal has
19074 logical initialized bytes. Read G03 ANIM/generator references before
reusing non-owning views over the existing DataVal chunks. Recovered
BAUFEN 3904 (62/74 non-binding bytes), 394e (68/76) and OBJEKT 0357
(80/92), each with full build and complete-body/operand regression. No
second initialized storage owner, raw equality verdict or runtime claim.

## 2026-11-13: music start and direction collisions

Recovered BAUFEN 3850 using the existing logical song/path/state owners
(77/117 bytes outside documented bindings). Recovered OBJEKT near 02c3
(124/148) and 0217 (144/172), retaining signed bounds, byte results,
query order and invalid-direction deletion. Full builds and dedicated
complete-body/operand regressions pass. These reuse DataVal initialized
storage and remain candidates without raw linked or runtime claims.

## 2026-11-13: map dragging, list population and music cycling

Recovered bound overview MapBildMouseMove (206/250 non-binding bytes),
retargeting its actual 1349/1485 providers to logical DataVal geometry
(236/316 and 103/127), and retired the duplicate free callback/zero
geometry allocation. Recovered BAUFEN 1a43 list population (267/283),
checking all twelve CS entries and the real row renderer. Native 7f00
allocation establishes 127 names. Recovered 367e music cycling (252/352)
on the shared song/state/path views. Builds and native regressions pass;
independent shapes agree fully, without raw linked or runtime claims.

## 2026-11-13: map press, randomized search and dynamic details

Recovered bound overview MapBildMouseDown (380/444 non-binding bytes)
with exact shift sets, anchors and USER17 cursor call. Recovered OBJEKT
04f9 (518/588) with all six near operands unmasked and its adjacent
98-byte helper pair raw-equal in the isolated build. Removed unused
G3C74 storage in favor of logical DataVal permutations. Recovered BAUFEN
16c8 as a 597-byte behavioral candidate versus native591: the known
foreign string ABI uses G03-style local procedure-variable adaptation.
Its explicit normalized comparison agrees outside bindings; this is not
raw equality. Builds and dedicated regressions pass. Full check after
the map/search work retained the eight baseline failures and one skip.

## 2026-11-13: choice insertion, mouse release and removal

Recovered BAUFEN23f8 (695/705 non-binding bytes), bound published04e7
(630/784) and26b9 (826/830). Verified every excluded global against
canonical MAP/DataVal storage and all36 release callees. The removal
receiver retains its untyped ABI for24 existing foreign callers; a local
absolute view preserves native frame8. Complete comparisons, full builds
and dedicated regressions pass. No raw linked or runtime claims.

## 2026-11-13: near picker and object routing dependencies

Recovered39c2 with the known foreign Byte-return view:979 candidate bytes
versus971 native, with the full normalized comparison documented. Fixed
the actual private M2C71 managed binding and removed its empty duplicate.
Restored near19:0002 and its +2 coordinate field (199/237 non-binding
bytes), then retargeted19:00ef to logical DataVal (189/209) without new
storage. Builds and native regressions pass. Full check after the picker
retained eight baseline failure identities and one skip across151 tests.

## 2026-11-13: object state dispatcher

The frame gap below is resolved by Pascal record views on 2026-12-01;
see the continuation in [[findings#Pascal dispatcher frame (2026-12-01)]].

Recovered OBJEKT 19:109f (10557 bytes with the loader zero) through the
logical DataVal views G03 uses, without new initialized storage. The
probe agrees outside operands except the frame byte (enter 8 against 6,
DCC's four-byte far with temp). Verified all 99 callees by position,
both CS tables and all 590 DS operand owners and offsets in
`tools/test_objekt_dispatch.py`. OBJEKT is not linked into HOLIDAY.EXE,
so no raw linked or runtime claim.

## 2026-11-13: lane placeholder duplicates removed

Removed seventeen unused empty Proc3_/Proc23_ stubs: sixteen duplicate
VAs already bound to recovered BAUFEN/UEBERMAP event methods in
rebrew-functions.toml, and 23:2dd3 lies inside 23:29a2 with no inventory
row. Verified by `cmp` of HOLIDAY.EXE before and after (identical) and a
test_project assertion that the names stay absent.

## 2026-11-13: integrate work/hd-g02

Conflicts: `tools/gen_tree.py` took G02's BAUFEN/UEBERMAP signatures and bodies and kept every other lane's entries; the free-body filter keeps both the merged nested-helper exclusion and G02's 23:4C59/3:0B9A exclusions. Merged callers of G02's typed entries now pass the typed receivers: `BAUFEN.TBuildHit3(MAP.P6516^)` to 3:2A17/2B01/2FA2/3203, `MAP.P6516^` to 3:29F7, `TBaumenue(MAP.P6516).M2C71` for 3:2C71, `F` plus the typed receiver to 3:3350/34A0 and 23:50DE, `F` to 3:3DD6/3E46, and `UEBERMAP.TOver23(MAP.G723A^)` to 23:4B29; the far-word views those calls replaced were removed. `TBaumenue.M2C71` stays public because G01's DATEN calls it. G02's probe tests were adapted to the other lanes' sources: the form cut stops at the first visibility section (create, hit), DATAVAL extraction joins `NAME_Lxxxx` pieces and their alias (hit, ranges, objekt_dispatch), the DARSTELL stub accepts G10's `function Proc10_075E(...): Byte` (picker), and the GFX formatter stub is address-only after asserting G05's `function Proc6_11A0(Value: LongInt): string` (details). Open: 3:39C2's Byte-return view and GELD 14's `LabelTail` view over `MAP.G7372` are shortcuts whose dependencies (G10 DARSTELL, G03 DATWIN.P737A) are now integrated. Evidence: `uv run --frozen python tools/gen_tree.py --check` clean, `./build.sh`, `uv run --frozen python -m unittest discover -s tools -p 'test_*.py'` with only the seven known native failures plus status freshness; `rg -o 'ADDRESS: MAIN 0x0022[0-9a-fA-F]+' src/main | sort | uniq -d` empty.
## 2026-11-12 - recover construction selector byte stores

Recovered BAUEN 21:2CC1 through the generator. The complete 57-byte body agrees
at all 20 instruction shapes in a Delphi probe; global operands prevent raw
equality. The whole-program build does not retain this helper, so the probe result
claims neither linkage nor whole-program operand placement. Unchanged-main
control reproduces seven native test failures with this local build, recorded
in findings; status freshness is also expected while lane status files are withheld.

## 2026-11-12 - recover wave session cleanup

Recovered SOUND 20:2577 with WAVEMIX ordinals 8/10/11, 42 handle slots and
existing-storage views. The isolated Delphi probe has all 34 native instruction
shapes and 114 bytes; assertions verify all non-address bytes, relative wave
layout and imported ordinal identities. Native integration failures remain the
seven reproduced on unchanged main. Whole-file equality remains false.

Correction (2026-11-30): shutdown uses WAVEMIX#9/#10/#11. The earlier
#8 attribution was wrong; the canonical call and retained-body regression
now check the original NE fixup at 20:25A3.

## 2026-11-12 - recover compass record gates

Recovered KOMPASS 7:3682 and 7:3836, resolving native fixup chains to the
SEG24 0409 record predicate and KOMPASS 3A95 receiver. Both complete isolated
bodies agree outside global/direct-call operands (32 and 37 bytes). The
3A95 declaration now preserves its evidenced far object reference; its body
is still a stub. Focused byte-match, generator and form tests pass.

## 2026-11-12 - recover compass text-list lifetime

Recovered KOMPASS 7:385B clear and 7:389D insertion with a 260-byte node,
existing MAP head storage, and native Pascal allocation/string-copy calls.
Complete isolated bodies agree outside data/call operands (66 and 103 bytes).
Both frozen whole builds succeed. Initial-data content claims are withheld
pending the separately owned iterated-DGROUP loader correction.

## 2026-11-12 - recover compass string ABI and sound request

Recovered KOMPASS 7:36A2 Boolean forwarding (51 bytes) and 7:390D string lookup
(112 bytes), both with complete isolated non-address agreement. Recovered
SOUND 20:30B6 request construction with a measured 142/143-byte zero-store
codegen gap; normalized instruction/branch assertions and the WAVEMIX ordinal
check pass. Existing storage is reused; no initial-data content claim is made
while the iterated-DGROUP correction is pending.

## 2026-11-12 - recover compass form closure

Recovered 7:3DFA (42 bytes) and 7:3817 (31 bytes), including complete stock
callee controls for Hide, TObject.Free, Close and SetEnabled. Both isolated
wrappers agree outside their explicit address operands, and focused checks
pass. These are source/body and provider comparisons, not whole-link matches.

## 2026-11-12 - recover list population and sound serialization

Recovered KOMPASS 7:3A13 with the native with-block temporary and 125-byte
isolated body. Recovered SOUND 20:23C9 and 20:232F with the native six-field
block I/O order and reserved 350-byte area. All complete isolated bodies
agree outside explicit address operands; file-I/O and FillChar providers were
checked separately. Source directives preserve native I/O error-checking
behavior. Whole builds and 54 focused checks pass; files remain unequal.

## 2026-11-12 - recover eligibility buckets and form placement

Recovered BAUEN 21:03A6/0523 (381/95 bytes) with full isolated non-address
agreement and code-derived record strides. Recovered KOMPASS 7:1CCF (436 bytes)
with signed coordinates, a mutable receiver and complete stock-callee controls.
Its existing 41-byte SetFlag facade was rechecked after the signature change.
A Docker startup timeout required one serialized build retry; the longer
runtime budget changes no compiler switches or package pins.

## 2026-11-12 - recover form entries and construction budgets

Recovered KOMPASS 1EAC/1EE0 (52/51 bytes) with full isolated non-address
agreement. Restored BAUEN's nested 0167 parent-frame helper and 0221 caller;
their isolated bodies have explicit 7/8-byte gaps from a pure getter inline
and repeated receiver loads. Recovered 0373's full 51-byte eight-player update.
The four requested global cells now have code-derived views; initialized
DGROUP contents and retained placement are still subject to the loader fix.
Whole builds and 54 focused checks pass; no raw byte-match claim is made.

## 2026-11-12 - recover sound dispatch and buffer initialization

Recovered SOUND 0691's eight-way dispatch with a measured 12-byte shared-ABI
adapter gap and verified its complete switch destinations. Recorded 3145 as
a raw seven-byte isolated no-op control and 314C as six initialized bytes plus
one allocation-zero byte, preserving both empty native behaviors. Recovered
0F6C's full 128-byte buffer initializer and complete allocator/FillChar provider
controls. Whole builds and 54 focused checks pass; whole images still differ.

## 2026-11-12 - recover entry bounds and normalized location lookup

Recovered KOMPASS 0AFE/2478 (66/76 bytes), sharing a code-derived 43-byte row
layout, and BAUEN 302E's 82-byte actor cycle including its local slot and
code literal. Grouped SOUND 0002 into two four-byte values; all 36 isolated
bytes equal native without masking. Recovered SOUND 0EC8/0E17 (164/177 bytes)
with full non-address agreement and verified near-helper targets. Rechecked
the 128-byte allocator after sharing its row type. Focused 54 checks pass.
A full make check ran 130 tests: the same eight verified baseline failures
(seven native checks plus deliberately restored status freshness), one skip,
and no new failures; lint passed. No whole-linked EXACT claim is made.

## 2026-11-12 - recover infobox callbacks and bitmap rendering

Recovered canonical infobox mouse-down (114 bytes) and keyboard handling
(122 versus 116 native bytes, a measured six-byte shared-ABI adapter gap).
Recovered normal/pressed entry renderers (183/186 bytes), preserving signed
indices, row fields and native text placement. Verified BitBlt's GDI#34 import
and full handle getter controls. Added a native regression that follows the
published mouse-down callback into the actual pressed renderer and Refresh.
All 55 focused/native checks and lint pass; builds succeed and remain unequal.
Getter VMT/code literals and the documented baseline status-test expectation
remain open, without attributing either to the newly recovered bodies.

## 2026-11-13 - recover infobox group and surface layout

Recovered mouse-up (151 bytes), shared surface/border layout (317 bytes),
entry enabling (285 bytes) and button-group layout (181 bytes), all with
complete isolated non-address agreement. Absolute receiver views preserve
native stack slots without new storage. The native regression now follows
both published mouse callbacks into their actual drawing callees and Refresh.
Verified the complete MaxLong control after signed-width accumulation. Builds
and all 55 focused/native checks pass; unresolved mask extents and shared
callee declarations are recorded explicitly, without raw whole-link claims.

## 2026-11-13 - recover infobox descriptor captions

Recovered descriptor selection (479 versus 476 bytes), group header rendering
(189 versus 190) and footer rendering (441 versus 314). Native callees establish
pointer returns, byte lookup results and hidden string-result destinations;
small caller bridges retain those contracts within this lane. Shared declaration
and concatenation gaps remain explicit. Isolated assembly checks, whole builds
and all 55 focused/native checks pass; whole images remain unequal.

## 2026-11-13 - recover bitmap initialization, map list and dragging

Recovered nine entry bitmap pairs (166 bytes), map-name enumeration (144)
and the canonical compass drag callback (141), each with complete isolated
non-address agreement. Verified the enumeration literal and DOS search
providers; signed 16-bit drag bounds and linked min/max/setter controls now
have a native regression. Builds succeed and all 56 focused/native checks
pass. Whole images and global placement remain unequal.

## 2026-11-13 - recover nearby effects and construction predicates

Recovered sound-event placement (178 versus 168 bytes), construction choice
cost checking (112 versus 96), borrowing/repayment (139 versus 126) and terrain
and neighborhood gates (175 versus 114). Full isolated instruction/branch
checks account for shared-result, pure-getter and static-frame gaps. Existing
MAP storage is reused for pointer, charge and flag views. Builds and all 56
focused/native checks pass; the neighborhood scan body remains pending and
whole images still differ.

## 2026-11-13 - recover construction placement search

Recovered neighborhood conflict (527 versus 351 bytes), footprint validity
(435 versus 305), placement predicate (228 versus 160) and enclosing randomized
search (237 bytes). Complete normalized instruction/control-flow checks account
for explicit static-frame views, return bridges and evaluation order. The
search has complete isolated non-address agreement. A caller-specific signed
cast preserves region IDs above 7FFF despite the shared Word-return declaration.
All 56 focused/native checks pass and builds succeed; native lexical nesting
and raw placement remain open.

## 2026-11-13 - restore native construction search nesting

Restored the search's four predicates one at a time, replacing explicit SS
views and return bridges with native compiler static links. The complete
1167-byte cluster now agrees outside nine globals, eleven far calls and one
external near call; all four internal near-call operands agree raw. This
removes 435 bytes of temporary frame-access code. All 56 focused/native checks
pass and builds succeed. Genuine caller recovery is still needed to retain
the cluster in the whole image; no raw-link verdict is claimed.

## 2026-11-13 - recover coordinate search transfers and bounded walk

Recovered both coordinate-transfer wrappers (94 bytes each) and the bounded
random walk (311 bytes). A combined control also includes the existing
adjacency helper and the nested randomized search. Its full 2044-byte sequence
agrees outside eleven globals and 21 far calls, preserving all seven near calls
raw and the coordinate tables' storage relationship. Builds and all 56 focused
checks pass. These remain isolated measurements until genuine callers retain
the procedures in the main image.

## 2026-11-13 - recover map loading and actor initialization

Recovered selected-map loading (163 bytes), actor-coordinate/state setup
(357 bytes), and construction-rule text loading (177 bytes). Each isolated
body agrees outside evidenced address operands; provider controls distinguish
Hide from Show, twelve-byte cursor rows from byte triples, and Read from
Readln. Whole builds succeed and all 56 focused checks pass. The complete
check still has the eight documented baseline failures; no linked verdict is
claimed for these isolated measurements.

## 2026-11-13 - recover compass and load-window mouse dispatch

Recovered three published mouse callbacks (91, 166 and 209 bytes) and the
211-byte compass mode redraw. Scratch expansion of iterated DGROUP ties the
constructor VMT arguments to actual virtual callees; source uses the native
near-DS VMT ABI without allocating replacement tables. Published callback
regressions keep all indirect-call bytes unmasked. Whole builds succeed and
all 57 focused checks pass; embedded-object constructor integration remains
incomplete and no raw-link verdict is claimed.

## 2026-11-13 - recover queued construction placement

Recovered the tile classifier (297 bytes), queued candidate reader (343),
placement loop (284) and result wrapper (27), plus the compass full redraw
(244). Classifier, placement loop and compass control bodies agree outside
addresses; the 27-byte wrapper agrees raw in its isolated control. The queue
reader retains twenty bytes of equivalent inline-assembly register encoding
differences. Complete callee reads establish cursor and placement ABIs;
shared GFX cursor providers remain unrecovered in this checkout. Whole builds
and all 57 focused checks pass. No linked or stored EXACT verdict is claimed.

## 2026-11-13 - recover actor evaluation and remaining compass callback

Recovered actor construction evaluation (256 bytes, six alternate-encoding
bytes), candidate queue rebuild (393 bytes), local event dispatch (333 bytes)
and canonical compass mouse-down (326 bytes). The latter three isolated bodies
agree outside addresses, including the dispatch table's rebased targets and
native private-field offsets. Named compass storage preserves all form sizes
and published offsets. Builds, all 58 focused/native checks and ruff pass.
The most recent complete check has the same eight baseline failures across
133 tests and one skip. Shared stubs still limit runtime integration; no
raw-link verdict is claimed.

## 2026-11-13 - recover sound names, startup and actor cleanup

Recovered the 1850-byte filename selector, 344-byte mixer initializer and
351-byte actor-effect cleanup. Each isolated body agrees outside evidenced
address operands; all filenames, dispatch targets, mixer import ordinals and
state/array relationships are checked. The initializer's call to the actual
preceding filename body agrees raw. Hardware volume conversion is division
by 655, verified against the native arithmetic helper. Builds and all 58
focused checks pass; device APIs were not executed. Main-image imports remain
225/241 with no extras because startup is not yet retained by a genuine caller.

## 2026-11-13 - recover bounded walks and resource cleanup

Recovered two bounded actor-coordinate walks (355/365 bytes), actor cleanup
(358 bytes) and infobox cleanup (374 bytes). The walks and infobox isolated
bodies agree outside addresses; actor cleanup retains four bytes of equivalent
ADD encoding differences in its required ABI bridges. Native allocator and
callee reads establish array extents, pointer results, cursor destruction and
object-release order. Builds and all 58 focused checks pass. Shared stubs and
unrecovered genuine callers still limit integration; no linked verdict claimed.

## 2026-11-13 - recover cleanup and building/coastal choices

Recovered SOUND low-terrain cleanup (389 bytes outside addresses), BAUEN
building choice (413 bytes outside addresses), and SOUND coastal search
(470 versus native456, fourteen explicit ABI bridge bytes). Native case-table
entries, random generator, terrain samplers, signed division and animation
query controls establish operand and boundary behavior. Whole builds and all
58 focused checks pass; providers and genuine callers remain incomplete.

## 2026-11-13 - recover construction initialization and event decisions

Recovered construction allocation (481 bytes, four equivalent ADD bytes
differ), linked-list building selection (483 bytes outside addresses), paid
event queueing (501 bytes, four equivalent ADD bytes differ) and rejection
feedback (557 bytes outside addresses). Native allocations, packed node/queue
fields, signed arithmetic, case tables and callee contracts are checked.
Builds and all 58 focused checks pass; full133 retains eight baseline failures
and one skip. Shared providers remain incomplete; no linked verdict claimed.

## 2026-11-13 - recover construction streams and infobox actions

Recovered construction save/load streams (620 bytes each, four equivalent
ADD bytes differ in each) and infobox actions (620 bytes outside addresses).
Buffer ownership views, twenty-four transfer counts/order, cursor I/O,
price ladders and complete case-table targets are checked. Builds and all
58 focused checks pass; main imports remain225/241 with no extras. Shared
providers and DataVal span rebinding still limit integration.

## 2026-11-13 - recover tile replacement and dialog construction

Recovered tile replacement (623 bytes outside addresses), actor defaults
(630 bytes outside addresses), and load-dialog setup (692 bytes, three caption
segment-push bytes differ). Expanded logical VMT headers and all35 relocated
method identities are checked against code, extents and the compiled map.
Private field naming preserves the form layout; qualified private metadata
binding changes only native7:3B46. Builds, all58 focused checks, metadata and
lint pass; imports remain225/241 with no extras. Shared providers and runtime
execution remain incomplete; no linked verdict claimed.

## 2026-11-13 - recover ownership and route logic, restore a static link

Recovered footprint ownership (694 versus native695, one indirect getter
bridge) and route extension (739 bytes, four equivalent ADD bytes differ).
Restored the nested choice predicate from112 to native96 bytes outside
addresses by letting the compiler supply its static link. Native stack slots,
branch targets, callee identities and arithmetic controls are checked.
Builds and all58 focused checks pass; full133 retains eight baseline failures
and one skip. No linked verdict or runtime execution claimed.

## 2026-11-13 - recover choice, infobox setup and event validation

Recovered regional choice815, infobox setup921 and event validation970 bytes
outside addresses. Checked nested static links, nine exact bitmap filename
literals, allocation/destruction sizes, event dispatch tables and call targets.
A call-headed NE relocation chain independently confirms the event argument
contract. Builds and all58 focused checks pass; no linked verdict claimed.

## 2026-11-13 - recover terrain, compass setup and infobox formatting

Recovered staged terrain975, compass setup1203, infobox formatter2109 versus
native2114, and event countdown2114 bytes. Strict controls check all other
non-address bytes, branch tables, native field/stack slots and callee bindings.
Expanded DGROUP proves the compass descriptors and exposes external seed A2
as20 while the generated data view contains6; that data repair remains with
its owner. Builds/focused checks pass; full133 retains eight baseline failures
and one skip. No linked verdict or runtime execution claimed.

## 2026-11-13 - finish the infobox reader and audit the lane

Recovered the2528-byte data/text reader outside addresses with every branch,
field width, literal and140 runtime call identities checked. The final audit
accounts for all132 native lane identities, distinguishing native empty
callbacks, canonical callback aliases and the existing unbound SetFlag helper.
Build succeeds; full133 retains eight baseline failures and one skip. Lint,
metadata and docs checks pass; imports stay225/241 with no extras. Input/UI
execution, shared providers and the external A2 data repair remain unchecked
or incomplete; no linked verdict claimed.

## 2026-11-13: integrate work/hd-g06

Conflicts: `tools/gen_tree.py` `_MEASURED_TYPES`, `_RECOVERED_METHOD_LOCALS` and `_RECOVERED_METHOD_BODIES` took the merged entries plus G06's units 7/20 and KOMPASS/Laden/Infobox method entries (no key changed by both sides, checked with an AST comparison against the merge base); the form private-section code keeps G06's TKompassform/TLadenForm layouts ahead of G09's TSchlussform and the generic tail. `tools/gen_rebrew_functions.py` kept the merged version, which already binds qualified `TClass.ProcNN_XXXX` names. `tools/test_native_recovery.py` is the merged file plus G06's three new tests. Cross-lane fixes, each checked against native call setup: EREIGN 18:2CE5 passes `Pos.Value` to G06's `SOUND.Proc20_0E17(Location: LongInt)` (native one `les`, two pushes); G06 callers of other lanes' typed entries: BAUEN 21:2A60 passes `Charge.Value` to G09's SEG15 15:05C6/061B, SOUND 20:0691 passes `BAUFEN.TBuildHit3(P6516^)` to G02's 3:23F8 (native `les di,[6516h]; push es; push di`), SOUND 20:10C6 passes `XY: LongInt absolute X` to G03's `ANIM.Proc17_2C04` and tests its Boolean directly (native `or al,al`), dropping the dead-output asm, SOUND's 22 calls to G08's `HAUS.QueueNewsMessage` pass `0, 0, XY, False/True` (stack `XY: LongInt absolute X` in 20:19D2/1B31/1D5E, an `XY` variant over the same bytes in 20:117E's event and phase records), KOMPASS 7:0C00 now passes `Proc6_11A0(...)`/`Proc6_13DA(...) + ' ' + Text5` straight to 6:23D3 as one `case` with a `with View.Data^` second arm (native frame and temporaries; G05's string formatters remove the hidden-result asm), KOMPASS 7:1899 passes var fields to G09's `Proc15_17A0`, KOMPASS 7:24D6 passes `Node.Ptr`/`Other.Ptr` to DATEN 2:1931/19F1 (2:19F1's formal becomes `A0: Pointer` like G10's 2:1931; native pushes the stored words), and KOMPASS VMT rows and asm constructor calls name G04's `TControl24.Slot0C/Slot10/Slot18`, `TButton24`, `TToggle24` and `TList24` methods. Other lanes' callers of G06's typed entries: HAUS passes `F` to 21:32EC/3080 and 20:23C9/232F, AUKTION 5:0DDE passes `Amount` to 21:0373, DATWIN 4:04BC passes `R01: LongInt absolute R` and `KOMPASS.TObj7(MAP.P65FC^)` to 7:1EAC, DATEN/DATWIN pass `KOMPASS.TModeView7(MAP.G6620^)` to 7:3256, GFX passes `TForm(MAP.P65FC)` to 7:1F69/2302 and calls `TKompassform(MAP.G6620).Proc7_2C04`, START calls `TLadenForm(MAP.G6ED0).Proc7_3B46` (both helpers moved to `public`), DATEN 2:3084 passes `P` to 20:074D. Evidence: `./build.sh`, `uv run --frozen python tools/gen_tree.py --check`, the unit suite, `.scratch/nativedis.py` disassembly of each native call site; KOMPASS/BAUEN/SOUND keep 59/36/39 non-empty bodies, equal to the lane tip. `tools/test_recovered_forms.py` source assertions for 4:04BC and 4:2D31 now expect the typed calls. Gate: build, generator check, unit tests with only the seven known native failures plus status freshness.
## 2026-11-12 - documentation review pass

Reviewed README.md, the AGENTS.md project rules, CHANGELOG.md and docs/ (except this ledger and findings.md) over eight rounds of three independent read-only reviews, at the project owner's request. Each finding was checked against the repository before it was applied; rejected and deferred findings were kept in an ignored decision ledger so later rounds could not reverse them. Renamed `docs/HANDOFF.md` to `docs/investigation.md`. Each repeated rule now has one owner page that the others link: runtime scope in build.md, linkage reporting in evidence.md, overlap freshness in measurement.md, the generator edit flow in source-layout.md, and comment syntax in codegen-patterns.md. Corrected claims against the Makefile, build.sh, test_project.py, gen_status.py and rebrew-functions.toml: `make clean` deletes `.scratch/`, `make generate` rewrites the inventory, address comments are lowercase hex, `status-measure` does not tie the image to the fingerprint, and linkage is reported as unverified rather than as unlinked. Generator wording changed in `tools/gen_docs_index.py` (unit map sources; a second unit in a segment no longer repeats the first unit's role) and docs/units.md was regenerated. The matching fix in `tools/gen_forms.py` ("packs" instead of "compiles" in src/forms/README.md) was reverted, because that file is part of the `gen_status.py` source fingerprint and changing it invalidates the stored measurement until the next rebuild. The AGENTS.md rule about openholiday no longer names Python 3.13, because its pyproject.toml requires `>=3.11,<3.14`. Verified with the knowledge-base test, `gen_docs_index.py --check`, `gen_forms.py --check`, `gen_status.py --check`, the form-source tests and ruff on the changed generator. No build or measurement was run, and STATUS.md/status.json were not regenerated.

## 2026-11-13: integrate work/hd-docs

Conflict: `docs/codegen-walls.md` wall table. Kept the docs branch's calling-convention link on the dispatch-receiver row and its note that `17:0x3A19` is an interior address of `17:0x39B1`; kept the merged removal of `2:0x2225` from the borrowed-destination row, since the merged page explains it as a recovered aggregate return below the table. The `docs/HANDOFF.md` to `docs/investigation.md` rename merged cleanly; no merged page still links the old name (`rg -n HANDOFF docs` matches only the ledger's description of the rename). Evidence: `make docs-check` (27 pages, links and anchors valid), `uv run --frozen python -m unittest test_knowledge_base` in `tools/`.

## 2026-11-13: integration final checks

After merging all ten lanes and the docs branch, `./build.sh` rebuilds HOLIDAY.EXE (816,640 bytes) and `uv run --frozen python tools/gen_status.py --measure` reports 379,439/672,992 bytes of exact 16-byte-window overlap (main: 198,465), 16,588 same-offset bytes (main: 9,125), 1212 non-empty source candidates and 38 empty stubs; complete-file equality is no. The rebuild grew from 321,536 bytes because recovered bodies replace stubs, so overlap is not a percentage decompiled. `tools/gen_rebrew_functions.py --check` reports metadata current (1304 native procedures). The full unit suite (354 tests, one skip) shows only the seven known native failures. `.scratch/bodycount.py` per-lane unit counts (routines, empty, non-empty) are identical on each lane tip and on the merged tree, so no recovered body was lost to a conflict resolution. `rg -o 'ADDRESS: MAIN 0x0022[0-9a-fA-F]+' src/main | sort | uniq -d` is empty.

## 2026-11-15: bump rebrew 6.32.1 to 6.38.0

Pinned `rebrew==6.38.0` in `pyproject.toml` (requirement and wheel URL) and relocked with uv 0.13.6. Besides rebrew, the lock raised click 8.5.0 to 8.5.1, tree-sitter 0.26.0 to 0.26.1 and typer 0.29.0 to 0.29.1 (6.38.0's declared minimums) and dropped zstandard (rebrew now uses the stdlib zstd). Latest release per `gh release list -R maci0/rebrew` (v6.38.0, 2026-11-14). Same tree under both pins, in the same order (`./build.sh`, `tools/gen_status.py --measure`, unit suite): HOLIDAY.EXE 816,640 bytes, overlap 379,439 of 672,992 bytes, same-offset 16,588, identical; `status.json` differs only in `source_sha256`. Unit suite: 354 tests, 7 failures and 1 skip under both, on the same tests. `gen_rebrew_functions.py`, `gen_status.py`, `gen_forms.py` and `gen_docs_index.py --check` all report current under 6.38.0. README version line and the Unreleased changelog entry updated.

## 2026-11-13: DGROUP tables become DataVal views

Lane A of the byte-identity phase (coordinator's assignment). GFX `NameMap6`, EREIGN `SpawnOffsets18` and `EventSites18` were typed constants that duplicated bytes DATAVAL already copies, so DCC allocated 276 extra bytes ahead of DATAVAL. They are now `absolute` views of DataVal pieces cut at their native offsets 0x134C, 0x34B0 and 0x36A0 (unique byte-search hits in the expanded original DGROUP). DATEN's `DataVal.D134E` named the same cells (`2:2493` reads `[di+0x134C]`, [findings](findings.md)), so it reads `GFX.NameMap6` and the D134E view is gone. `test_objekt_directions` now copies a chunk's pieces and alias instead of one declaration.

Measured with `.scratch` copies of the gap-analysis scripts on a `-GS -GD` build: DataVal's DS shift falls from +0x510 to +0x3FC, the delta histogram keeps 8 distinct values over 707 pairs, the census class counts are unchanged, window overlap 379,439 to 386,667 bytes, rebuild 816,640 to 816,384 bytes. Full suite: the seven known native failures, plus `test_status_matches_sources...` because status.json is not regenerated on this branch.

## 2026-11-13: DATAVAL stops copying the library's data

Lane A, second step. DATAVAL copied the whole expanded initialized image, including DCC's 64-byte header and the 3,096 bytes of RTL/VCL typed constants that the stock units emit again after it. `gen_data.py` now copies [0x0040, 0x3E6A). Evidence: both images hold the same header bytes; the rebuilt library block (first public `MsgDlgButtonStyle`) equals the original's [0x3E6A, 0x4A82) in 2,568 of 3,096 bytes, every difference a pointer slot, and its tail stays aligned (`.scratch/cmp_block.py`).

Measured as before: `ExceptList` 0x5B0C to 0x4DA0 (native 0x49E4, so +0x3BC), DataVal shift +0x3FC to +0x3BC, `G4AEE` +0x1C00 to +0xFA8, census class counts unchanged, rebuild 816,384 to 813,312 bytes. Window overlap falls 386,667 to 378,652: the removed copy matched the original verbatim, the stock units' own data differs in pointer slots, and the game segments' share returns from 200,799 to 193,541 (the base value). The remaining +0x3BC is the game units' synthetic typed constants (VMT copies and `Address:@` call bridges).

## 2026-11-13: MAP's BSS block starts at its native offset

Lane A, third step. MAP's block began with `Pad3E93` and a 3,156-byte `MapShift22` whose first 0xBEC bytes stood in for native 0x3E96..0x4A82, the library's initialized data. `MapShift22` is now `array[0..107]` at native 0x4A82 and every record overlaid on it drops 0xBE8 from its leading pad. Evidence: each overlay's first field had native offset 0x4A82 or above (`.scratch/mapshift_users.py`), so no field read the removed span; `Pad3E93` had no users. `test_g10` probes that model the layout (`MapShift22` size, the 0x3E9A base, `Gap004E`, `Gap1600`) now use the native base.

Measured as before: `MapShift22` 0x4E3E and `G4AEE` 0x4EAA, both native + 0x3BC; delta histogram 8 to 7 distinct values, 6,117 of the paired sites at +0x3BC, 509 of 522 affected procedures with a single delta; census class counts unchanged; window 378,651, rebuild 813,312 bytes. Full suite on this tree: the seven known native failures, `test_status_matches_sources...` (status.json not regenerated), and ten `test_g10` probe failures fixed here and rerun green.

## 2026-11-13: BSS duplicates of DataVal cells and of Application removed

Lane A, fourth step. Native game BSS ends at 0x737E, where the stock units' BSS starts (library segment 26 reads 0x737E). The 592 rebuilt bytes after DATWIN `P737A` had no native counterpart: SOUND `W3DCE`/`Pad3DD0`/`B3E23`/`Pad3E24` and OBJEKT `G3CF4` re-declared initialized DataVal cells (SOUND reads 0x3DCE and `[bx+0x3E23]`, MAP reads `[bx+0x3CF4]` and 0x3D54..0x3D5A natively), SEG24 `Pad73AE` had no users, `G74CA`/`P74CA` re-declared `Forms.Application` at 0x74CA, and DataVal's `LoadData` scratch byte was a global. The cells are now `UNIT_VIEWS`, HAUS/OPTION/START read `Application`, and the scratch byte is a local. `test_credit_launcher...` expected the SEG24 slot and now expects `Application`.

Measured as before: `Application` 0x7AD6 to 0x7886 (native + 0x3BC, the shift of every other cell); delta histogram 4 distinct values, 6,144 sites at +0x3BC; census class counts unchanged; window 378,651, rebuild 813,312 bytes.

## 2026-11-13: DCC link order and segment packing rule (lane C)

Added the link-order finding to [findings.md](findings.md#2026-11-13-dcc-unit-link-order-and-code-segment-packing), a "Unit order and code segments" section to [codegen-patterns.md](codegen-patterns.md#unit-order-and-code-segments) and the receipt [link-order.json](evidence/link-order.json). Asked by the byte-identity coordinator as research lane C: why rebuilt segment *i* holds a different unit than native segment *i*. Evidence: toy programs built with `rebrew build delphi … --dcc-args='-$S- -GS -GD'` (receipt lists every spec and result), a first-fit simulation that reproduces all 34 rebuilt code segments from the DCC log, and a scratch rebuild of the tree with reordered uses (v2: native unit at native index for segments 0-23, window +128, same-offset +100, fixup targets unchanged, 554 of 617 DGROUP publics moved). The scratch baseline was byte-identical to `status.json` (`aa1cad93…`). No source, generator or metadata changed: the reorder moves DGROUP, which the concurrent data-layout lane owns, so the plan waits for an agreed order. Verified with `make docs-check`.

## 2026-11-13: lane D, bind the GFX screen roots to their native callees

`Proc6_38A3` and `Proc6_38DA` called ten empty local `FarXXXX` stubs, so smart linking dropped the real procedures. The relocation records at the call sites (`6:0x38A6..0x3907`, read with `.scratch/farsites.py`) name the targets: System `0x1E21` (`Randomize`: DOS 2Ch stored to RandSeed), `0:0x3C01`, `0:0x1E9B` and `0:0x3CEC` (THINTERG; the `0x1E9B` selector names segment 0, not 4), `2:0x064A`, `2:0x0765` (DATEN), `20:0x2F5E`, `20:0x2577` (SOUND), `4:0x3EA6`, `4:0x3F02` (DATWIN). The bodies now call those procedures and the stubs are gone. Reaching `DATEN.Proc2_064A` pulls in `Proc2_000E`, whose native caller site 2:0x0054 reaches System `Read(Text, Char)`: the rebuilt System segment is now 9,404 bytes like the original, and library far-pointer targets into System differ only at one Graphics site past that unit's version residual. Census (lane D scratch, nesting-aware): not linked 164 after this change. Both rewritten roots are same-shape against native with only DS/call-target operand differences. Gate: `./build.sh`, `tools/gen_rebrew_functions.py --check`, unit suite with the seven known native failures plus status freshness.

## 2026-11-13: lane D, bind START and OPTION placeholder calls

Relocation records at the native call sites name the targets of six empty local stubs: TStartform.FormKeyDown `11:0x4398` to `6:0x38DA` and `11:0x43D0` to `24:0x19D7`; TStartform.BildMouseDown `11:0x4113` to `24:0x1C1B`; Proc11_27E6 `11:0x3A18` to `11:0x1ED0`; TOptionenform.FormKeyDown (ten sites from `12:0x2DF0`) to `24:0x06C7`; Proc12_14F1 `12:0x2313` to `12:0x0ED0`. The callers now call those procedures. Two callee formals follow the native stack: `Proc24_19D7` takes Shift as a Byte (native caller `mov al,[bp+0Ah]; push ax`, callee `test byte ptr [bp+12h],1`) and C as one far Pointer; `Proc24_1C1B` takes its fourth formal untyped with a `TRectState24` absolute view for `Proc24_006B`. In the rebuild `24:0x19D7`, `24:0x1C1B` and `24:0x06C7` now link exact modulo fixups; `11:0x1ED0` and `12:0x0ED0` link with immediate-operand differences only. Census not linked 145 to 139 (after the census also classified the stock Printers range `10:0x33CA..0x3EA4` as library). Gate: `./build.sh`, metadata check, focused form/binding tests.

## 2026-11-13: lane D, GELD canvas-handle twins

`Proc14_0C8B` and `Proc14_0CBD` called six empty stubs named after selector chain words. Their relocation records name `14:0x0B76`, `TObj14.Pick` (`14:0x0BE5`, Self = P), ExtCtrls `0x0E60` and Graphics `0x56AC`/`0x1F2E`; rebuilt call sites to the same library offsets (`.scratch/libname.py`) are `TImage.Canvas`, `TBitmap.Canvas` and `TCanvas.Handle`. The bodies are now `TImage(Proc14_0B76(N, @P)).Canvas.Handle` and `TObj14(P).Pick(N).Canvas.Handle`; `Proc14_0CBD` takes P untyped and `Pick` returns `Graphics.TBitmap` (DCC 1 rejects a typecast around an object-method result with Error 122; implementation `WinTypes` shadows the unqualified name). All three link exact modulo fixups; census not linked 139 to 138. Gate: `./build.sh`, `gen_tree.py --check`, metadata check.

## 2026-11-13: lane D, MAP circle walker callees

`Proc22_404C` called six empty stubs named after chain words. Relocation records name GFX `6:0x0F8D` (square) at `22:0x4056/40B7/40C7`, `6:0x0F53` (minimum, with LongInt `$27` pushed as `0, 27h`) at `22:0x406B`, and System `0x1D8C` (`Random`) at `22:0x40E1/40F1`. The body calls those; its formals and loop variables are Integer because the native code sign-extends with `cdq` and bounds the loops with `jle`/`jg`. `6:0x0F8D` now links (exact prefix modulo fixups); `Proc22_404C` remains a shape gap only in local slot order and the `1..49` range test. Census not linked 138 to 137.

## 2026-11-13: lane D, MAP spawn-phase walker callees

`Proc22_069F` called thirteen empty stubs named after chain words. Its relocation records (`22:0x06A6..0x0AC2`) name System `0x0182`/`0x019C` (GetMem/FreeMem, confirmed by rebuilt DATEN call sites to the same offsets), GFX `6:0x1F93`, `6:0x0F19`, `6:0x0F53`, SEG15 `15:0x0191` and `15:0x09F6`. The body now calls them. `SEG15.Proc15_09F6` and the five SCHLUSS/GFX procedures only it reaches now link; census not linked 137 to 131.

## 2026-11-13: lane D, GELD line plotter callees

`Proc14_151B` called six empty stubs named after chain words. Relocation records at `14:0x15BA/15FA/165A/169A` name `14:0x14B4` and at `14:0x15EC/168F` System `0x0EA0` (`Round`, matched against the rebuilt SEG15 call site to the same offset). The native argument order is `(K, D, C, P)`, `(K, Round(T), i, P)` and `(K, i, Round(T), P)`; the var record is passed as `PRec14B4(@P)^` (native `les di,[bp+6]; push es; push di`). `14:0x151B` and `14:0x14B4` now match as exact prefixes modulo fixups; census not linked 131 to 130.

## 2026-11-13: lane D, recover TDateimenue.FormKeyDown

`TDateimenue.FormKeyDown` (8:0x1572, 474 bytes) was an empty body, so its native callees `DATEN.Proc2_25DC` and the four procedures only it reaches were dropped. The body is recovered from the complete native disassembly: the SEG24 text control at Self+180h first gets the key (`24:0x19D7` with the byte Shift, the image at Self+17Ch, `MAP.Pad6600[4]` and the control), then for `[]`/`[ssShift]` a case on Esc/Space (Hide, DATWIN 4:24B7), Enter (Self+18Fh := 1 and the control's VMT slots 18h/14h), L/S (`LoadSelectedFileMenuGame`/`ActivateFileMenuSave`), Q (Hide, `TForm(MAP.P6612).Show`), N (`DATEN.Proc2_25DC`), Up/Down (scroll row bookkeeping and slot 14h redraw), and Alt+F4 as in the other form handlers; the image is refreshed last. Library targets were named from rebuilt call sites to the same offsets (Controls `0x22C6` Refresh, Forms `0x56CE`/`0x56E1` Hide/Show). In the whole build the body is same-shape with all 474 bytes in extent; only two immediates and five DS displacements differ. Census not linked 126 to 121 (after also classifying the stock TypInfo range `9:0x392D..0x3E90`). Gate: build, `make metadata`, `test_recovered_forms`, the TDateimenue native test.

## 2026-11-13: lane D, recover the TDateimenue image mouse handlers

`TDateimenue.DateimenuebildMouseDown` (8:0x073C, 654 bytes) and `DateimenuebildMouseUp` (8:0x0A4C, 647 bytes) were empty, dropping `IsFileMenuRegionHit`, `Proc8_04D9` and `Proc8_05A4`. Both bodies are recovered from the native disassembly. Left-button down tests the seven menu items through `IsFileMenuRegionHit(X, Y, n)`, stores the selection in `MAP.Pad6600[9]`, highlights through `Proc8_05A4` with the native (item, argument) pairs 1/1, 12h/11h, 14h/13h, 10h/0Fh, 9/8, 0Bh/0Ah, 0Eh/0Dh, refreshes and plays sound 8; item 2 starts a drag (USER.17 GetCursorPos into `MAP.P6046`, minus the form's Left/Top, ClientHeight := 10h). Then the list's slot 20h, `Proc24_1C1B` and the two buttons' slot 1Ch are tried with short-circuit evaluation. Button up unhighlights through `Proc8_04D9`, plays sound 0Ah and, when the pointer is still on the item, runs its action (hide and DATWIN 4:24B7, switch to `MAP.P6612`, `LoadSelectedFileMenuGame`/`ActivateFileMenuSave` with `Pad6600[8]`, `DATEN.Proc2_25DC`, or restore ClientHeight from the DataVal menu bounds), then tries the buttons' slot 20h. Self is passed as `@PByte8(Pointer(Self))^` to match the native `les di,[bp+6]; push es; push di`. HIGHSCOR's interface `uses` now starts with WinTypes (for `TPoint`; first so `Graphics.TBitmap` still resolves, the existing unit 5/23 rule). Both handlers are same-shape over their full extents (operand differences: call targets, DS displacements, two immediates). Census not linked 121 to 116. Gate: build, `make metadata`, focused form and TDateimenue tests.

## 2026-11-13: lane D, nested MAP tile scanner callees

The nested `Proc22_517B` inside `Proc22_52A4` called four empty stubs named after chain words. Relocation records at `22:0x51AC/51FD/524E` name `GFX.Proc6_1DAA` (Integer coordinates plus LongInt `$70`/`$6C`/`$65`, pushed as `0, n`) and at `22:0x529B` `GFX.Proc6_1D10`. `Proc22_52A4` and `6:0x1DAA` now link exact modulo fixups; census not linked 116 to 115.

## 2026-12-09: TypInfo rows become LIBRARY identities

Rebound the ten stock TypInfo routines at `MAIN.0x0009392D..0x00093E2A`, retired from HAUS on 2026-11-12 without a replacement identity, as `LIBRARY` rows on the identity the four other segment-9 TypInfo rows already use (`library_delphi16_typinfo.h`, `TypInfo_<Name>` / `TypInfo.<Name>`). Status had counted them as unbound game procedures; it now reports 0 unbound and 36 library procedures. Reason: their complete bodies were already shown equal to the stock SDK bodies ([findings](findings.md#stock-typinfo-library-identities-2026-12-09)); only the identity was missing. Evidence: compile probe of the Delphi 1 signatures (positive build, Error 26 negative control); preview digest `5257ab35…` applied through `change_source_bindings_batch`, then `make metadata` and an `analysis` field per row. `tools/test_project.py` now accepts the replaced Pascal stand-in on any binding event (these rows record it on the earlier retire), and the segment-9 layout test in `tools/test_native_recovery.py` counts 57 bound rows, 14 of them TypInfo. Asked by the project owner ("finish this project"). Verified with `tools/gen_rebrew_functions.py --check`, `make status-measure`, the rebuilt German and English checksums (`dfdfe07f…`, `cfdda08c…`) and the two tests above.

## 2026-12-09: tests follow the 2026-12-06..09 renames

`make check` had 184 of 561 unit tests failing (38 failures, 146 errors) after the renaming commits of 2026-12-06..09. The Pascal source was not at fault (both packaged builds matched their recorded checksums); the tests still anchored on old text or built standalone probes without the declarations that moved into unit interfaces. Changes: `_linked_symbols` anchors `ComputeActorAuctionBidLimit` on the renamed `ActorIndex` parameter (132 dependent tests); the linked-data table and state-serializer list use `ActorFrameTable` and `NewsVolume`; text assertions follow the `F` to `StateFile`, `I` to `TemplateIndex`, `Code` to `CategoryIndex` and `Row, Col` to `TileX, TileY` renames, the typed `MAP.PrimaryActorTileStateMap`, `MAP.TTileByteGrid`, and the shared `TSharedMonitor*` and `TFernseher` title-drag fields; probe stubs in the BAUMENU, OBJEKT, overview and g10 tests slice the moved declarations from `src/main` and `src/data` (new g10 helpers `source_types`, `add_types`, `ACCOUNTING_TYPES`, `REGION_TYPES`, `MENU_ENTRY_TYPES`, `MENU_FORM_VIEW`, `RENDER_TABLE_TYPES`). Two g10 probes (`menu_gate`, `menu_release`) now use `WinTypes,Classes,Controls,Forms,Graphics,ExtCtrls` to declare `Tumenuform`. No native byte, field or anchor expectation changed. Verified with `make check`: 561 tests OK, 6 skipped, all generator, status, form and docs checks current.

## 2026-12-09: Wine runtime smoke test

Added a [findings section](findings.md#wine-runtime-validation-2026-12-09) recording that the rebuilt German executable boots, reaches the play screen and opens the finance window under Wine 11.23 with sound off and unmanaged X11 windows, and that Start with wave audio on faults at `0xE57`. README, build runtime scope and TODO item 7 now point to it and still call gameplay unvalidated. Asked by the project owner ("finish this project"). Evidence: headless Xvfb runs driven by `xdotool`, window lists from `xdotool getwindowgeometry`, screenshots kept out of the repo. Verified with `make docs-check`.

## 2026-12-09: Wine smoke test, second round

Extended the [smoke-test finding](findings.md#wine-runtime-validation-2026-12-09): film playback, the overview map and the house build menu work under Wine; the main map view draws a fixed periodic pattern that ignores map content at 16 and 24 bits per pixel (8-bit stays black), and a build click left the balance unchanged. The render tables' source file `DATA/DARSTELL.DAT` was checked present and well formed; the cause is not established. Asked by the project owner ("finish this project"). Evidence: one stepwise Xvfb/`xdotool` session per depth, three generated maps, window geometry from `xdotool`. Verified with `make docs-check`.

## 2026-12-09: runtime validation under 32-bit Wine 8.0

Replaced the Wine smoke-test finding with the [runtime validation](findings.md#wine-runtime-validation-2026-12-09). Root cause of the broken map under the host Wine 11.23 (new WoW64): `ReadHighScoreFiles` reads 4,690 bytes into `HighScoreTablePtr^` (`0DDF:0000` per winedbg), the RTL loads that selector into DS before `int 21h`, and the `trace+int21` log shows the read arriving at `03FF:0000` (DGROUP), overwriting `MapFacing` (DS:`0x7C` = `0x1B`). The [file-I/O diagnostic](independent-probe.md#win16-file-io-diagnostic) now cites this instead of a hypothesis. Under Debian Wine 8.0 (32-bit, from the `rebrew/delphi:1.0-win16` image, run with `--network none --security-opt seccomp=unconfined --ipc=host` against host Xvfb) the German build ran a new game, built a campsite (-8.000 DM), advanced time with month-end costs, saved `MAPS\TEST.map` and loaded it back (date 29 to 21 Februar); with wave audio on and a null ALSA PCM Start did not fault; the English build with the English rip's data reached its play screen. README, build runtime scope and TODO item 7 follow. Asked by the project owner ("finish this project"). Evidence: screenshots and logs in `.scratch` (not committed), winedbg memory reads, disassembly of `8:0x24A8`, `8:0x3183` and System `0x0CB7`. Verified with `make docs-check`.

## 2026-12-09: per-function comparison measured with unreleased rebrew

Added a [finding](findings.md#per-function-byte-verdicts-2026-12-09) with the per-function results of rebrew PR #82 (branch `delphi-verify`, commit `1f4b10a89`), which the user authorized ("Branch and open a PR"): main 251 EXACT, 1016 RELOC, 1 EXTRACT_ERROR (a zero-filled segment tail); english 32 EXACT, 125 RELOC. Evidence: `rebrew verify --no-promote --no-cache --json` per target with that checkout, a segment-by-segment comparison of the raw build, and a one-literal perturbation detected as a 1-byte diff. No verdicts were written; the pinned rebrew 6.119.0 cannot produce them.

## 2026-12-09: parallel test suite and slipcover coverage

The project owner asked for pytest-xdist and slipcover to speed up the Python tests. `make check`, `verify.sh` and `tools/run_tests.py` now run the unchanged unittest suite under pytest 9.2.0 with pytest-xdist 3.8.0 (`-n auto` in `pyproject.toml`); `make coverage` runs it under slipcover 1.1.0. Same results as serial unittest: 561 tests, one failure (the stale `status.json` freshness check, failing before this change too), six skipped. Wall time went from 425.6 s serial to 59 to 62 s on this 32-thread host.

Fixes the parallel run needed: `patch_gen_tree.import_failure` wrote every check to the fixed `.scratch/gen_tree-import-check.py`, so concurrent checks deleted each other's file (two `test_patch_gen_tree` failures under xdist); it now uses a unique `mkstemp` name. `tools/run_tests.py` held `.scratch/proj.lock` across the whole suite, so any selected test that takes the lock hung (`run_tests.py test_actual_owners_keep_both` never finished in 120 s); it now holds the lock only for the `gen_tree --check` step, and tests take it themselves. `test_run_tests` starts a nested suite whose workers reused the outer `gwN` names and overwrote slipcover's per-worker coverage files, so covered lines varied from 4,037 to 5,167 between identical runs; the nested run's environment now drops `SLIPCOVER_*`.

Validation: two parallel slipcover runs both cover 5,168 lines of `tools/`; a serial (`-n 0`) slipcover run covers 5,165, differing only in three `proj_lock.py` lock-wait lines that run only when workers contend. `ruff check tools` and `make docs-check` pass.

## 2026-12-09: per-function verdicts recorded with rebrew 6.120.0

The user asked to merge rebrew PR #82, release it and repin ("Merge, release, repin"), and asked why functions were only RELOC when the whole rebuilt binary matches. The RELOC verdicts came from comparing file bytes: the stock packager spells fixups differently from DCC. rebrew commit `741bcea24` compares loaded bytes (fixups applied as the loader would) and treats equal file bytes with different fixup targets as not EXACT; released as v6.120.0 (`29058e7c8`, tag `v6.120.0`, GitHub release without attached artifacts, as v6.119.0). Repinned `pyproject.toml` and `uv.lock` to 6.120.0. `rebrew verify --target main --no-cache` recorded 1267 EXACT and one EXTRACT_ERROR (`MAIN.0x000e3bf8`, zero-filled segment tail); `--target english` recorded 157 EXACT. Both packaged builds still match the originals (SHA-256 `dfdfe07f…dd07` and `cfdda08c…f7c9`), and `make status-measure` regenerated STATUS. Details: [finding](findings.md#per-function-byte-verdicts-2026-12-09).

## 2026-12-09: scenarios, one game year and highscore table under Wine 8.0

Extended the [runtime validation](findings.md#wine-runtime-validation-2026-12-09) with the checks the user chose ("Run feasible checks"): the scenario dialog lists six scenarios with goals; Touristenfalle ran unattended for 15 minutes from 6 Februar 1996 (19.898.810 DM) to 4 Februar 1997 (18.674.130 DM) with an Island News event and the year-end Finanzen report; Pause, the file menu and Options open and close; Options, TOP shows the High-Scores window (Touristenfalle table: placings 1 to 9, 0 points). Highscore entry needs a scenario result from `ABRECHNE.CheckScenarioOutcome` and was not reached; audible sound (null ALSA) and native Windows are not available on this host. README and TODO item 7 follow. Evidence: German build in `rebrew/delphi:1.0-win16` (Wine 8.0) against host Xvfb, driven by `xdotool`, screenshots in `.scratch/run` (not committed); `output/holiday/setup.dat` compared unchanged with its backup afterwards. Verified with `make docs-check` and `make check`.

## 2026-12-09: game win and highscore entry under Wine 8.0

Extended the [runtime validation](findings.md#wine-runtime-validation-2026-12-09) to the win path, following the "finish this project" goal and the user's "Run feasible checks" choice. A Standardspiel saved on 9 Januar 1996 had its date (the only `09 01 CC 07`, offset `0xBC127`) moved to 20 Dezember 2055; the scenario mode byte (offset `0x9FAD1`, located by the six `SZENARIO/*.HIS` files holding 1 to 6) was 0 and left unchanged. At the January check the Spielende window reported the goal reached with 4 points, and the Standardspiel highscore table showed `Spieler1`, 4 points, -103.980 in place 1; `SOUND\HIGHSCOR.WAV` was rewritten. Mode 7 was rejected because the German `THighScoreTable` has categories 0 to 6 only. Afterwards `HIGHSCOR.WAV` was restored from `output/german-assets` (SHA-256 matches the manifest), the test save deleted, and `setup.dat` compared unchanged. README and TODO item 7 follow. Evidence: `ABRECHNE.HasPlayerWonScenario` and `CheckScenarioOutcome`, `STATEIO.ReadCoreGameState`, `GFX.ReadCalendarDate`, screenshots in `.scratch/run` (not committed). Verified with `make docs-check` and `make check`.

## 2026-12-09: scenario loss, ending film and captured wave output under Wine 8.0

Extended the [runtime validation](findings.md#wine-runtime-validation-2026-12-09) for the "finish this project" goal. ALSA's default PCM in the container was set to the `file` plugin over `null`, so wave output landed in a WAV: the intro films gave 22 s of signal. A Money-Maker save (mode byte 1) dated 13 Januar 1996 was moved to 20 Dezember 2016; at the January check `Abpleite.avi` played (changing frames in 3-second screenshots, 14 s of captured audio for a 14.0 s film) and the Spielende window reported the goal missed with 0 points and no high-score line. `ABRENTE.AVI` ends on a near-black frame (mean gray 0.008), which fits the black window seen after the earlier win. Test save deleted; `HIGHSCOR.WAV` hash and `setup.dat` checked unchanged. README and TODO item 7 follow. Evidence: `.scratch/run/session32snd.sh`, `wavlevel.py`, `burst.sh`, `SCHLUSS.ShowGameOutcomeMovie`, `ffprobe`/`ffmpeg` on the films (not committed). Verified with `make docs-check`.

## 2026-12-09: generated README status graphs

The user asked to update the project stats graphics the way guild-rebrew does. guild-rebrew's `scripts/refresh_readme_status.py` renders its README graphs with the pinned Rebrew's `rebrew.coverage.progress_svg`. New `tools/gen_status_graphics.py` does the same in-process (`collect_status` per target) for `main` and `english` and writes `assets/reconstruction-status.svg` and `assets/function-map.svg`; `make status-graphics` regenerates them and `make check` runs `--check`. Rebrew only scores `raw_link` (linker output, here raw DCC) or `build/<target>`, so the raw-file rows take same-offset and reference bytes from the `dist/` measurements in `status.json` (672,992/672,992 and 689,392/689,392). The corner label is the Rebrew version, not a date, so the check is deterministic. Left out: Rebrew's data view (no data record verified yet, 0 of 165 for main) and the reference-only `holiuvbe` target. Replaced the hand-written `assets/status.svg`. README states why main shows 37 functions without EXACT (36 library-derived, 1 EXTRACT_ERROR, per STATUS.md) and why English shows 157 of 3,496 (157 `ADDRESS: ENGLISH` comments in `src/main`; inventory includes unreviewed discovery heads per `rebrew-project.toml`). Tests: `tools/test_gen_status_graphics.py`. Verified with `make check` and `make docs-check`.

## 2026-12-09: repository-wide prose condensing and token check

The user asked to condense all Markdown and code comments without losing meaning, to record the rule in AGENTS.md, and to check the result against ASD-STE100 and the US Federal Plain Language Guidelines. Condensed `docs/findings.md`, `README.md`, `docs/data-ownership.md`, `docs/game-binaries.md`, `docs/source-layout.md` and comments in 14 `tools/*.py` files. Left unchanged: this ledger (append-only), generated docs (`STATUS.md`, `docs/README.md`, `docs/units.md`, `src/forms/**/README.md`), generated Pascal, and headings (link anchors). New `tools/token_check.py` lists code spans, link targets, addresses, hex values and numbers that occur fewer times than at a git ref; each remaining entry was reviewed as a removed repeat still stated in the same file (`arms.py`, `decompile.py`, `family_diff.py`, `test_chained_head.py`). Comment edits to `tools/gen_tree.py` changed the `status.json` source fingerprint; `make status-measure` re-measured with identical results (only `source_sha256` changed). Plain Language phrase and hidden-verb check (`.scratch/plain_probe.py`, not committed) found 11 hits; eight "additionally" became "also", the rest ("takes precedence", noun "note that") stay. ASD-STE100 was not adopted: its dictionary is not openly licensed, and its length rules are already met by most sentences (`.scratch/ste_probe.py`). Tests: `tools/test_token_check.py`. Verified with `make check` and `make docs-check`.

## 2026-12-09: MIDI output, padded news-picture names and a multi-year run under Wine 8.0

Extended the [runtime validation](findings.md#wine-runtime-validation-2026-12-09) for the "finish this project" goal. MIDI: the host `/dev/snd/seq` passed into the container; `aseqdump -p 14:0` logged 5,543 note-on events from Wine's client 129:0. An unattended Money-Maker run stopped on `Kann Datei Grafik\stonev  .bmp nicht öffnen.`; `DATA/FILENAME.DAT` holds 77 blank-padded names of 105 lines, read verbatim by `MONITOR` and passed to `LoadFromFile`. A Delphi 1 probe (`.scratch/probe/PADTEST.DPR`, built with `rebrew build delphi`) showed `FileOpen` returning -2 for padded names and a handle for plain ones, and a handle for a padded name once a file with that literal name existed. With 53 padded-name symlinks in the local `output/holiday/GRAFIK` (`.scratch/run/padalias.py`, not committed), the run went from 11 Januar 1996 to 16 Oktober 1999 in 15 minutes without a blocking dialog, then ended with the host tool process. The game's `MAPS/Last.map` autosave was deleted afterwards; `HIGHSCOR.WAV` hash and `setup.dat` checked unchanged. README and TODO item 7 follow. Verified with `make docs-check`.

## 2026-12-09: SCHLUSS ending routines laid out one statement per line

The user asked to make the code more readable while keeping the 1:1 byte match. `LoadEndingText` (with its nested `SkipEndingTextLines`), `InitializeEndingWindow`, `PlayQuitMovie`, `ShowGameOutcomeMovie`, `ShowEndingSummary` and `FinishEndingMovie` in `tools/pascal_templates/routines.py` now use two-space indentation, one statement per line, `begin`/`end` on their own lines and spaced `:=`, matching the unit's already-tidy routines (`CloseEndingWindow`, `ShowQuitMovie`). New `tools/reformat_templates.py` built the `patch_gen_tree.py` spec and confirmed every body keeps its Pascal token stream (1460, 785, 120, 547, 408 and 123 tokens); a one-literal change is refused (`tools/test_reformat_templates.py`). After `tools/gen_tree.py`, `./build.sh main` and `./build.sh english`, `cmp` finds `dist/HOLIDAY.EXE` and `dist/HOLIDAYE.EXE` identical to `original/holiday.exe` and `original/holiday_en.exe`. Test anchors that matched the old layout: `test_native_recovery.py` drops its `SkipEndingTextLines` special case (the generic `begin` match now applies); `test_english_endings.py` anchors follow the layout and the earlier `R` to `WindowView` rename (that class is skipped here: it needs a generated `DATAVAL.PAS`). `make status-measure` changed only `source_sha256`. Verified with `make check` (563 passed, 6 skipped) and `make docs-check`.

## 2026-12-09: update rebrew to 6.122.0

- Change: rebrew pin and `[tool.uv.sources]` tag tarball moved from 6.120.0 to 6.122.0; `uv lock` updated only rebrew.
- Evidence: https://github.com/maci0/rebrew/releases/tag/v6.122.0 (condensed docs, `rebrew build residue` raises `ResidueError` when `.text` has no comparable bytes).
- Decided by: user request to update all rebrew users to the latest release.
- Verified: `uv sync --frozen` then `uv run --frozen rebrew --version` printed `rebrew 6.122.0`.

## 2026-12-09: committed Pascal becomes the source; template generator removed

- Asked: the user asked why the Python generators exist, then "the goal was to rebuild the whole things without this being needed.. yes make pas source of truth" and "drop what can be dropped".
- Evidence: a fresh clone with no original executables (`git clone`, then `./build.sh main` and `./build.sh english`) produced `dist/HOLIDAY.EXE` and `dist/HOLIDAYE.EXE` equal to `original/holiday.exe` and `original/holiday_en.exe` under `cmp`. Only `tools/gen_tree.py` read the original.
- Removed: `tools/gen_tree.py` (6,598 lines), `tools/pascal_templates/` (`routines.py` 36,889 lines, `declarations.py` 3,291 lines), `tools/patch_gen_tree.py`, `tools/reformat_templates.py`, `tools/bulk_bodies.py`, `templates/REACH.PAS` (identical to `src/main/REACH.PAS`), and the generator wrappers `tools/run_tests.py`, `tools/regen_build_compare.py`, `tools/converge.py`, `tools/preflight.py`, `tools/gen_tree_doc.py`, with their tests. `expressible.py --unwritten` went with the template body table.
- Bindings: new `tools/pascal_source.py` reads `{ ADDRESS: ... }` comments and routine extents from `src/main`, following `{$IFDEF}` arms for one edition. `tools/gen_rebrew_functions.py` now derives MAIN rows from it; all 1,304 rows equal the metadata the old template path wrote in file, symbol, name, note and kind (library rows untouched as before). `--check` also compares the 157 ENGLISH bindings with their comments; all match.
- Unit table: `SOURCE_UNITS` and `FORM_ORDER` moved to `tools/unit_names.py`; both equal the HEAD generator's `generated_units()` and `FORM_ORDER`.
- `GRAPHICS.PAS`: `src/runtime/GRAPHICS.PAS` is the single owner; `tools/prepare_build_inputs.py` stages it into `src/main` with `SDKPRIM.INC`, and the tracked `src/main` copy was removed.
- Not carried over: the per-routine evidence notes in the templates (third tuple field) never reached the Pascal; they remain in `git show b760933b:tools/pascal_templates/routines.py`. The committed source keeps generator layout, such as 53 column-0 `{$IFDEF ENGLISH}` call-owner guards in MONITOR.PAS and 2 in OPTIONEN.PAS.
- Tests: template lookups in `test_native_recovery`, `test_g10`, `test_recovered_forms` and seven smaller files now read the committed units. Tests of generator functions only (`annotate_addresses`, `fold_nested_edition_guards`, `class_block` on a fake class, `unit_source`) were deleted; one template-versus-file comparison in `test_g10` became a tautology and was removed.
- Verified: after the change both editions rebuild identical to the originals (`cmp`); `make check` 516 passed, 6 skipped; `make docs-check` passes; `make status-measure` changed the source fingerprint and the tracked file count (47 to 46, since `GRAPHICS.PAS` is no longer listed under `src/main`); `make status-graphics` updated the graph labels to rebrew 6.122.0.

## 2026-12-09: one-line edition guards for call owners

- Asked: the active goal "make the code more readable while retaining 1:1 byte match".
- Change: 192 call sites in 23 units that the removed generator had folded into seven lines (blank line, `{$IFDEF ENGLISH}`, English owner, `{$ELSE}`, German owner, `{$ENDIF}`, then the argument list at column 0) now read as one indented statement, for example `{$IFDEF ENGLISH}WAVEFX{$ELSE}SOUND{$ENDIF}.PlaySoundEffect(8);`. Each edition compiles the same tokens as before. The ten edition-specific `uses` lists keep their block form. One `ArmTimedEvent` call in INFOBOXU.PAS wraps at an argument separator to stay within the 126-character line limit.
- Tests: the German-arm helpers in `test_native_recovery.py` and `test_g10.py` and one ordering assertion in `test_recovered_forms.py` read the one-line form.
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`); `make check` 516 passed, 6 skipped; `make status-measure` changed only the source fingerprint.

## 2026-12-09: one statement per line in the main units

- Asked: the active goal "make the code more readable while retaining 1:1 byte match".
- Change: in 25 `src/main` units, lines holding several statements without structural keywords were split at top-level `;`, `begin`/`end` blocks packed on one line were expanded, and `:=` gained surrounding spaces (2,397 insertions, 1,813 deletions). `DemolishTileOrBuilding` in WORLDOBJ.PAS was laid out by hand. Every unit was checked to produce the same token stream as before; a group whose split would exceed 126 characters kept its old lines.
- Docs: `docs/codegen-patterns.md` no longer states a 126-character limit; committed lines of 127 characters compile, so the sentence now names only the error.
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`); `make check` 516 passed, 6 skipped; `make status-measure` changed only the source fingerprint.

## 2026-12-09: p2c transpile experiment

- Asked: "also have an experiment folder where we use pas2c or p2c to transpile to c and then build".
- Added: `experiments/p2c/run.sh` clones p2c 2.02.1 (`https://github.com/FranklinChen/p2c`, revision `e310946`) into `build/experiments/p2c`, translates the 45 tracked `src/main/*.PAS` units plus `src/runtime/GRAPHICS.PAS` in Turbo mode and runs `gcc -std=gnu17 -fsyntax-only` on each output; `experiments/p2c/README.md` records the result. No gate depends on it. No pas2c binary or package was found on this host, so only p2c was tried.
- Result: no unit compiles. p2c crashed on BAUEN, REACH and START, timed out on ANIM and EREIGN, emits no functions after a Delphi `class` declaration, and every output includes headers for Delphi or Windows units (`extctrls.h`, `wintypes.h`, `mplayer.h` and others) that have no C counterpart. Its lexer ignores `{$IFDEF}` (`src/lex.c`, note 218).
- Verified: `experiments/p2c/run.sh` regenerated `build/experiments/p2c/report.txt` with the counts the README quotes.

## 2026-12-09: unit-level absolute views

- Asked: the user's goal text "improve the readability, maintainability, organization, and architectural correctness ... reproduce every original binary exactly".
- Change: 29 `Name: Type absolute UNIT.Global;` views that were re-declared as locals in two or more top-level routines of one unit are now declared once in that unit's implementation section, in 13 units (ANIM, AUKTION, BAUEN, BAUMENU, EREIGN, GELDMENU, LADEN, MONITOR, OPTIONEN, SABOTAGE, SCHLUSS, UEMAP2, WORLDOBJ; 183 insertions, 343 deletions). A view was hoisted only when every use of its name lay in a routine that declared it.
- Names: two names for one view were merged (SABOTAGE `WindowState` into `SabotageWindowState`, since `TForm.WindowState` hides a unit-level `WindowState` in `TSabowin` methods; UEMAP2 `Geometry` into `OutlineGeometry`; WORLDOBJ `Slot` into `GlobalStatisticsSlot`). Generic names took their type or target name: SABOTAGE `Items` to `SabotageActions`, LADEN `Head`/`Store` to `MapFileHead`/`MapFileCache`, BAUEN `Fixed` to `BuildFixedState`, GELDMENU `Names` to `CaptionBanks`, MONITOR `Names` to `MediaNames`. MONITOR's six routine-local `TNewsPlaybackView = TSharedNewsPlayback` aliases were removed; the view uses `TSharedNewsPlayback`.
- Not hoisted: BAUMENU `Frames`, declared in `DrawBuildingPreview` and its nested routine over a routine-local type.
- Tests: probe units in `test_baumenu_choices.py` and `test_overview_geometry.py` now copy the unit-level view; `test_seg15_views.py` and three `test_native_recovery.py` assertions look for the declaration in the unit.
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`); `make check` 516 passed, 6 skipped.

## 2026-12-09: unit-level constants and type aliases

- Asked: the user's goal text, as for the absolute views above.
- Change: 75 one-line routine-local declarations (29 untyped constants, 46 type aliases, pointer types and one-line records) that repeated verbatim in two or more top-level routines of a unit are declared once at implementation level, in 23 units (125 insertions, 292 deletions in `src/main`). Examples: DARSTELL's nine render-table aliases and two bounds (five routines each), DUMMY `MapEdgeIndex` (seven), MONITOR `PShortString` (seven), ABRECHNE `MaximumPercent` (six). The two hoisted one-line records (DARSTELL `TMainModeImageView`, DATEN `TSessionDrawObj`) are laid out one field per line.
- Rules: an entry moved only when every use of its name lay in a routine that declared it and its value named no routine local that stays local; the block sits before the first routine that used it and outside any `{$IFDEF}` arm.
- Tests: `tools/native_test_data.py` gains `with_unit_declarations`, which declares named implementation-level entries of a unit inside a routine's text for a standalone probe. `test_g10.py` applies it for ABRECHNE and DARSTELL probes through `PROBE_UNIT_DECLARATIONS`; two `test_recovered_forms.py` assertions now read the unit text.
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`); `make check` 516 passed, 6 skipped.

## 2026-12-09: two-space indentation for one-space routines

- Asked: the user's goal text, as above.
- Change: 104 top-level routines in 15 units (largest: DATEN 28, WORLDOBJ 16, UIBASE 13, DATMENU 12) that were laid out with a one-space step now use two spaces, by doubling each line's leading spaces. A routine qualified when nothing but `begin`, `end`, section keywords, nested headers, directives and comments sat at column 0 and its smallest indent was one space; routines whose doubled lines would pass 127 characters kept their layout. The change is whitespace only (`git diff -w` is empty).
- Not covered: routines that mix steps or put statements at column 0 (BACKGROU, AUKTION, SABOTAGE and others) need a structural re-indent.
- Tests: one `test_english_setup.py` source anchor follows the new indentation.
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`); `make check` 516 passed, 6 skipped.

## 2026-12-09: structural re-indent and the last folded guards

- Asked: the user's goal text, as above.
- Guards: 29 call-owner guards still folded over five lines without a leading blank line (ABRECHNE 3, ANIM 9, AUKTION 4, EREIGN 2, GELDMENU 2, SABOTAGE 7, SCHIRM 1, UBERMENU 1) now read as one statement, as in the earlier one-line guard change; no folded call-owner guard remains.
- Re-indent: statement parts of routines with a statement at column 0 or at an odd column were re-indented from their block structure, two spaces per level, with `begin` at its owner's level (one level past a case label) and case `else` at the `case` level; continuation lines keep their offset from their statement. 15 units changed, mostly AUKTION, SABOTAGE, SESSION, DATEN, GFX and MAPTOOLS. Routines with a multi-line `{$IFDEF}` arm in their statements, routines the parser could not read to the final `end`, and routines whose re-indented lines would pass 127 characters kept their layout. Apart from the guards, the change is whitespace only.
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`); `make check` 516 passed, 6 skipped.

## 2026-12-09: two-hour unattended run under Wine 8.0

- Asked: the earlier request to check an unpatched scenario end; the run was started in the previous session and finished at 13:12.
- Result: added to the [runtime validation](findings.md#wine-runtime-validation-2026-12-09): Money-Maker reached 5 Mai 1997 within 25 minutes, then held on an Island News broadcast until the 2-hour cap; no scenario end. The cause of the hold was not traced.
- Evidence: `.scratch/run/longrun.log` ("playing 11:12:36", "no ending after 2 h 13:12:45"), 24 screenshots in `.scratch/run` (not committed); samples 6 to 24 cycle through four presenter frames. Afterwards the padded-name links were removed (55), no `MAPS/Last.map` existed, `output/holiday/setup.dat` equals its backup and `SOUND/HIGHSCOR.WAV` hashes `cfee9cf5…`.
- Correction to the re-indent entry above: the commit changed 17 units, not 15.
- Verified with `make docs-check`.

## 2026-12-09: one variable declaration per line

- Asked: the user's goal text, as above.
- Change: `var` section lines in 29 units that packed several declarations, put a declaration on the `var` line, sat at column 0 or lacked spacing now hold one declaration each, indented under `var`, written `Names: Type;` (557 insertions, 316 deletions). Declaration order is unchanged, so frame and data layouts are unchanged. Lines with comments, strings, initializers, records or procedural types, and lines that would pass 127 characters, kept their form.
- Tests: one `test_recovered_forms.py` anchor follows the new layout.
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`); `make check` 516 passed, 6 skipped.

## 2026-12-09: one type or constant per line

- Asked: the user's goal text, as above.
- Change: `type` and `const` section lines in 23 units that packed several entries, put an entry on the section keyword line or lacked spacing now hold one entry each, written `Name = Value;`, with `] of` spaced; field lines of multi-line records read `Names: Type;` (417 insertions, 313 deletions). One-line records stay on one line with normalized spacing, so probe tests that copy them by line still find them. Typed constants and lines with comments, strings, variant parts or procedural types kept their form.
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`); `make check` 516 passed, 6 skipped.

## 2026-12-09: spaced commas and comparisons

- Asked: the user's goal text, as above.
- Change: in 23 units, 2,082 lines gained a space after commas and around `=`, `<>`, `<`, `>`, `<=` and `>=` where none was present, outside strings and comments. Existing spacing, including column alignment, is kept; lines that would pass 127 characters kept their form. Whitespace only (`git diff -w` is empty).
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`); `make check` 516 passed, 6 skipped.

## 2026-12-09: tourist tile kind

- Asked: the user's goal text, as above.
- Change: structure tile kind 36 is named. `DATEN.TouristTileKind = 36` replaces the literal in `PlaceTouristTile` (was `SetTileKind36`); the ABRECHNE, DATEN and SCHIRM helpers and the storage view lose their `Kind36` placeholder for `TouristTile` (`UpdateClassZeroNodeTouristTiles`, `AddTouristTileNearNode`, `RemoveLastStoredTouristTile`, `RandomizeStoredTouristTileVariant`, `AdjustStoredTouristTileCount`, `TTouristTileStorageView`). `rebrew-functions.toml` regenerated with `make metadata`.
- Evidence: `LoadBuildingAttributes` reads `DATA/HAUSDATA.DAT` rows 0 to 126, indexed by structure tile kind; row 36 (line 37) is `Strandleben`. Line 37 of `HAUSNAME.TXT` reads `Urlauber` in the German edition and `Tourists` in the English rip.
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`); `make check` 516 passed, 6 skipped.

## 2026-12-09: palm tree and other fixed-frame tile kinds

- Asked: the user's goal text, as above.
- Change: `MAP` declares `CampingSiteTileKind = 0`, `PalmTreeTileKind = 12`, `KioskTileKind = 21`, `ConstructionSiteTileKind = 31` and `TouristTileKind = 36` (moved from DATEN) in its interface; they replace the literals in `DARSTELL.RotateTileKindAndFrame` and the kind-12 literals in DATEN, MAP and SCHLUSS. `Kind12` placeholders become palm names: `PlacePalmTree`, `PalmRemovalCost`, `PalmAndFootprintCount`, `CountRegionLandAndPalmTiles`, `PopulateTerrainVariantsAndPalmTrees`, `InitialPalmTreeChance`(`Bytes`). `rebrew-functions.toml` regenerated with `make metadata`.
- Evidence: lines 1, 13, 22 and 32 of `TEXTE/HAUSNAME.TXT` (rows 0, 12, 21, 31 of `DATA/HAUSDATA.DAT`) read Zeltplatz, Palme, Kiosk, Baustelle (German) and Camping Site, Palm Tree, Newspapers, Construction site (English). `DATEN.LoadEconomyModelData` reads `PalmRemovalCost` from the `MoDatyp.dat` value labelled `Palmenabrisskosten`.
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`); `make check` 516 passed, 6 skipped.

## 2026-12-09: structure-kind literals at comparison sites

- Asked: the user's goal text, as above.
- Change: 16 comparisons and assignments of `StructureTileKindMap` or `ReadBoundedStructureTileKind` against 12 or 31 in ANIM, EREIGN, GFX, SOUND, UBERMENU, UEMAP2 and WORLDOBJ now read `PalmTreeTileKind` or `ConstructionSiteTileKind` (declared in MAP). `UBERMENU`'s `14: TileKind := 12` stays numeric: it is a construction-bank offset, not a structure kind. The g10 probe for `CanExtendConstructionDragLine` declares `PalmTreeTileKind` so it still compiles standalone.
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`); `make check` 516 passed, 6 skipped.

## 2026-12-09: correction to the structure-kind literal entry

- The preceding entry's count is wrong: 14 comparison and assignment sites changed, not 16 (`.scratch/kind_literals.py` lists 3 in WORLDOBJ, 1 in UEMAP2, 2 each in GFX, UBERMENU and EREIGN, 1 in ANIM, 3 in SOUND).

## 2026-12-09: status message indices

- Asked: the user's goal text, as above.
- Change: `MAP` declares 29 `Status*` constants, one per `TEXTE/FEHLER.TXT` line the code uses (1 to 8, 10 to 27, 29 to 31), named from the line text, for example `StatusRoadInWay = 2` ("Straße im Weg!", "Demolish street first!") and `StatusPalmAlreadyHere = 27`. They replace 97 literals: the result codes of `GFX.ValidateTilePlacement`, the `EditResult` codes of MAP's terrain raise, lower and level functions, the `GFX.ShowStatusMessage` arguments in AUKTION, DATEN, GFX, SOUND and WORLDOBJ, and the `[30]` suffix index in `GFX.ShowTileStatusMessage`. Eight more kind-12 tests in GFX and MAP (the palm checks before `PalmRemovalCost` charges, the uneven-ground exemption and the tile status skip) read `PalmTreeTileKind`. MAP's river-generation `EditResult := 1` stays numeric: it never reaches a status message.
- Evidence: `MONITOR.LoadErrorMessages` stores line N of `Fehler.txt`, minus its three-character number prefix, at `StatusMessagesPtr^[N]` for N = 1 to 31, and `GFX.ShowStatusMessage` draws entry `MessageIndex`. The returned codes agree with their conditions: 27 is returned where the structure kind is 12 (palm), 2 for terrain base kinds 10 to 54 and 16 for kinds above 58.
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`); `make check` 516 passed, 6 skipped.

## 2026-12-09: terrain base kinds

- Asked: the user's goal text, as above.
- Change: `MAP` declares 12 terrain base kinds in its interface (`SandTerrainKind = 0`, `GrassTerrainKind = 1`, `WaterTerrainKind = 2`, `GrassSandTerrainKind = 4`, `FirstRoadTerrainKind = 10`, `FirstGrassRoadTerrainKind = 25`, `LastGrassRoadTerrainKind = 39`, `FirstRiverBridgeTerrainKind = 55`, `LastRiverBridgeTerrainKind = 58`, `LastRiverTerrainKind = 94`, `FirstBridgeSpanTerrainKind = 95`, `LastBridgeSpanTerrainKind = 100`). `.scratch/terrain_kinds.py` replaced 233 comparisons of `TerrainBaseKindMap` or `ReadBoundedTerrainBaseKind` in 12 units: equality with 0, 1, 2, 4 and the range bounds `< 10`, `>= 10`, `>= 25`, `<= 39`, `< 55`, `>= 55`, `<= 58`, `> 58`, `<= 94`, `>= 95`, `<= 100`. MAP's implementation constant `FirstRiverTileKind = 55` is dropped for `FirstRiverBridgeTerrainKind`, since its `>=` tests take bridges and river together. Kind 3, which has no description, the thresholds `> 0` to `> 4`, the one `>= 58`, case labels and assignments stay numeric. Lines the names pushed past 127 characters are wrapped after `and`/`or`. `tools/native_test_data.flat_data_references` now writes MAP's interface integer constants as their values, so standalone probes compile without MAP; the g10 pair-chain helpers pass through it, and the manual `PalmTreeTileKind` probe declaration is gone.
- Evidence: `INFOBOXU` picks the terrain description `Info.Labels^[n]` (lines 37 to 46 of `TEXTE/INFOBOX.TXT`) by base kind: 2 Ozean or Ufer, 1 Grasland, 0 Sand, 4 Übergang Gras-Sand, 10..24 Straße auf Sand, 25..39 Straße auf Gras, 40..54 Straße auf Gras-Sand, 55..58 and 95..100 Brücke, 59..94 Fluß. `WORLDOBJ` demolition turns kinds 55..58 back into river kinds 59..62 and clears 95..100 tiles along a line, hence river bridge and bridge span. `GFX.ValidateTilePlacement` agrees: `StatusSandOnly` when the kind is not 0, `StatusGrassOnly` when not 1, `StatusWaterNotBuildable` on 2.
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`); `make check` 516 passed, 6 skipped.

## 2026-12-09: road traffic sprite offsets

- Asked: the user's goal text, as above.
- Change: `ANIM.UpdateKind17To22SpriteOffsets` is now `UpdateRoadTrafficSpriteOffsets` (18 references in ANIM and EREIGN); `rebrew-functions.toml` regenerated with `make metadata`.
- Evidence: `ANIM.SpawnActorAtPosition` places actor kinds 17 to 22 only by road terrain kinds (10..39 and 51..54, see the terrain base kind entry). `ANIM.PlayActorSoundWithRemovalChance` plays effect 4 for kind 17, 43 (mapped to 3) for 18 and 3 for 19 and 20; for 21 and 22 it plays 2, 15 or 44 (mapped to 2). `SOUND.InitializeWaveMixer` loads effect N from `GetSoundEffectFilePath(N)`: 2 `chikli8b.wav`, 3 `hupe.wav` (horn), 4 `hupe3.wav`, 15 `bike38b.wav`.
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`); `make check` 516 passed, 6 skipped.

## 2026-12-09: oil spill, earthquake and storm surge events

- Asked: the user's goal text, as above.
- Change: the three timed terrain events are named. Oil spill: `OilSpillActive`, `BeginOilSpill`, `FinishOilSpill`, `OilSpillCenterX`/`Y` (were `Kind43To45AreaEffect*`, `AreaEffectCenter*`). Earthquake: `EarthquakeActive`, `BeginEarthquake`, `ApplyEarthquakeDamageBatch`, `CreditEarthquakeCompensation` (were `RandomTileDamage*`). Storm surge: `StormSurgeActive`, `ApplyStormSurge`, `CreditStormSurgeCompensation` (were `LowTerrainDamage*`). `rebrew-functions.toml` regenerated; `docs/data-ownership.md` follows.
- Evidence: `DATEN` and `TIMEEVNT` start the events by news message kind 5, 6 and 43 and pass that kind to `MONITOR.QueueNewsMessage`, which stores it as the entry `Kind` and picks text template `Kind * 3 + Random(3)`. `NACHRICH.TXT` lines 17 to 19 report an oil slick ("Ölteppich", "Ölpest"), 20 to 22 an earthquake ("Erdbeben"), 131 to 133 a storm surge ("Springflut", "Sturm"); `MediaNames^[Kind].Sound` from `DATA/SOUNNAME.DAT` is `oelpest.wav`, `erdbeben.wav` and `Sturm.wav`. The oil spill spawns actor kinds 43 to 45 on shallow water beside sand with sprites 399, 402 and 405, whose `DATA/ANIMDAT1.DAT` rows are commented `{oel1}`, `{oel2}`, `{oel3}`; while the earthquake flag is 1, `SCHIRM` jitters the main window position.
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`); `make check` 516 passed, 6 skipped.

## 2026-12-09: news message kinds

- Asked: the user's goal text, as above.
- Change: `MAP` declares 39 `News*` constants for the news message kinds the code passes as literals, named from their German template text (for example `NewsKillerSharksSighted = 4`, `NewsEarthquakeOver = 39`, `NewsPlaneCrash = 66`). They replace the first argument of 37 `MONITOR.QueueNewsMessage` calls in AUKTION and SOUND, and the 12 start and end `case` labels 5, 6 and 43 of the terrain events in DATEN and TIMEEVNT (`NewsOilSpill`, `NewsEarthquake`, `NewsStormSurge`).
- Evidence: `MONITOR.QueueNewsMessage` stores `MessageKind` as the entry kind and picks template `MessageKind * 3 + Random(3)` from `TEXTE/NACHRICH.TXT`, whose line 1 is a header, so kind K owns lines 3K + 2 to 3K + 4. Each name was taken from those lines (German and English rip compared), and each call site agrees: `AUKTION.SettleWinningAuctionBid` posts the sale headlines (Stonehenge, Eiffel Tower, Statue of Liberty, Big Ben, Sphinx and so on), `SOUND.ApplyDetectedSabotagePenalty` the thwarted-sabotage ones.
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`); `make check` 516 passed, 6 skipped.

## 2026-12-09: whale, shark and sabotage kinds

- Asked: the user's goal text, as above.
- Change: `MAP.SpawnedKind2Count` and `SpawnedKind3Count` are now `SpawnedWhaleCount` and `SpawnedSharkCount`; `SOUND.ShortenKind5SabotageCountdown` is now `ShortenRunwaySoapCountdown`. `MAP` declares nine `Sabotage*` kinds (`SabotagePiranhas = 0` to `SabotageRoad = 8`), which replace the case labels of `SOUND.ApplySuccessfulSabotageEffects` and `ApplyDetectedSabotagePenalty` and the `Kind = 5` test in `ShortenRunwaySoapCountdown` (19 sites). `rebrew-functions.toml` regenerated.
- Evidence: `SpawnActorAtPosition` gives actor kinds 4, 3 and 2 sprites `SpriteOffsets[...] + 24` from `UBERMENU.Data3A00` (bytes 434 on, running into `Data3C00_L0000`); decoded by `.scratch/sprite_offsets.py`, they land on `DATA/ANIMDAT1.DAT` rows commented `{tennis}` (24 to 33), `{hai}` (35 to 46) and `{wal}` (47 to 59). Kind 2 also plays effect 1, `waal.wav`, on spawn. `TEXTE/SABOTAGE.TXT` lists nine 6-line blocks: Piranhas, Sprengladung, Stinkbombe, Haitaucher, Ratten, Schmierseife ("Lassen Sie die Flugzeuge des Gegners rutschen"), Bauzeit, Rufmord, Strassen; both dispatch tables agree with that order from 0 (0 queues the piranha headlines, 3 spawns actor kind 3, 5 the runway soap headline, 8 the road headline).
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`); `make check` 516 passed, 6 skipped.

## 2026-12-09: evidenced actor kinds

- Asked: the user's goal text, as above.
- Change: `MAP` declares `WhaleActorKind = 2`, `SharkActorKind = 3`, `TennisActorKind = 4`, `ExplosionActorKind = 25`, `DemolitionActorKind = 37` and `ConstructionSiteActorKind = 38`, used at 19 `SpawnActorAtPosition`, `HasActorSpawnConflict` and kind-test sites. `ANIM.ClearTileActorsAndSpawnKind37` is now `ClearTileActorsAndSpawnDemolition` and `RemoveKind38ActorsInFootprint` is `RemoveConstructionSiteActorsInFootprint`; `rebrew-functions.toml` regenerated.
- Evidence: whale, shark and tennis sprites decode to the `{wal}`, `{hai}` and `{tennis}` rows of `DATA/ANIMDAT1.DAT` (whale, shark entry above); kind 4 spawns on structure kind 7, `Tennisplatz` in `HAUSNAME.TXT`. On spawn kind 25 plays effect 22 or 23 (`exploku1.wav`, `exploku2.wav`) and kind 37 effect 21 or 5 (`crashku1.wav`, `abris18b.wav`); kind 37 is spawned on every footprint cell of a cleared building. Kind 38 spawns only on structure kind 31 (`ConstructionSiteTileKind`) and plays effects 19, 33, 38, 39 and 32 (`hammer.wav`, `kreisse.wav`, `pressl.wav`, `saege.wav`, `kranku.wav`).
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`); `make check` 516 passed, 6 skipped.

## 2026-12-09: plane and helicopter actors

- Asked: the user's goal text, as above.
- Change: `ANIM.UpdateKind7To9PairedSprites` is now `UpdatePlaneAndShadowSprites` and `UpdateKind46PairedSpritesAndOffsets` is `UpdateHelicopterSpritesAndOffsets`. `MAP.HelicopterActorKind = 46` replaces the literal at the EREIGN spawn call, three kind tests in ANIM and the `AdvanceActorSlotState` case label in OBJEKT (5 sites). `rebrew-functions.toml` regenerated.
- Evidence: EREIGN spawns actor kinds 7 to 9 only on structure kinds 40 to 51, the airports of `HAUSNAME.TXT` (Palm-Airport to Aerodrom). `SpawnActorAtPosition` gives them sprite `(Kind - 7) * 8 + 107 + direction` and their paired kind `Kind + 3` sprite `(Kind - 7) * 8 + 131 + direction`: the `{flugzeug1}`, `{flugzeug2}`, `{flugzeug3}` rows (107, 115, 123) and the `{Schatten1}` rows from 131 of `DATA/ANIMDAT1.DAT`. Kind 46 gets sprite 408, `{Hubschrauber1}`, with a paired kind 47, and `OBJEKT.AdvanceActorSlotState` plays effect 29, `hublop8b.wav`, for it.
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`); `make check` 516 passed, 6 skipped.

## 2026-12-09: harbour tile kinds

- Asked: the user's goal text, as above.
- Change: `MAP` declares `FirstHarborTileKind = 88` and `LastHarborTileKind = 107`; they replace the range in `OBJEKT.ResolveAdjacentHarborHeading` (was `ResolveAdjacentKind88To107Heading`, its four tests now wrapped after `and`), the two `88..107` case labels in EREIGN and the `BuildingKind` range test in BAUEN. `rebrew-functions.toml` regenerated.
- Evidence: rows 88 to 107 of `DATA/HAUSDATA.DAT` are commented `Hafen 1` to `Hafen 5` (four rows each), and `HAUSNAME.TXT` names them Poorport, LSP, Aquator, Shipperman's and Bigport in both editions.
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`); `make check` 516 passed, 6 skipped.

## 2026-12-09: surf rental and camping site scenario sums

- Asked: the user's goal text, as above.
- Change: `ABRECHNE.SumActorKind109Value` is now `SumActorSurfRentalQuantity` and the English-only `SumActorKind0Value` is `SumActorCampingSiteClassZeroCount`; their kind tests read `SurfRentalTileKind` (new in `MAP`, 109) and `CampingSiteTileKind`. `tools/gen_rebrew_functions.py` now also records `file`, `symbol` and `name` for an already bound ENGLISH row whose `ADDRESS: ENGLISH` comment names a different routine, so `make metadata` follows English renames; it changed only `ENGLISH.0x00010134` here and kept its verdict fields. The g10 completion-predicate probe passes its helpers through `flat_data_references`. `docs/source-layout.md` follows.
- Evidence: row 109 of `DATA/HAUSDATA.DAT` is commented `Surf-Verleih`, row 0 `kleiner Zeltplatz`. Both routines walk accounting nodes that carry a tile position and a structure `Kind`. `HasPlayerWonScenario` case 5 tests `SumActorSurfRentalQuantity(1) >= 4000`; scenario 5 in `TEXTE/SZENARIO.TXT` is Surfers Paradise, "Bringen Sie 4000 Surfer auf Ihre Insel". What `ClassZeroCount` counts is not established, so the camping-site name keeps it.
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`); `make check` 516 passed, 6 skipped, including `gen_rebrew_functions.py --check`.

## 2026-12-09: surf championship, harbour and Miss Holiday actors

- Asked: the user's goal text, as above.
- Change: `SOUND.SpawnOriginLinkedKind32To33Actors` is now `SpawnSurfChampionshipActors`, `ANIM.UpdateKind32To33SpriteOffsets` is `UpdateSurfChampionshipSpriteOffsets`, `UpdateKind34To36SpriteOffsets` is `UpdateHarborActorSpriteOffsets`, and the `Kind65Offsets` view and its `TKind65OffsetSpan` type are `MissHolidayActorOffsets` and `TMissHolidayActorOffsetSpan`. No kind-numbered placeholder identifier remains in `src/main`. `rebrew-functions.toml` regenerated.
- Evidence: `SpawnSurfChampionshipActors` spawns actor kinds 32 and 33 and is called only while a structure of kinds 113 to 120 counts down, the branch that also posts `NewsSurfChampionshipRunning`; `DATA/HAUSDATA.DAT` comments those rows `SurfWM leer` and `SurfWM voll`. EREIGN spawns kinds 34 to 36 only on `FirstHarborTileKind..LastHarborTileKind` tiles, and kind 65 only on structure kinds 123 and 124, commented `MissHI voll SW` and `MissHI voll SO`.
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`); `make check` 516 passed, 6 skipped.

## 2026-12-09: palm growth routine indentation and coarse-map kinds

- Asked: the user's goal text, as above.
- Change: the palm growth loop in `DATEN.PAS` (lines 647 to 678), written with one-space steps, is re-indented to two-space steps by `.scratch/reindent.py`; no other routine in `src/main` still has a statement at column 0 or an odd column. The structure-kind argument of four `ApplyTileCoarseMapEffect`/`ApplyTileCoarseMapEffectAndRedraw` calls in DATEN and WORLDOBJ reads `PalmTreeTileKind` or `ConstructionSiteTileKind` instead of 12 or 31.
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`); `make check` 516 passed, 6 skipped.

## 2026-12-09: correction to the palm growth indentation entry

- The re-indented lines are 647 to 676 of `DATEN.PAS`, not 647 to 678 (`git show e7ca1e8d -U0 -- src/main/DATEN.PAS`).

## 2026-12-09: review findings, names and remaining kind literals

- Asked: the user's goal text, which ends with a full review; this applies findings 1 to 14 of an independent read-only review of `src/main` (a separate agent given the sources and rules, not the earlier conclusions). Each finding was re-checked against the code before it was applied.
- Change: renames `GFX.ShowTileStatusMessage(Column, Row)` parameters to `(TileY, TileX)` (callers pass `BlockedTileY, BlockedTileX`, the body reads `StructureTileKindMap^[X, Y]`), its local `TileStatusMessageCount` to `BuildingKindCount` (it bounds the structure kind before `BuildingShortNamesPtr^[Kind]`), `DATEN.IsClearType2Tile`, `FindClearType2TileDistance` and `ABRECHNE.AdjustOriginActorsNearClearType2Tile` to `IsClearFlatWaterTile`, `FindClearFlatWaterTileDistance` and `AdjustOriginActorsNearClearFlatWaterTile` (water base kind and slope 16, the slope MAP gives height-0 tiles and the one `ValidateTilePlacement` requires for `StatusLevelGroundRequired`), and `ANIM.ClearInitialObjectKinds`/`ClearInitialActorSlotKinds` to `ClearToolPreviewActorSlots`/`ClearToolPreviewActors` (both clear slots 0 to 35 and reset `ToolPreviewState.ActorCount`; EREIGN builds the map-tool preview in slot 0). 38 more terrain, palm, construction-site and surf-rental literals in ABRECHNE, DARSTELL, DUMMY, EREIGN, INFOBOXU, MAP, UBERMENU and WORLDOBJ read their MAP constants. The g10 copy-handler probe writes its search stub on two lines so the longer name stays under DCC's line limit. `rebrew-functions.toml` regenerated.
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`); `make check` 516 passed, 6 skipped.

## 2026-12-09: review findings, comments and layout

- Asked: the user's goal text; this applies findings 15 to 17 of the independent review recorded in the previous entry, each re-checked first.
- Change: deletes four orphan comments in `src/runtime/GRAPHICS.PAS` that described a resource manager, a handle cache, a typed record and an owner list no longer declared anywhere (`rg ResList|FindHandle|AddHandle|NameSystem` finds none), plus the blank lines around them; fixes "an timing counter" in EREIGN. Layout only: re-indents `AUKTION.SettleWinningAuctionBid` (body was at columns 0 and 1) and the road, river and roof blitting blocks of `DARSTELL` (`if R.BaseMask` at column 0), wrapping lines the deeper indent pushed past 127 characters; indents the nested `ApplyWeightedScoreFactor` chains in ABRECHNE as continuations; joins 35 `PlaySoundEffect` / `(N);` split calls in DATEN, DATMENU and SABOTAGE and moves 16 column-0 calls in BACKGROU and a German-only block in AUKTION to their statement's indent; gives `MAP.UpdateTerrainSlopesInRect` two-space steps; fixes one over-indented sound call in GFX.
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`); `make check` 516 passed, 6 skipped.

## 2026-12-09: second review round

- Asked: the user's goal text and "continue until no more nitpicks"; the same independent reviewer re-checked its first 17 findings (16 resolved, the BACKGROU folded calls left) and read 21 more units. Each finding below was re-checked before it was applied.
- Change: `MAP.ShutdownObjects` and `BACKGROU.ShutdownObjectCount` are now `SharedButtonBitmaps` and `SharedButtonBitmapCount` (BACKGROU loads `close.bmp`, `closepre.bmp` and the `dat*.bmp` list buttons into them and a dozen windows draw their buttons from them; `FormClose` only frees them); `RemoveScenario11BuildingChoices` is `RemoveEventVenueBuildingChoices` (it removes structure kinds 111, 113 and 121, `TennisWM leer`, `SurfWM leer SO` and `MissHI leer SW` in `DATA/HAUSDATA.DAT`). SCHIRM loses the unreferenced `TKeyWordView`/`PKeyWordView`; its comments name `FormKeyDown`, `WriteMainWindowState` and `ReadMainWindowState` instead of segment:offset addresses, and the overview comment sits above the record it describes. START and BACKGROU comments drop review history. Layout and spacing only: `BACKGROU.Timer1Timer` (both `{$IFDEF}` arms and its local types), AUKTION `FormKeyDown`, HIGHSCOR `RedrawHighScoreRows`, STATEIO and TIMEEVNT get two-space steps; 18 folded `LoadTimedEventsFromFile` calls are joined; `QueueNewsMessage` continuations in DATEN and TIMEEVNT sit under their call; 262 lines in all units gain spaced `:=`, lose spaces before commas or separate keywords glued to parentheses; OPTIONEN and START write `@MAP.SharedButtonBitmaps[0]` like the other windows; trailing offset comments of record fields are aligned (24 lines). `docs/data-ownership.md` follows the rename; dated findings keep the old name.
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`); `make check` 516 passed, 6 skipped.

## 2026-12-09: correction to the second review round entry

- AUKTION `FormKeyDown` was not re-indented by 8437f7f4 (`git show 8437f7f4 -- src/main/AUKTION.PAS` re-indents only four continuation lines near line 142 and renames `ShutdownObjects` on line 632); the third round below re-indents it.

## 2026-12-09: third review round

- Asked: "continue until no more nitpicks"; the same independent reviewer re-checked the second round and swept all units. Each finding was re-checked before it was applied.
- Change: `DATEN.UpdateRandomType12Tiles` is `UpdatePalmTreeGrowth` (it samples 30 random tiles, advances or removes `PalmTreeTileKind` tiles and plants palms on empty coarse-effect terrain), `BAUEN.HasNearbyActorTag01Tile` is `HasNearbyOwnedClass01Tile` (it scans the ring around the build site for a tile the actor owns whose structure class is 0 or 1); the local `Kind` of `EREIGN.AdvanceEventActors` is `RoadPieceIndex` (it holds `TileY - FirstRoadTerrainKind`). Three road and river-bridge offsets in EREIGN, DARSTELL and WORLDOBJ read `FirstRoadTerrainKind` or `FirstRiverBridgeTerrainKind` instead of literals. Layout and spacing only: AUKTION `FormKeyDown`, DATEN `TScenarioToggleCallbacks.Draw` and `ReturnToStartMenu` get two-space steps; UIBASE object fields sit at four spaces and its declarations read `Name: Type`; `:=` before a string literal is spaced in STATEIO, DATEN, GFX and WASNUN; DATMENU and ABRECHNE assignments are spaced and wrapped; the palm growth case labels are spaced; the HIGHSCOR category toggle calls put the caption and font arguments on one line and the geometry on the next. `tools/test_native_recovery.py` and `rebrew-functions.toml` follow the rename.
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`); `make check` 516 passed, 6 skipped.

## 2026-12-09: fourth review round

- Asked: "continue until no more nitpicks"; the independent reviewer confirmed the third round resolved and found the remaining road-offset literals.
- Change: 20 terrain literals in `ANIM` (`MatchesActorStepTerrain` and the path-transition block, lines 2380 to 2670) and `EREIGN.AdvanceEventActors` (lines 2194 to 2245) read `MAP.FirstRoadTerrainKind` (10, the base of the `TerrainTransitionsPtr` index) or `MAP.LastRiverBridgeTerrainKind` (58); the eight longer ANIM index lines break before the offset. Layout only: the `TSignedMapPoint` type in `UpdatePalmTreeGrowth` and a DATMENU `BitBlt` continuation get even indents.
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`); `make check` 516 passed, 6 skipped.

## 2026-12-09: correction to the fourth review round entry

- The round replaced 22 literals (18 in ANIM, 4 in EREIGN), not 20 (`git show ca03528e -- src/main/ANIM.PAS src/main/EREIGN.PAS`).

## 2026-12-09: fifth review round

- Asked: "continue until no more nitpicks"; the independent reviewer confirmed the fourth round and found three more items, each re-checked before it was applied.
- Change: the local `TileKind` of `UBERMENU.SelectConnectedConstructionTile` and `SelectConstructionCrossingTile` is `TerrainKind` (it starts from `ReadBoundedTerrainBaseKind` and becomes a river-bridge, road or bridge-span terrain kind); two WORLDOBJ case labels on structure kinds read `PalmTreeTileKind`, `CampingSiteTileKind`, `KioskTileKind` and `SurfRentalTileKind` instead of 12, 0, 21 and 109 (kinds 26, 10 and 27 have no constant and stay numeric); one UBERMENU parameter list gains a space after the colon.
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`); `make check` 516 passed, 6 skipped.

## 2026-12-09: sixth review round

- Asked: "continue until no more nitpicks"; the independent reviewer confirmed the fifth round and reported the remaining tight declaration spacing.
- Change: layout only. Routine headers and their continuation lines in 24 units, object and record field lines, and variant-record parts write `Name: Type`, `): Type` and `; Next` (`.scratch/space_decl.py`, `space_fields.py` and `space_variants.py`, which skip strings and comments); `]of` reads `] of`; one UBERMENU header is wrapped to stay under 127 characters and two WORLDOBJ variant continuations sit one step deeper than their part. 371 source lines change. Two literal header strings in `tools/test_schluss_resets.py` follow.
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`); `make check` 516 passed, 6 skipped.

## 2026-12-09: seventh review round

- Asked: "continue until no more nitpicks"; the independent reviewer confirmed the sixth round and reported four layout items.
- Change: layout only. `UIBASE.TBitmapControl.Enable` and `Disable` put the guarded call and the unconditional `MarkControlEnabled`/`MarkControlDisabled` on separate lines (the one-line form read as if both were guarded); three ABRECHNE `case Random(2)` arms are laid out like the `SurfRentalTileKind` arm below them; the `TWindowStateView` record of `WriteWindowStates` in DATEN and SESSION gets its own `type` line, indented fields and a separate `end;`.
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`); `make check` 516 passed, 6 skipped.

## 2026-12-09: full-read review, status, terrain, actor and sabotage constants

- Asked: "continue until no more nitpicks"; a second independent reviewer, not given earlier rounds, read every unit except GRAPHICS in full. This entry applies its named-constant findings for status, terrain, actor and sabotage values; each was re-checked against the code.
- Change: `BAUEN.TryActorConstruction` and its caller compare `GFX.ValidateTilePlacement` results with `StatusPlayerCannotAfford`, `StatusLevelGroundRequired` and `StatusTerrainTooUneven` (the values GFX assigns by those names); six MAPTOOLS and SABOTAGE results that select `ShowTileStatusMessage(BlockedTileY, BlockedTileX)` read `StatusBuildingInWay`. In MAP the raise-terrain cell validators name their local `CellStatus` (was `Flag2`) and assign `StatusBuildingInWay`, `StatusRoadInWay` and `StatusRiverInWay` like the lowering twins; five palm checks read `PalmTreeTileKind`; the 40 `case BaseKind of` labels of `AssignRiverTileGraphic` and the bank-offset labels of `UBERMENU.GetConstructionBankOffset` read the sand, grass, water and grass-sand terrain constants (3 and 5 have none); `HasAdjacentRiverTile` drops its local `AdjacentThreshold = 55` for `FirstRiverBridgeTerrainKind`, as does the `+ 55` in `AssignRiverTileGraphic`; `PopulateTerrainVariantsAndPalmTrees` loops to `LastInteriorTileIndex`. ANIM `SpawnActorAtPosition`, the ANIM per-kind dispatches and two OBJEKT `Kind` cases name whale, shark, tennis, explosion, demolition, construction-site and helicopter actor kinds; three ANIM slot loops end at `LastActorSlotIndex`. `EREIGN`'s `SelectedSabotageItem` case labels read the `Sabotage*` constants (arm 3 needs water, 6 a construction site, 8 road terrain), two runway checks pass `SabotageRunwaySoap`, and four split `= 12) then` palm comparisons are joined and named.
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`); `make check` 516 passed, 6 skipped.

## 2026-12-09: full-read review, remaining named constants

- Asked: "continue until no more nitpicks"; applies the rest of the full-read reviewer's named-constant findings, each re-checked.
- Change: SOUND's two sabotage-event `case Kind of` blocks read the `Sabotage*` labels (arm `SabotageSharkDiver` queues `NewsKillerSharksSighted`, `SabotageBomb` `NewsGasExplosion`), and its dispatch tables and loops use `SabotageEventSlotCount`/`BuildingEventSlotCount`. SABOTAGE uses its `Sabotage*Region` constants for control indices 1, 2, 4, 6 and 12 and `SabotageActionCount - 1` for the last list row; three of its calls are rewrapped. WORLDOBJ and ABRECHNE index tile render definitions by `ConstructionSiteTileKind` and `TouristTileKind`; ABRECHNE clamps with `MaximumPercent` and rounds with `PercentDivisor` where it already declares them (the `ValueRatioScore < 100` tests are left, as nothing shows that score is a percentage); DARSTELL mirrors columns with `LastViewportColumn`; GFX uses `PercentIdentity`; GELDMENU loops to `HistorySampleCapacity - 1` and over `FinanceTakeLoanLabelIndex..FinanceRepayLoanLabelIndex`; `Screen.Cursor` values -11, 0 and -13 read `crHourGlass`, `crDefault` and `crNoDrop`; `FindFirst` attribute 63 reads `faAnyFile`; INFOBOXU's terrain-group labels read the terrain constants, with `+ 1`/`- 1` where a range has no named end. `tools/test_g10.py` compares the committed `RunAccountingPhase` text, not the probe text that now carries injected unit constants.
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`); `make check` 516 passed, 6 skipped.

## 2026-12-09: full-read review, names and comments

- Asked: "continue until no more nitpicks"; applies the full-read reviewer's naming and comment findings, each re-checked against the code.
- Change: `TEndingReplayButton` is `TEndingQuitButton` (button 3 reads `Beenden` in `TEXTE/SCHLUSS.TXT` and its `Activate` plays the quit movie); `TStartTerrainIterationsSlider` and its START/VMT names are `TStartRiverCountSlider` (`Activate` writes `DATEN.GeneratedRiverCount`, which MAP passes to `GenerateRivers`); `SetMappedModeFlag` in DATEN and SESSION is `ActivateMappedModeButton` (it only calls `ActivateModeButton`; the pair of `DeactivateMappedModeButton`); `TBuildMenuHit`/`PBuildMenuHit` are `TBuildMenuState`/`PBuildMenuState` (the whole build-menu window state), `ResetBuildMode14Value` is `ResetBuildMode14Scroll` (it zeroes `FirstVisibleChoice^[14]`), and `DrawBuildMenuControlText`'s first parameter is `ControlIndex`; `UBERMENU.RefreshConstructionTileAndNeighbors` is `PlaceConstructionCrossingTile` (beside `PlaceConstructionGroundTile`), and `DrawMenuRows`' unread parameter is `UnusedMode`; UEMAP2's `RefreshOverviewMode4Area`, `Mode2Area` and `Modes1To4Area` are `RefreshOverviewTileRatingArea`, `CoarseValueArea` and `Layers1To4Area` (masks 16, 4 and 30 select layers 4, 2 and 1..4 of `DrawOverviewPixelsForActiveLayer`); GELDMENU's `*Size14` checks are `*SizeCheck` like the rest of the unit; INFOBOXU's `Terrain`/`TerrainGroup` fields are `MaxTerrainCornerHeight`/`BaseTerrainKind` (the parallel view at line 706 names the same bytes so); DARSTELL's render fields `LandKind`/`Tile` are `SlopeKind`/`GroundKind`; the signed variant of `SCHLUSS.TRegionChildCoordinatesView` is `SignedX, SignedY` (passed as `TileX, TileY`, and indexing `TileOwnerIdMap^[X, Y]` in ABRECHNE). Comments: SCHIRM names the real readers of the quit byte, GFX calls +6 the year and ties the 16-byte stride to `TMonthName`, MAP's nested-helper comment names `PendingCount` and drops round history, and MONITOR's queue-entry comment sits above `TNewsQueueEntry`. `src/data`, `tools/gen_data.py`, the tests, `docs/data-ownership.md` and `rebrew-functions.toml` follow; dated findings keep the old names.
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`); `make check` 516 passed, 6 skipped.

## 2026-12-09: full-read review, block indentation

- Asked: "continue until no more nitpicks"; the full-read reviewer listed misindented blocks in about 20 units (bodies at their `begin`'s column, `then` branches at the `if` column, case arms at uneven depths).
- Change: layout only. `.scratch/reindent.py --all` re-indents the statement part of every parsed routine in all units except GRAPHICS from its block structure (two spaces per level, `begin` after a case label one level deeper, continuations keep their offset from the statement); the four routines whose deeper indent passes 127 characters (`RunAccountingPhase`, `AdvanceActorEventState`, `ShowContextHint`, `AdvanceActorSlotState`) are re-indented without the limit and then wrapped, 14 lines by hand. Three routines the tool cannot parse (`UpdateConstructionPreview`, `RenderConstructionPreview`, `DrawBitmapText`) keep their layout. 4587 lines change; `git diff -w` is empty apart from the wrapped lines.
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`); `make check` 516 passed, 6 skipped.

## 2026-12-09: full-read review, statement and declaration layout

- Asked: "continue until no more nitpicks"; applies the full-read reviewer's remaining layout findings found by scan (`.scratch/scan_punct.py`, `scan_inline_begin.py`, `scan_crammed.py`, `scan_decl_indent.py`), not by the reviewer's line numbers, which the re-indent had shifted.
- Change: layout only. 27 lines get a space after `,`/`;` (and `in [` in WORLDOBJ), with the lines this pushes past 127 characters wrapped. Bodies written on their `begin` or `end` line (`17:begin X;`, `then begin X;`, `X; end;`) in DARSTELL, DATEN, EREIGN, GFX, MONITOR, SABOTAGE, SESSION and UIBASE are split one statement per line. A trailing `then begin`/`do begin`/`else begin` in 15 units moves `begin` to its own line, the form the other units already use, and `end else` before such a `begin` becomes `end`/`else`; every routine is then re-indented with `.scratch/reindent.py`. Routine-local `var`/`const` entries at four spaces under a column-0 header move to two (TIMEEVNT, WORLDOBJ, WAVEFX, SOUND, UIBASE). SESSION loses ten blank lines before `end.`. The `{$I-} BlockWrite(...); {$I+}` lines stay on one line.
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`); `make check` 516 passed, 6 skipped.

## 2026-12-09: full-read review, statement wrapping

- Asked: "continue until no more nitpicks"; the full-read reviewer listed statements broken inside a cast or an index and lines holding only `then` or an operator.
- Change: layout only. 19 lone `then`, `+` and `-` lines are joined to the line above. `.scratch/rewrap.py` joins each multi-line statement that breaks inside an index (not after a comma between subscripts) or right after a cast's `(`, using the re-indent parser for the statement's extent, and re-breaks it at the shallowest bracket depth that keeps lines within 127 characters (after `, `, after `:=`, or before a binary or comparison operator, with a break after `[` only as a last resort); statements with comments are left. About 110 statements in 14 units change; two DARSTELL statements were finished by hand. Breaks after the comma of a two-subscript index stay, as do 29 long nested expressions that need an inner break somewhere.
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`); `make check` 516 passed, 6 skipped.

## 2026-12-09: full-read review, STATEIO aliases

- Asked: "continue until no more nitpicks"; the full-read reviewer flagged STATEIO writing player colors and option bytes through unrelated alias names.
- Change: names only. `src/main/DATEN.INC` places `PlayerColorOrderBytes` four bytes after `EndingAndBalanceFlagBytes` (two two-byte arrays apart), so `EndingFinanceColorState[4..11]` is the storage of `PlayerColorOrder[0..7]`; `GameOptionSaveBytes[0..1]` and `ActorProcessingOptions` are both `absolute ActorProcessingOptionBytes`. STATEIO now saves `DATEN.PlayerColorOrder`, loads the two option bytes into `ActorProcessingOptions.ActorUpdatesEnabled`/`AnimationsEnabled`, and resets `PlayerColorOrder[0..7]` to 1..8.
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`); `make check` 516 passed, 6 skipped.

## 2026-12-09: full-read review, names, comments and constants (round 6)

- Asked: "continue until no more nitpicks"; a fresh full-read reviewer listed 48 findings. This entry covers the names, comments and constants; layout follows separately.
- Change: renames and comments only. DATEN `PurchaseItem` becomes `RepairBuilding` and its field `PriceCode` becomes `Condition` (the body pays `ABRECHNE.ComputeBuildingRepairCost(Kind, Condition)` and resets the byte to 127, the value new nodes get in SCHLUSS). `PlacePalmTree`/`PlaceTouristTile` parameters become `(TileY, TileX)` and `UpdatePalmTreeGrowth`'s `Row`/`Col` become `TileX`/`TileY`, since the first map subscript is the first `RedrawMapRect` argument, `TileX`. INFOBOXU `TInfoBoxState.SetFlag` becomes `ShowAtStoredPosition`. STATEIO loads the scenario and ending bytes through `ScenarioIndex` and `EndingFinanceColorState[1..2]`, the names its save side uses. WORLDOBJ drops its `TFlags` overlay of `MAP.EconomyModelStorage` and indexes `MAP.EconomyModelState.RoadConnectionConversions` as SCHLUSS does; byte +2 of the classified nodes is `DistanceLookupValue`, so `SetClassifiedNodeStateAtPoint` and `RefreshRegionNodeStatesAroundLine` become `SetClassifiedNodeDistanceLookupAtPoint` and `RefreshRegionNodeDistanceLookupsAroundLine`. Smaller renames: MAP `PWordGrid` to `PLocalWordGrid`; BAUMENU `Base` to `DragOffset` and `DrawBuildMenuControlText`'s `Flag, Font` to `Alignment, FontIndex` (passed to `GFX.DrawBitmapText`'s `TextAlignment`, `FontIndex`); SCHIRM's local `PTimerState` alias replaced by `PMainWindowStateView`; OPTIONEN `SourceControl` to `HighScoreForm`; ANIM size assertions get the `SizeCheck` suffix and `UnassignedActorOffset` is replaced by `Word(-1)` beside the other negative pixel offsets. Comments: SOUND's role, REACH's dead `docs/segment-map.md` link, GFX's calendar getter addresses replaced by names and the `ValidateTilePlacement` read-only note, BAUMENU's "capacity145". Constants: ABRECHNE `div PercentDivisor` and `= MaximumPercent` at 1702-1704 and 1892; GELDMENU loan label indices at the four `DrawFinanceText` calls and `FinanceLastLabelIndex` as two loop bounds. Tests follow the renames; `tools/test_baumenu_details.py` puts each stub's `begin end;` on its own line so the 127-character header still compiles. Left: ANIM case labels 38/46 and UBERMENU 55/58, which sit in lists of unnamed kinds; ABRECHNE `*100` and `ValueRatioScore < 100`.
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`); `make check` 516 passed, 6 skipped.

## 2026-12-09: full-read review, edition-aware re-indent (round 6)

- Asked: "continue until no more nitpicks"; round-6 reviewer items 26-33 and 38 (misindented blocks in START, STATEIO, DATMENU, HIGHSCOR, EREIGN, BAUMENU, GFX `DrawBitmapText`, MAP nested routines; `N: begin` case arms).
- Change: layout only. `.scratch/reindent2.py` extends the re-indent tool to routines with multi-line `{$IFDEF ENGLISH}` arms (each edition is parsed with the other arm blanked; the routine changes only when both editions agree on every shared line) and to goto labels (a label sits one level left of its statement). Every `N: begin` case arm is split so `begin` takes its own line one level under the label, then all units except GRAPHICS are re-indented; the lines this pushes past 127 characters are broken after `:=` or before a `+` operand. START `TStartScenarioModeButton.Activate` is rearranged so the `{$IFDEF}` arms hold only the edition-specific statements (the English-only `Scenario8..13Toggle` calls and the two bitmap paths) instead of splitting an `if`/`else` between them; each edition's token stream is unchanged. GFX `DrawBitmapText` moves 12 columns left with its split continuation lines rejoined and rewrapped. MAP's four column-0 nested routines are indented by two. The private-provider fixture in `tools/test_native_recovery.py` now finds MAP routines and their `begin` at the declaration's own indent. `THauptschirm.FormKeyDown` and `LoadAndValidateInstallationPaths` keep their layout: their editions nest statements differently.
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`); `make check` 516 passed, 6 skipped.

## 2026-12-09: full-read review, branch and continuation layout (round 6)

- Asked: "continue until no more nitpicks"; round-6 reviewer items 34-37, 39-41 and 43-48.
- Change: layout only. `.scratch/split_else.py` gives each branch of a one-line `if C then A else B` and each `end else X` its own line (`else if C then X` with no further `else` stays on one line), about 100 sites in 18 units; a lone `else` above an `if` at the same column becomes `else if` (EREIGN, KOMPASS, UEMAP2, WORLDOBJ). `.scratch/rewrap2.py` (the earlier re-wrapper on the edition-aware parser) also re-breaks statements with a continuation line starting with `^`, `.` or `then`, skipping spans that hold a `then`/`do`/`else` body; 19 such statements whose body shared a broken line (BACKGROU, GFX `ValidateTilePlacement`, INFOBOXU, KOMPASS, ABRECHNE, WORLDOBJ statistics updates) are re-broken by hand with the body under its `then`/`do`. Routine headers that ended a line between a parameter list and its type move the whole group down (ANIM, DATEN, GFX, MONITOR, TIMEEVNT, UEMAP2). Column-0 local `var`/`type` sections with entries at four spaces move to two (DATEN, WORLDOBJ), as do record fields four columns deep (START slider views, WORLDOBJ child views). Runs of blank lines collapse to one and blank lines directly before `end` go. UIBASE's eight `begin end;` bodies, SCHIRM's `var Reserved` and SCHLUSS's doubled `for` header take separate lines; the WAVEFX/SOUND no-op comments indent under `begin`; DATEN.INC's `ScenarioKindSets` record (and its `tools/gen_data.py` template) gets spaced punctuation.
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`); `make check` 516 passed, 6 skipped.

## 2026-12-09: full-read review, remaining statement breaks (round 6)

- Asked: "continue until no more nitpicks"; round-6 reviewer items 25, 42 and 44 and the ragged START/OPTIONEN `or` chains it noted.
- Change: layout only. REACH's 55 lines with several statements are split one per line (`.scratch/split_semis.py`, which skips routine headers, directives and declarations). UIBASE constructor headers are refilled to 127 columns with a two-space continuation instead of one parameter per line ending in a packed line; GELDMENU's caption-bank record and two `src/data/UIBASE.INC` records (and their `tools/gen_data.py` template) take one field group per line. Lone `5 +`, `131 +` and `16) or` fragments in ANIM and OBJEKT join their neighbours; 16 conditions broken inside a parenthesised comparison (ANIM, BAUMENU, MAP, MIDIPLAY) break before that group's `and`/`or` instead. `.scratch/rewrap3.py` adds a trigger for statements with a non-final line under 24 characters; its output is kept for DARSTELL, DATMENU, EREIGN, GFX, OPTIONEN, START, UEMAP2 and WORLDOBJ (including the per-comma breaks in WORLDOBJ `TryPlaceConstructionLine` and the `or` chains) and discarded for ABRECHNE, ANIM, ENDE, GELDMENU, MAP, SCHIRM and UBERMENU, where it read worse. Argument lists written one per line after a trailing `(` are left alone.
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`); `make check` 516 passed, 6 skipped.

## 2026-12-09: full-read review, names and comments (round 7)

- Asked: "continue until no more nitpicks"; a round-7 full-read reviewer listed 52 findings. This entry covers its names and comments.
- Change: renames and comments only. DATEN `BasePriceCappedBuildingKinds` becomes `RevenueRateCappedBuildingKinds` (`StepPriceUp` caps those kinds at `RevenueRate`, every other kind at `RevenueRate*3`), with `src/data/DATEN.INC`, `tools/gen_data.py`, two tests and `docs/data-ownership.md`. SCHLUSS `DispatchPrefix: array[0..15] of Byte` becomes `EndingBitmaps: array[0..3] of TBitmap`, the layout `TEndingWindowView` gives the same slots; `RebuildRegionChildLists` becomes `RebuildRegionChildReferences` (it rebuilds each region's reference lists and only walks the global child lists). INFOBOXU `Rate`/`InfoRate` become `Condition`/`InfoCondition` (filled from `QueryClassifiedNodeValues`' `ConditionValue`). START `StartBackgroundBitmap` becomes `BackgroundBitmap`, the name the overlay views use, and its colour swap writes `DATEN.PlayerColorOrder[0]` instead of `EndingFinanceColorState[4]` (same byte). SESSION and DATEN drop the `PBuildMenuStatusByteView` alias for `BAUMENU.PBuildMenuState`. KOMPASS.INC `MouseVmt7*` becomes `CollapseVmt7*` (the collapse button's VMT), with `gen_data.py`, the tests and the `rebrew-data.toml` row (set through `rebrew data set`). Comments: MAP's and DATEN's unit roles, LADEN's "START calls this ... too", UBERMENU's stale `shortcut:` note, the BAUMENU mode-range note moved to `TBuildMenuModeCaptions`, SCHIRM `MapPanAnchor`'s missing offset, and an empty WORLDOBJ `{$F-}`/`{$F+}` pair holding only a cross-reference.
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`); `make check` 516 passed, 6 skipped.

## 2026-12-09: full-read review, branch bodies (round 7)

- Asked: "continue until no more nitpicks"; round-7 reviewer items 16-21.
- Change: layout only. `.scratch/split_body.py` moves a `then`/`do` body to its own line when the statement is broken around it (the `then` sits on a condition's continuation line, or the body itself continues), splitting a case label off the line first (DATMENU, EREIGN, GFX, OBJEKT, SCHIRM, UEMAP2, WORLDOBJ); `with X do if C then S;` one-liners (WORLDOBJ) and case arms `L: if C then A else B` (UBERMENU, WORLDOBJ, INFOBOXU) take one clause per line. The UEMAP2 overview calls and the WORLDOBJ `Details` updates re-break between whole operands. `.scratch/reindent2.py` now keeps a comment that ends a block one level inside it, restoring the indent of the empty-body comments in BAUMENU, SOUND and WAVEFX. `if C then A` / `else B` on two lines and `else X;` stay accepted, like `if C then X;`.
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`); `make check` 516 passed, 6 skipped.

## 2026-12-09: full-read review, directives, blank lines and short tails (round 7)

- Asked: "continue until no more nitpicks"; round-7 reviewer items 24, 25, 31, 33, 35, 49-52 and the ANIM empty-branch subcase of 23.
- Change: layout and literals only. 196 `{$F+}` directives immediately undone by `{$F-}` with only blank lines between are removed from 23 units, and BACKGROU's two adjacent `{$IFNDEF ENGLISH}` blocks merge; 157 routines whose closing `end;` ran straight into the next `{ ADDRESS }` comment get the usual blank line. The doubled blank lines in `src/data/DATEN.INC` and `src/data/UIBASE.INC` go, with their `tools/gen_data.py` templates. DATMENU file-menu region numbers and `FileEndMenuBoundsBytes[$0]` are written in decimal. 48 `begin`/`end;` pairs wrapping one single-line statement with no following `else` are dropped (ABRECHNE, BAUMENU, GELDMENU, INFOBOXU, MAP, WORLDOBJ). ANIM's two clip tests keep their empty `then` branch, now on separate lines with a comment: inverting the comparison changes the emitted code. START's mouse dispatch chains take one `or` operand per line. Statements ending a line in a trailing `(` after `and`/`or` or a trailing `var` move it down (BAUEN, GFX, UIBASE, WORLDOBJ), and 68 tails of 20 characters or fewer join a line ending in `:=`, `+`, `-`, `,` or `div`. One-off re-breaks: the SOUND `111, 112:` case label, UBERMENU's `with ... do` body, OBJEKT's `FrameRanges.Ranges[...]` index, UIBASE's slider range test and SCHLUSS's `PalmAndFootprintCount` sum. `tools/test_english_return_menu.py` and `tools/test_english_scenario_callbacks.py`, which run only when `src/main/DATAVAL.PAS` has been generated, still expected the pre-reformat `begin`/` MONITOR` indent and unspaced `Draw(C:Pointer);virtual;`; they now match the current source.
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`); `make check` 522 passed with `DATAVAL.PAS` present.

## 2026-12-09: full-read review, bracket continuations (round 7)

- Asked: "continue until no more nitpicks"; round-7 reviewer items 29, 32, 34 and 36 (continuation lines and indexes broken inside brackets).
- Change: layout only. `.scratch/bracket_indent.py` raises a continuation line that starts inside a bracket opened on an earlier line to at least that line's indent + 2, when it sat at or left of the opener's indent (lines aligned deeper keep their column; changes stop at a directive inside an open bracket). About 290 lines in 15 units move, including EREIGN's `Facing.SpriteOffsets[...]` lookups, ANIM's coordinate-frame lookups and ABRECHNE's nested `ApplyWeightedScoreFactor` calls, which now step in by nesting level. MAP's four polygon jitter sums and ABRECHNE's two footprint comparisons re-break between whole operands. UBERMENU's ten `HandleMouseDown(`/`HandleMouseUp(` calls take their arguments on the same line, UIBASE's `HandleTextInputKeyDown` headers break between parameters instead of before the result type, and 38 statement tails of 40 characters or fewer (OPTIONEN's volume clamps, ANIM's grid indexes and others) join their line where the result stays within 110 columns. INFOBOXU's row-text arms join a `'_*'` tail and move arm 3's assignment under its label.
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`); `make check` 522 passed.

## 2026-12-09: full-read review, names, constants and directives (round 8)

- Asked: "continue until no more nitpicks"; a round-8 full-read reviewer listed 40 findings. This entry covers items 1-23 and 29.
- Change: names, constants, comments and layout. Line breaks that read as `(A + Frame) mod P` while computing `A + (Frame mod P)` (ANIM, DARSTELL, DATEN, UIBASE, UBERMENU) now keep `Frame mod P` together. MONITOR's `TMonitorFarWords` view of `MAP.NewsVolume` (a LongInt passed as two words to `ApplyNewsVolume`) becomes `TNewsVolumeWords` with `Low`/`High`; the `TNewsQueueEntry` comment that named routines by segment offsets is replaced by what `LoadNewsMonitorResources` and `QueueNewsMessage` do with the 26 entries; MONITOR's five local aliases of the shared monitor types go. UBERMENU's scroll bitmaps become `ScrollThumbBitmap`/`ScrollTrackBitmap` (the slots `TBitmapSlider.Initialize` passes them to); `ReleaseContextHintBitmap` takes `PImageBitmapFormView` like its sibling; SCHIRM's hint-form cast goes through `GFX.PByteValue`. Thirteen VMT views named by segment number (`CompassVMT4`, `SouthVmt7`, `SelectorVmt7` and the rest) take their class-derived names (`MainCompassToggleVMT`, `CompassSouthToggleVMT`, `LoaderMapListVMT`, ...) in `src/data`, `tools/gen_data.py`, the tests, `docs/data-ownership.md` and `rebrew-data.toml` (through `rebrew data set`). START's `PadAfterHScenarioN`/`PadBeforeScenarioNText` follow the scenario 1-6 pattern; GELDMENU `DrawFinanceMenuSelection` locals become `SourceDC`/`DestDC`/`SelectedItemIndex`; 22 unused stack-slot locals take `UnusedFrame<Byte|Word|Long|Pointer|Bytes|Words>`. OBJEKT's `FrameRanges` (same type and address as `Directions`) and SABOTAGE's local `AuctionState`/`Auction` views (same as the unit's `SelectionState`) go; `FreeSabotageData` frees through `SabotageActions`. DATEN's 23 adjacent `{$ENDIF}`/`{$IFNDEF ENGLISH}` pairs merge; SCHLUSS's empty `{$F-}`/`{$F+}` pair and DATMENU's repeated `{$F+}` go. Repeated routine-local constants move to unit level (BAUMENU `ChoiceRowHeight`; TIMEEVNT and DATEN `EventTextFieldWidth`, `TimedEventTableBytes`); GELDMENU keeps one `TFinanceWindowStateView` size check. Size checks are decimal everywhere and EREIGN's `...Size`/`...Size18` checks become `...SizeCheck`; UIBASE `ListSelectShift` is decimal. WaveMix buffer sizes use `SizeOf`; `DARSTELL.AllModeButtons` is exported and used by DATEN and SESSION. `MAP.LastMapTileIndex = 250` (map grids are `0..250`) replaces 97 tile-coordinate literals and the local `LastTerrainIndex`, `LastGridIndex`, ANIM `LastMapTileIndex` and DUMMY `MapEdgeIndex`; the pixel-projection offsets in UEMAP2 and SCHIRM keep their literal. SCHIRM's layout row indexes and SABOTAGE regions 0, 3, 13 and 14 get unit-level names. `.scratch/pack_args.py` re-packs call arguments so none is split mid-term (SABOTAGE, AUKTION, UEMAP2), and UEMAP2's scroll formulas, UIBASE's slider thumb blits and ANIM's `StrToInt(Copy(DataLine, 1, AnimationFieldWidth))` reads re-break between whole terms. Source-shape tests (`test_baumenu_hit`, `test_g10`, `test_native_recovery`, `test_recovered_forms`) follow the new text, and their probe fixtures declare the lifted constants.
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`); `make check` 522 passed.

## 2026-12-09: full-read review, nested routines, headers and spacing (round 8)

- Asked: "continue until no more nitpicks"; round-8 reviewer items 24 and 34-40.
- Change: layout only. Nested routines, with their `{ ADDRESS }` comments, indent two columns per nesting level (ABRECHNE, BAUEN, BAUMENU, MAP, MONITOR, SCHIRM, SCHLUSS, UEMAP2, WORLDOBJ); compiler directives stay at column 0. 210 implementation headers that omitted the parameter list repeat it from the interface. Blank lines inside routine bodies go (GFX, HIGHSCOR, OBJEKT, SCHLUSS, WORLDOBJ) and declaration sections take one blank line before the next routine (CREDIT, SCHIRM, SCHLUSS, UIBASE). Every routine is followed by a blank line; an opening `{$F-}`/`{$I-}` sits directly above the `{ ADDRESS }` comment it applies to and a closing `{$F+}`/`{$I+}` directly below the routine's `end;`. AUKTION record comments and a SCHIRM comment block align to one column; SCHLUSS lists the ENGLISH address tag first. STATEIO's writer passes `[0]` for the flag arrays like its reader; GELDMENU's `var` stands on its own line. `TControlVMT7` precedes `TControlVMT8` in `tools/gen_data.py` and `src/data/UIBASE.INC`. Source-shape tests find routines by `procedure X(` and indent-aware `begin` lookups (`_linked_symbols`), and expect the nested `StopTV` and `ToggleModeButtonFromKeyboard` layout.
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`); `make check` 522 passed.

## 2026-12-09: full-read review, blocks, case arms and I/O directives (round 9)

- Asked: "continue until no more nitpicks"; round-9 reviewer categories 4, 5 and 9.
- Change: layout only. `begin`/`end` pairs around exactly one statement under `then`, `do`, `else` or a case label go (about 200 sites; `.scratch/drop_begin2.py` counts statements at nesting depth 0 and keeps a pair whose removal would let a following `else` bind to an inner `if`); START's two `begin begin` bodies flatten; `else` / `if` pairs left behind join as `else if`. Case labels take a space after the colon; an arm whose multi-line body started on the label line (or on an `else` line) puts the body on its own line, and a one-line arm split as `N:` / `X;` joins when it fits in 110 columns. A routine-wide `{$I-}`/`{$I+}` pair is the first and last line of the routine's statement part (MONITOR's 19 headers, SCHLUSS, TIMEEVNT, SESSION and others); SCHLUSS's repeated `{$I-}` goes; a `{$I-}` or `{$I+}` that switches checking mid-routine (DATEN, SESSION, STATEIO) stays where it is. `test_recovered_forms` expects the moved `{$I-}`/`{$I+}` in `LoadCommonTextResources`.
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`); `make check` 522 passed.

## 2026-12-09: full-read review, statement line breaks (round 9)

- Asked: "continue until no more nitpicks"; round-9 reviewer categories 1, 3 and the operator-placement part of 6.
- Change: layout only. `.scratch/rewrap9.py` re-breaks a multi-line statement when a line breaks inside an index (`^[` at a line end, `[X,` / `Y]`), a continuation starts with a binary operator, a line ends in `*`, `div` or `mod`, a tail of 10 characters or fewer is stranded, a continuation sits at or left of the statement, or the whole statement fits in 110 columns. It joins the statement and breaks at the shallowest bracket depth and lowest-precedence operator that fit, with the operator ending the line, indenting continuations two columns per bracket depth below the shallowest break; breaks inside `[...]` are a last resort, and a re-break is kept only when it has fewer defects than the original. Statements with comments or directives and one-argument-per-line calls are left alone. 246 statements in 30 units change.
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`); `make check` 522 passed.

## 2026-12-09: full-read review, continuation indents (round 9)

- Asked: "continue until no more nitpicks"; round-9 reviewer category 2.
- Change: layout only. `.scratch/cont_indent.py` re-indents the continuation lines of 322 multi-line statements without moving any break: each continuation sits two columns right of the statement plus two per bracket depth at its start, counted from the shallowest continuation of that statement. Ragged `and`/`or` chains, +4/+6 continuations (WORLDOBJ, DATEN, HIGHSCOR, DATMENU, UEMAP2, UBERMENU, OBJEKT, MAP, EREIGN, BAUEN, ABRECHNE) and sibling operands that sat at an inner group's column now follow one rule. Statements with comments or directives are left alone.
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`); `make check` 522 passed.

## 2026-12-09: full-read review, constants, key codes, comments and spacing (round 9)

- Asked: "continue until no more nitpicks"; round-9 reviewer categories 8, 10 and 11 (parts).
- Change: names, constants, comments and layout. MAP's interface gains `LastHalfTileIndex = LastMapTileIndex div 2` (the tile-pair region grid and coarse map, previously `125`, and GFX's local `LastCoarseCell`), `LastActorSlotIndex = 1600` (was local to ANIM and EREIGN and literal in four slot arrays), `LastReservedActorSlot = 35` (InitializeAnimationSubsystem gives slots 1..35 kind 6) and `ActorSlotHighWaterStart = 47` (the high-water mark resets to 47 and every scan of run-time actors starts there), and `SoundEffectCount = 42`; ANIM, EREIGN, SOUND, WAVEFX, SCHLUSS and GFX loops and arrays use them, except interface types of ANIM and SOUND, where MAP is not visible (a comment names the constant; putting MAP in ANIM's interface `uses` changes the binary). `TMapByteValues` is bounded in decimal and `RebuildLandRegions` allocates `SizeOf(TMapByteValues)`; `LastInteriorTileIndex = LastMapTileIndex - 1`. UBERMENU writes river-bridge and bridge-span kinds as `FirstRiverBridgeTerrainKind + variant` and `FirstBridgeSpanTerrainKind + variant`, matching the visual variant stored beside them; GELDMENU's item range ends at `FinanceItemBoundsCount - 1`. Key handlers compare against WinTypes `VK_*` names and `Ord('A')`-style letters (OEM codes 186-222 have no WinTypes name and stay numeric; START, where WinTypes would shadow `Graphics.TBitmap`, keeps `115` with an Alt+F4 note). The form-stream boilerplate line goes from the eleven unit headers with no form; DARSTELL's header says the stock Printers code follows it in segment 10 (also in `tools/unit_names.py`); MAP's codegen and leaf-count notes, UIBASE's review jargon and the `shortcut:` notes in DATMENU, INFOBOXU, SOUND and WAVEFX become plain statements. UIBASE's nine statements before `end` take a `;`; `HOLIDAY.DPR`, PAUSE and ABRECHNE operators are spaced. Tests read the constants from MAP (probe units copy MAP's interface `const` block) and expect the key names and spaced DPR.
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`); `make check` 522 passed.

## 2026-12-09: full-read review, qualification, spelling and argument breaks (round 9)

- Asked: "continue until no more nitpicks"; round-9 reviewer categories 6 and 7 (parts) and remaining index breaks from 1.
- Change: names and layout only. `PlaySoundEffect`, `ActivateWaveMixer`, `DeactivateWaveMixer`, `SetWaveOutputVolume`, `InitializeWaveMixer`, `ShutdownWaveMixer` and `ApplyNewsVolume` are called unqualified everywhere (SOUND declares them only outside ENGLISH, WAVEFX only inside it, so the plain name resolves per edition); the `ReadStateHook`/`WriteStateHook` calls stay qualified because ten units declare those names. Bare `BitBlt` calls in DARSTELL, GFX, UBERMENU and AUKTION become `WinProcs.BitBlt` like the other 165. `String` is written `string` and INFOBOXU's `ClassId` is `ClassID`; ANIM, GELDMENU and SCHIRM functions that never read `Result` assign to the function name like the rest of the tree, and the `then` bodies this pushed past 127 columns move to their own line. BAUEN's two route-queue counts break after the call's `(` instead of inside `^^[...]`; DATMENU's file-menu blits space their `-`/`+` and re-break between operands. A continuation after a binary operator inside an argument list is indented two more columns than the arguments (`.scratch/cont_indent.py`, 63 statements), and `.scratch/rewrap9.py` keeps a final tail of 10 characters or fewer on the previous line when it fits. Tests expect the unqualified sound calls and the `string` spelling. MAP.PAS is left out of this change: another editor had uncommitted work in it, so this batch was verified in a separate worktree against MAP at HEAD.
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`) with MAP.PAS at HEAD; `make check` 522 passed in that worktree.

## 2026-12-09: full-read review, unused frame locals (round 9)

- Asked: "continue until no more nitpicks"; round-9 reviewer category 7 (parts).
- Change: names only. Locals named `Reserved*` or `Spare` that no statement reads or writes (they exist only to reproduce the original stack frame size) are renamed `UnusedFrame<Byte|Word|Long|Pointer|Bytes|Words>[A-C]` by declared type, and the trailing comments that explained them go, in ABRECHNE, ANIM, BAUEN, COMMONTX, ENDE, EREIGN, GELDMENU, GFX, INFOBOXU, SCHIRM, SOUND, UEMAP2, WAVEFX and WORLDOBJ. `tools/test_recovered_forms.py` expects the new names. MAP.PAS is left out (another editor's uncommitted work).
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`) with MAP.PAS at HEAD; `make check` 522 passed in the verify worktree.

## 2026-12-09: full-read review, I/O directives, sections and parameter groups (round 9)

- Asked: "continue until no more nitpicks"; round-9 reviewer categories 9 and 11 (parts).
- Change: layout only. SESSION's `WriteWindowStates` and `RestoreWindowStates` wrap their statement parts in one `{$I-}`/`{$I+}` pair instead of one pair per `BlockRead`/`BlockWrite` (the statements between do no I/O). SCHIRM's two adjacent `private` sections merge; UIBASE.INC's second `type` keyword goes. Every nested routine has one blank line before its comment or directive block and one after its `end;` or closing `{$F+}` (15 lines in ABRECHNE, BAUEN, BAUMENU, MONITOR, SCHIRM, SCHLUSS, UEMAP2, WORLDOBJ). UIBASE's constructor headers group consecutive same-type parameters (`InitialLeft, InitialTop, InitialWidth, InitialHeight: Integer`). `tools/test_g10.py` cuts the nested countdown routine at its closing `{$F+}` line. Left as is: HIGHSCOR.INC's alternating `const`/`type` (each VMT anchor must precede its type), the `{$IFDEF}` `var` pairs in DATEN and STATEIO, and GRAPHICS.PAS (stock VCL). MAP.PAS is left out (another editor's uncommitted work).
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`) with MAP.PAS at HEAD; `make check` 522 passed, `make metadata` and `make docs-check` clean in the verify worktree.

## 2026-12-09: full-read review, notes on byte-required shapes (round 9)

- Asked: "continue until no more nitpicks"; round-9 reviewer category 10.
- Change: comments only. Each shape below got a one-line note after the simplified form was built and compared (`cmp` failed for every one): DARSTELL's `+ 0` index term, EREIGN's `Boolean(1) and` test and two `+ 1 - 1` loop bounds, SCHIRM's `GameSpeedPeriod * 1`, BACKGROU's two `LoanLimit` self-assignments, ABRECHNE's empty owner-tile test, and the one-pass loops in SABOTAGE, GELDMENU and UEMAP2. STATEIO's three dialog tests whose branches both `Halt(0)` note that the original tests the result.
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`) with MAP.PAS at HEAD; `make check` 522 passed in the verify worktree.

## 2026-12-09: OPTIONEN hunk backed out

- Change: `2a2b5de8` removes the nine-line `{$IFDEF FREE_DATA}` track-caption block that `f9438821` committed from OPTIONEN.PAS. It was another editor's uncommitted work, staged by a broad `git add`; their working copy keeps it. The reference editions never compiled it (`FREE_DATA` is unset).
- Verified: `git show 2a2b5de8:src/main/OPTIONEN.PAS` equals `git show 024e87c2:src/main/OPTIONEN.PAS`.

## 2026-12-09: full-read review, round-10 layout and qualification fixes

- Asked: "continue until no more nitpicks"; round-10 reviewer sections 1 to 6.
- Change: names and layout only. The 45 `SOUND.`/`WAVEFX.`-qualified sound and mixer calls left in DATMENU, BACKGROU, SABOTAGE, DATEN and GFX are unqualified. `File` as a type is written `file`. ABRECHNE's nested `ApplyWeightedScoreFactor` scoring calls, its record fields `FirstChildCursor`/`SecondChildCursor`, HIGHSCOR's English toggle arm, SCHIRM's `Ord('G')` arm, DATEN's list loop bounds and palm-tree case `else`, STATEIO's `Modatyp.dat` operand, WORLDOBJ's `for ... to` bounds and UEMAP2's header continuations (+4 to +2) take the house indents; UEMAP2's three short implementation headers repeat their parameter lists. Lines that began with a binary operator end the previous line with it (ABRECHNE, ANIM, EREIGN, INFOBOXU, SOUND, UIBASE, SCHLUSS); BAUEN's `* 4 then` stays because the operator-at-end form is 128 columns. Statements broken inside an index or after a lone `(` (ABRECHNE, DATEN, SOUND, WORLDOBJ, DATMENU, SCHIRM, DARSTELL, BAUEN, ANIM) break between whole operands. DATMENU's two `{$IFDEF ENGLISH}` arms share their final statement once after `{$ENDIF}`. `then` and `else` bodies that shared a line with an `if` whose other branch is on its own line move to their own line (54 and 78 sites); case-`else` bodies drop their `begin`/`end` (ANIM, DARSTELL, GELDMENU). SCHIRM's second `type`, OBJEKT's blank line inside a `type` section and the `45:;` labels go; GFX's `Done:` label stands alone; the GFX and GAMELOAD frame comments sit under `var`. Binary `+ - * / = <> <= >= < >` are spaced everywhere (708 lines; OPTIONEN.PAS is left out because another editor has uncommitted work in it), re-breaking 15 lines that would pass 127 columns. Tests expect `file`.
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`) with MAP.PAS and OPTIONEN.PAS at HEAD; `make check` 522 passed, `make metadata` and `make docs-check` clean in the verify worktree.

## 2026-12-09: full-read review, round-10 constants, names and comments

- Asked: "continue until no more nitpicks"; round-10 reviewer sections 7 to 9.
- Change: names, constants and comments. BAUMENU's interface declares `NoMainMenuItem = 23` (the mode-bar cells are 0..22; `GetMainMenuItemUnderCursor` returns 23 when the pointer is over none), used in BAUMENU, SCHIRM, DATEN and SESSION. ANIM's early loop exit assigns `ActorSlotHighWaterStart - 1` (the loop bound) instead of `46`; WORLDOBJ's neighbour guards compare against `MAP.LastMapTileIndex - 1` instead of `249`. UIBASE's text-input key labels use `Ord('A')..Ord('Z')`, `Ord('0')..Ord('9'), Ord(' ')` and `VK_NUMPAD0..VK_NUMPAD9`, and the German-layout arms (222, 192, 186, 219) and SCHIRM's 186/219 keys carry comments naming the key. Never-referenced locals named `Unused*`, `Reserved*` or `UnusedStackByte` in AUKTION, GAMELOAD, GFX, HIGHSCOR, INFOBOXU, MONITOR, OBJEKT, REACH and WORLDOBJ follow the `UnusedFrame<Type>` convention (`string` gives `UnusedFrameString`; class and `THandle` locals keep their names). UEMAP2's heading-drag view field `Origin` is `DragOffset` (it holds cursor minus form Left/Top, the state field `HeadingDragOffsetBytes`); EREIGN's local `TToolPreviewView` fields are `ActorCount, TileX, TileY` like MAP's `TToolPreviewStorageView`, and `RestoreCount` is `PreviewActorCount`; ABRECHNE's two `Actor` parameters are `ActorIndex` like their siblings. The ABRECHNE and ANIM header role lines (and `tools/unit_names.py`) describe the units' routines. GFX's footprint-record comment names `Width` (+6) and `VariantSpan` (+10); UEMAP2's two comments restating `UnusedFrame*` go; UIBASE notes that the toggle blit passes Height for both dimensions. EREIGN's repeated `KindSpecificValue := 0` and ANIM's repeated `SpawnOriginPosition` store got the byte-identity note after a build without each failed `cmp`. Not done: the UEMAP2 `UnresolvedSavedTailBytes` pan-anchor and OBJEKT `KindSpecificLimit` comments (the review's claims were not confirmed), OBJEKT's two `UpdateHarborActorSpriteOffsets` calls (both run on one path, so not a duplicate). Tests copy `NoMainMenuItem` into the BAUMENU probe and expect `UnusedFrameString`.
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`) with MAP.PAS and OPTIONEN.PAS at HEAD; `make check` 522 passed, `make metadata` and `make docs-check` clean in the verify worktree.

## 2026-12-09: full-read review, round-11 layout, names and comments

- Asked: "continue until no more nitpicks"; round-11 reviewer sections 1 to 14.
- Change: names, comments and layout only. `else` bodies after a `then` branch on its own lines (40 sites, including after `end`) and the one-line `else if ... then stmt` arms of such chains (ABRECHNE, UIBASE, DATEN, AUKTION, GFX, WORLDOBJ) put the body on its own line. Case `else` arms written `else if` (ABRECHNE, ANIM, BAUMENU, DATEN, EREIGN, STATEIO) become `else` with the `if` two columns in. DATEN's `WriteWindowStates`/`RestoreWindowStates` use one routine-wide `{$I-}`/`{$I+}` pair like SESSION's twins. One-statement case arms join their label (ANIM, AUKTION, EREIGN, SOUND, UBERMENU, SCHIRM). Continuations in BAUEN, ANIM, UEMAP2, SCHIRM and DATEN follow the bracket-depth rule; ANIM's `:= 255` break moves after `:=`; breaks after a lone `(` in ABRECHNE, GELDMENU, WORLDOBJ, UBERMENU and EREIGN go. Seventeen two-line routine headers that fit in 127 columns are joined, and UEMAP2's `OverviewPixelsToMapCell` interface header breaks at the `;`. BAUEN drops a `begin`/`end` around a lone `if`; `Readln` is `ReadLn` in INFOBOXU and ANIM. MONITOR's `TSharedMonitorBounds` fields are `MinX, MinY, MaxX, MaxY` (they are passed straight to `PointWithinBounds(X, Y, MinX, MinY, MaxX, MaxY)`) and `MarkerPos` is `Bounds` like the other views of the same storage. Blank lines between a routine's local `type` and `const`/`var` go (DATEN, GELDMENU, SOUND, WORLDOBJ); DATEN.INC's repeated `const` goes; DATEN's `{$ENDIF}` sits under its `end;`; SCHLUSS's nested variant labels indent under their `case`; UBERMENU's `with ... do` body moves to its own line. MONITOR's role line names the save/load and table loaders; UBERMENU's 187/189 keys and UIBASE's sharp-s arm carry key comments. Tests expect the MONITOR field names. Files another editor is changing (MAP.PAS, OPTIONEN.PAS, build.sh, docs/forms.md, tools/prepare_build_inputs.py and its test) are left out.
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`) with those files at HEAD; `make check` 522 passed, `make metadata` and `make docs-check` clean in the verify worktree.

## 2026-12-09: full-read review, round-12 names, layout and comments

- Asked: "continue until no more nitpicks"; round-12 reviewer sections A to G.
- Change: names, comments, layout and unused local types only. SCHIRM's timer views name their fields after the window views over the same storage (`Menu`/`TitleDoubleClick` as in GELDMENU's `TFinanceWindowStateView`, `MenuImage`/`HeadingDoubleClick`/`LayoutIndex` as in UEMAP2); `HideMainInfoBox` takes `Window`. UBERMENU's `TMenuButtonState` lists `Top, Left, Width, Height` like `TBitmapControlBase`, byte 41 is `Visible` as in DATEN's `TWindowStateView`, and the private `MenuOffBitmap` is `PercentGaugeBitmap`. Locals renamed for what they hold: EREIGN `RouteMask`/`MovementData`, ANIM `ProjectedColumn`/`ProjectedRow`, MONITOR `ButtonStrip`, `ButtonStripHandle`, `DragOffset`, `WindowBackground`, `TitleBackground`, `InfoBox`, `Templates`; DARSTELL's column state uses `ObjectElevation` (`GetMaxCellHeight`), `TerrainElevation` (`GetViewCornerHeight`) and `GroundMaskPending` (set before the next ground blit's `SRCAND` pass); BAUEN's routine-local route-start types are `TRouteStartMapPoints` and pointers. Redundant `begin`/`end` around a lone `with`, `while`, `for` or `case` go (DATEN, SESSION, UBERMENU, AUKTION, ANIM). `EOF` is `Eof`; ABRECHNE uses `MaximumPercent`, DARSTELL `LastViewportColumn`, UIBASE `Key + Ord('0') - VK_NUMPAD0`. ANIM's 34 one-argument-per-line `AssignActorSlotFields` calls are packed to 127 columns (two whose arguments do not fit stay); after-`(` breaks in HIGHSCOR, LADEN and DATMENU, INFOBOXU's stranded `100) +` and BAUMENU's `FREE_DATA` blit sizes are joined; UBERMENU and WORLDOBJ continuations follow the bracket-depth rule; SESSION's `{$I+}` closes the routine; WAVEMIX external declarations that fit sit on one line. ANIM, GFX and UIBASE comments are corrected; SCHLUSS and MONITOR role lines name the region lists and the remaining loaders. Six unreferenced local types in GFX, BAUEN and UEMAP2 go. Tests expect the MONITOR names.
- Declined: ANIM's numeric case label lists keep 38 and 46 as numbers among the other kind literals; BAUMENU `Pad10` stays under the Pad* rule; UEMAP2 `HeadingDragOffsetBytes` stays, since its first four bytes hold the cursor minus the window origin (`GetCursorPos` then subtract), a drag offset.
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`) with the other editor's files at HEAD; `make check` 522 passed, `make metadata` and `make docs-check` clean in the verify worktree.

## 2026-12-09: full-read review, round-14 names, layout and casts

- Asked: "continue until no more nitpicks"; round-14 reviewers A to D.
- Change: names, comments, layout, unused local types and byte-neutral casts only. Fixes round 13's HIGHSCOR joins, which hit lines shifted by an earlier join in the same file: `end; Assign(...)` is two lines again and the index-10 copy is joined like its siblings. START's color view over `EndingFinanceColorState[3]` is `TOwnerPaletteIndices` (element N is `PlayerColorOrder[N - 1]`, as UEMAP2's `OwnerPaletteIndices` reads it) with loop local `OwnerIndex`; START drops `PStartFormSlot(@MAP.StartFormPtr)^` for the plain `Pointer` `MAP.StartFormPtr` (143 sites) and `Self.Hide` for `Hide`; DATEN drops the same slot cast for seven `Pointer` globals. Renames: DATEN `LocaleLetter`; EREIGN `SpawnCoord`/`OffsetCoord` and four size-check constants named after the type they check; ANIM `GridRow`, `TileGridBytes` and unqualified `PActorStates`; MONITOR's third canvas handle `Back` as in `TSharedMonitorHandles`; WORLDOBJ `Region`; DATMENU `BaseName` and `Dispatch`. GELDMENU's `HitTestFinanceItem` assigns its own name instead of `Result` like every other unit outside GRAPHICS. Joins that fit (ANIM, SCHIRM, BAUEN, MONITOR, BAUMENU, WORLDOBJ, AUKTION), SABOTAGE's index break moved to `:=`, GFX.INC's `[0..3, 1..12]`. Unused local types go from BACKGROU, ENDE, GAMELOAD and INFOBOXU.
- Declined: `BACKGROU.SharedButtonBitmapCount` stays (interface constant asserted by `tools/test_recovered_forms.py`); UBERMENU.INC's `MenuScrollVMT` names come from `tools/gen_data.py` and `rebrew-data.toml`, out of scope for a layout pass; KOMPASS `ModeButtons` keeps the project-wide "mode" naming; DATMENU 849-851 continuation indent stays.
- Byte-checked: the START and DATEN slot casts and GELDMENU's `Result` rewrite build identical.
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`) with the other editor's files at HEAD; `make check` 522 passed, `make metadata` and `make docs-check` clean in the verify worktree.

## 2026-12-09: full-read review, round-15 names, layout and source-of-truth fixes

- Asked: "continue until no more nitpicks"; round-15 reviewers A to D.
- Correction: the build copies `src/data/*.INC` and `src/runtime/GRAPHICS.PAS` over the ignored copies in `src/main`, so round 13's GRAPHICS "complete 16-byte" fix and round 14's GFX.INC `[0..3, 1..12]` never reached tracked files. Both are now made in `src/runtime/GRAPHICS.PAS` and `src/data/GFX.INC`; the declared type in `rebrew-data.toml` (`uv run rebrew data set --type`) and `tools/gen_data.py` follows.
- Change: names, comments, layout and byte-neutral casts. DATEN's session views name their fields by offset: main screen `CornerImage` (0x19C, `eckimage`) and `CompassToggle`, finance window `Image` (0x180), `ValueToggle` and `ValueToggleSelected`. Renames: ANIM `ProjectActorToScreenCoords` takes `ActorIndex`; ABRECHNE `IsClear`; SCHLUSS `NewHead`; WORLDOBJ `BridgeDemolitionCost`; UBERMENU `Pad0B`; BAUMENU `TPointerShiftBits`; SOUND and WAVEFX `Mixer` for the whole mixer view; MAPTOOLS `SelectionState` as in SABOTAGE; REACH's unused menu locals `UnusedFrame*`. BAUMENU's key arm uses `VK_F1..VK_F12, Ord('1')..Ord('9'), VK_PAUSE`; BAUMENU's empty music test is `then;`. SOUND drops a second `absolute` alias of the same variable; SCHLUSS centers with `Integer(...)` like START; SCHIRM's overview refresh drops the `@Byte(...^)` wrapper like its siblings; GFX drops `ClearByteBufferView`, an uncalled copy of `ClearByteBuffer` with no native address. A redundant `begin`/`end` goes in ANIM; joins and rewraps in ANIM, ABRECHNE, EREIGN, UEMAP2, DATEN and BAUEN; continuation indents in BAUEN, OBJEKT and UBERMENU. "Kept" notes on BAUMENU's two empty tests.
- Declined: the MAP-declared `GroupPositions` names (MAP.PAS belongs to another editor's open work); SCHIRM 565/738 scrollbar indents; blank lines grouping UEMAP2 and ABRECHNE type sections; EREIGN 262/285 and ANIM 2647/2650 joins that would break symmetry with siblings that cannot join; the `- 1 - 1` and `- 1 + 3` shapes in BAUEN.
- Byte-checked: dropping either BAUMENU empty test changes the build; the SCHLUSS cast, SCHIRM wrapper, SOUND alias and GFX routine deletion do not.
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`) with the other editor's files at HEAD; `make check` 522 passed, `make metadata` and `make docs-check` clean in the verify worktree.

## 2026-12-09: full-read review, round-16 names, layout and notes

- Asked: "continue until no more nitpicks"; round-16 reviewers A to D.
- Change: names, comments, layout and byte-neutral spellings. Renames: ABRECHNE `ClassZeroHead`/`ClassZeroCursor` in the two English-only routines (same type and storage as the German ones) and `StateHeader` for the accounting header view in the save/load pair; UEMAP2 `TagHighWord` (the high word of the timer's `Tag`) and `DeltaX`/`DeltaY` as the callee names them; MONITOR's third canvas handle `Back` (round 14's edit missed the line); WORLDOBJ `Region` for three more `FindRegionById` results; UBERMENU's unreferenced window-state mirror uses the form's `Title*` field names; UIBASE `C` like the other call-view methods; BAUEN `TLoanRequestFlags` as in `BalanceActorLoans`; INFOBOXU `ModeIndex` (the loops index the per-mode masks); HIGHSCOR's private `PrimaryBitmap` and its DATVIEWS/DATMENU mirrors are `ActionButtonBitmap` (`highbu.bmp`, paired with `PressedActionButtonBitmap`); `TextFile` locals that hid the RTL type are `CaptionFile` (COMMONTX, ENDE) and `ProbeFile` (REACH); `DestDC` is `DestinationDC` in INFOBOXU, PAUSE, GELDMENU, ENDE and DATMENU like BAUMENU and SABOTAGE. SCHIRM tests `DATEN.ScenarioIndex` like BAUMENU; BAUMENU indexes `ChoiceVariants^[..., Index, 0]` like its other uses. START's dispatch-view comment names its real callers; START joins 63 `ClearSelection(`/`Draw(` calls; DATEN, ABRECHNE, ENDE and SABOTAGE rewrap lines. Comments: EREIGN's tool-mode arm that subtracts 1000 says so, ABRECHNE's field-less `with` is marked kept, and the empty WAVEMIX callbacks drop "intentionally".
- Byte-checked: EREIGN's `- 1000` and ABRECHNE's `with` each change the build when altered; `ScenarioIndex` in SCHIRM does not.
- Declined: START's duplicated `{$IFDEF ENGLISH}` toggle bodies stay (restructuring directives is outside this pass); mixed unit qualification in HIGHSCOR, INFOBOXU and STATEIO; GAMELOAD's strip bitmap names (declared in MAP).
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`) with the other editor's files at HEAD; `make check` 522 passed, `make metadata` and `make docs-check` clean in the verify worktree.

## 2026-12-09: full-read review, round-17 names, casts and layout

- Asked: "continue until no more nitpicks"; round-17 reviewers A to E.
- Change: names, comments, layout and byte-neutral spellings. Device-context locals are `SourceDC`/`DestinationDC` in EREIGN, UEMAP2, GFX, UIBASE (six routines) and SCHIRM (ten routines); the last `TextFile` locals are `CaptionFile` (START, SCHLUSS); `FindRegionById` results are `Region` in SCHLUSS and BAUEN (`CandidateRegion`, `InitialRegion`); ABRECHNE `DataDirectory`; WORLDOBJ `Balances` as in its siblings; SESSION `LocaleLetter` as in DATEN; DATMENU `DeleteSelectedMapFile` names its parameter `Window` like its siblings; DARSTELL `LowerBoundHeight`/`UpperBoundHeight` as the callee names them, the render-state field `ExtraRow` (overlays `RenderExtraRowIndex`) and the table aliases by their element types (`TRenderSlopeRotations`, `TRenderUpperGroundRotations`, `TRenderLowerGroundRotations`, `TRenderColumnOffsets`, `TRenderRowOffsets`); ENDE and COMMONTX `TCurrencyText` for the caption-5 currency suffix; LADEN's private `Selector` is `MapList` as INFOBOXU's overlay names it. Dropped identity casts: WORLDOBJ `PRegionState` (2), GELDMENU `PFinanceWindowStateView(@Window)^` (4) and `PFinanceItemTableView(@Window)`, SCHIRM `Byte(...)` (2), and SESSION's seven `PPointerSlot` casts on plain `Pointer` globals as DATEN already has. Redundant `begin`/`end` dropped in INFOBOXU, ENDE and BACKGROU (four arms). MONITOR joins its canvas-handle fields; SOUND and DATMENU rewrap to match their siblings. KOMPASS's comment names its callers. `src/runtime/GRAPHICS.PAS`: `SaveToClipboardFormat` comments match the declared method, the `Metafile` note says "metafile", and three orphan comments are deleted.
- Byte-checked: all cast drops build identical.
- Declined: STATEIO's `ActorFrameEnabled`-style aliases stay (they read more clearly than the array elements).
- Tests: `test_english_endings.py` and `test_recovered_forms.py` expect the new spellings.
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`) at HEAD bbf4d99b with the other editor's files at HEAD; `make check` 522 passed, `make metadata` and `make docs-check` clean in the verify worktree.

## 2026-12-09: full-read review, round-18 names and layout

- Asked: "continue until no more nitpicks"; round-18 reviewers A to L (the first five ran out of time, so the unread files went to seven follow-up reviewers; every unit was read).
- Change: names, layout and one redundant declaration. Renames: GELDMENU `RefreshFinanceAccountTotals` loops with `AccountIndex` like `InitializeFinanceWindow`; SCHIRM's `R` array is `CellAndAnchor` (elements 0-1 are the map cell, 2-3 the form-relative cursor anchor); ENDE's duplicate local pointer types take one name each (`PEndMenuBitmapSlot`, `PEndMenuExtent`), and `FormShow` uses the unit-level `PEndMenuReceiver` instead of an identical local type. BAUMENU's nested `BlitBuildPreviewTile` drops the `Frames` alias its enclosing routine already declares. Layout: HIGHSCOR joins two split `Initialize(` calls like their siblings; DATMENU, SESSION and DATEN join statements that fit in 127 columns; DATMENU's `RestoreBackground(` call and UEMAP2's `DrawOverviewTileRatings` call break like their siblings; UBERMENU's interface header wraps like its implementation; ANIM's `AssignActorSlotFields` header breaks between parameter groups; EREIGN's `TEventPoint` puts `case` on its own line like every other variant record; blank lines around `{$ENDIF}` and between interface types and routines (BAUMENU, BACKGROU, MIDIPLAY, WORLDOBJ, GFX) match the rest of the tree; SCHIRM's two-line comment is one block.
- Byte-checked: the BAUMENU declaration removal and the ENDE type merge build identical.
- Declined: ANIM's `Maps` overlay stays (`FacingTables` pushes 45 lines past 127 columns, `Facing` 19, and `Facing.FacingOffsets` repeats itself); HIGHSCOR 239-240 stays split to match 241-242, which cannot join.
- Tests: `test_recovered_forms.py` expects `CellAndAnchor`.
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`) with the other editor's files at HEAD; `make check` 522 passed, `make metadata` and `make docs-check` clean in the verify worktree.

## 2026-12-09: full-read review, round-19 names

- Asked: "continue until no more nitpicks"; round-19 reviewers A to G (every unit read; A found nothing).
- Change: names, one indent, one address spelling. START's numbered terrain sliders are `TStartTerrainPresetRowSlider` and `TStartTerrainPresetColumnSlider` (their `Activate` writes `DATEN.TerrainPresetRow`/`TerrainPresetColumn`, and each sits on the matching label row), with their fields, views, VMT anchors in `src/data/START.INC`, `tools/gen_data.py`, `rebrew-data.toml` (`rebrew data set`), `rebrew-functions.toml` (`make metadata`) and the `docs/findings.md` paragraph that called them unresolved. OBJEKT's route bitmask overlay is `RouteMask` as EREIGN computes the same value; WORLDOBJ's second event list is `ClassOneOrTwo*` as the same storage is named at line 652; MONITOR's template tables are `TSharedMonitorTemplateTable`; DATEN's session aliases are `PSessionOverview` and `TSessionInfoBox` after the windows they cast; LADEN's local `PStartFormControl` casts `MAP.StartFormPtr`; SOUND's earthquake routine uses `Coord` like its three siblings; DARSTELL writes `DCs`, UBERMENU `VMTOffset`. SESSION takes `@MAP.SabotageWindowStorage` without `[0]` like its other three uses. INFOBOXU 289 indents by bracket depth.
- Byte-checked: the SESSION address spelling builds identical.
- Tests: `test_native_recovery.py` expects the new slider and template-table names.
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`) with the other editor's files at HEAD; `make check` 522 passed, `make metadata` and `make docs-check` clean in the verify worktree.

## 2026-12-09: full-read review, round-20 names and slot casts

- Asked: "continue until no more nitpicks"; round-20 reviewers A to G (every unit read; F found nothing).
- Change: names, one character constant, and dropped slot casts. START's start-screen captions are named after the `Start.txt` lines they hold: `PlayerNameInput` (its text becomes `DATEN.PlayerNames[0]`), `PlayerNameLabel` ("Name:"), `EconomyLevelCaptionLabel`/`EconomyLevelCenterLabel`/`EconomyLevelRightLabel` ("Schwierigkeitsgrad:", "leicht", "schwer" around the economy slider), `TerrainGeneratorModeLabel` ("Inselform:" above the mode toggles) and `CreditHeaderLabel` ("Ein Spiel von:"), with their text fields and pads. EREIGN's sprite-table overlay is `Sprites` as OBJEKT names it; MONITOR's alias of `MAP.SharedButtonBitmaps` is `ButtonBitmaps`; DATEN `AdvanceTimedEvents` uses `EventIndex` like the other timed-event routines and `UpdatePalmTreeGrowth` names its point `PalmTile`. UIBASE writes `Ord('?')` as its comment says. `PPointerSlot(@MAP.X)^` casts on the plain `Pointer` globals `StartFormPtr`, `HighscoreFormPtr`, `HighScoreTablePtr` and `HighScoreCaptionsPtr` are dropped in BACKGROU, LADEN, HIGHSCOR, DATEN, GFX and GAMELOAD (as round 13 did for START and DATEN); HIGHSCOR joins seven lines that now fit, and LADEN's local `PStartFormControl` is replaced by `TControl(...)`.
- Byte-checked: dropping the `@Byte(...)` wrapper around `HighscoreFormPtr^` in GFX and GAMELOAD changes the build, so only its inner slot cast goes (`@Byte(MAP.HighscoreFormPtr^)`, like the neighbouring `@X(...^)` arguments). Every other cast drop builds identical.
- Declined: START's `AuxiliaryButton` keeps its name (only its caption says "Version: Deutsch"; nothing links it to the language handler).
- Tests: `test_english_start.py`, `test_english_background.py` and `test_native_recovery.py` expect the new names.
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`) with the other editor's files at HEAD; `make check` 522 passed, `make metadata` and `make docs-check` clean in the verify worktree.

## 2026-12-09: remaining slot casts on plain Pointer fields

- Asked: "continue until no more nitpicks"; follow-up sweep after round 20 for the same cast.
- Change: `PPointerSlot(@MAP.X)^` becomes `MAP.X` for the remaining plain `Pointer` fields `FileMenuState.FormPtr`, `FileMenuState.BackgroundBitmapPtr`, `OptionsFormSlot.FormPtr` and `TileRenderDefinitionsPtr` (CREDIT, DATEN, DATMENU, GAMELOAD, GFX, HIGHSCOR, SESSION; 63 sites). DATMENU joins six lines that now fit. Casts on typed globals (`CompassFormPtr`, `FinanceMenuFormPtr`, `GroundNumberTablePtr`), on `MenuWindowOffset` (Word) and on byte storage stay, since there the cast changes the type. OPTIONEN.PAS is untouched (another editor's uncommitted work).
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`) with the other editor's files at HEAD; `make check` 522 passed, `make metadata` and `make docs-check` clean in the verify worktree.

## 2026-12-09: full-read review, round-21 names and comments

- Asked: "continue until no more nitpicks"; round-21 reviewers A to G (every unit read; B and G found nothing).
- Change: names and comments. ABRECHNE's casts of `OverviewMapFormPtr` and `InfoBoxFormPtr` are `POverviewWindowByte` and `TInfoBoxWindowView` (they name no viewport or accounting state), and two `RefreshOverviewTileRatingArea` calls join their last argument. DARSTELL's owner-color view is `TPlayerColorView`/`PlayerColors`/`Color` (`Values[1..8]` overlays `PlayerColorOrder[0..7]` and indexes the owner rectangles by player), `Background.First` is `SlopeTableOffsets` as DATEN.INC names the same storage, and the unit header names what the unit does. SOUND's saved flag is `SavedSoundEffectsEnabled` (it holds `GameFeatureFlags[1]`, the sound-effects toggle). DATEN's ignored rating parameter is `UnusedActor` like the unit's other ignored parameters. SCHIRM's `TMainWindowStateView` comment says it views the form from 0x1b8 and that the stream routines transfer twenty-one of its fields; GELDMENU drops the only comment calling an `UnusedFrameWord` unresolved. GRAPHICS.PAS gets a `{ TGraphic }` heading like its siblings and a plainer variant-label note.
- Declined: single `if ... else` statements wrapped in `begin`/`end` (MONITOR, OBJEKT, BAUMENU) stay as dangling-else guards; index-bracket continuation indents in EREIGN and ANIM; DATMENU's drag-clamp indent (the same shape differs across five units). ANIM's `TTileDrawParametersView` mask/source names are reversed against DARSTELL's raster ops, but ANIM copies them into `MAP.TSpriteRenderStateView`, which is in MAP.PAS (another editor's uncommitted file), so both are left for a change that can touch MAP.
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`) with the other editor's files at HEAD; `make check` 522 passed, `make metadata` and `make docs-check` clean in the verify worktree.

## 2026-12-10: full-read review, round-22 names, comments and layout

- Asked: "continue until no more nitpicks"; round-22 reviewers A to G (every unit read; C found nothing).
- Change: names, comments, two constants, layout and one read spelling. INFOBOXU's field at 0x1B2 is `Placement`/`InfoPlacement` as its two sibling views name it, and the descriptor view's `ClassNode`/`Mode` are `ClassifiedNode`/`DisplayMode` like the other views of those offsets; its auction check reads `MAP.TimedEventTablePtr^` like every other unit, which leaves its two local `PTimedEventRows` types unused, so they go. EREIGN's `Deferred` is `SkipSpriteUpdate` (nothing is postponed; it only skips the sprite refresh). BAUMENU's placement-rule overlay is `PlacementRules` (`Bank` means a canvas index elsewhere in the unit); WORLDOBJ's list-head overlays are `FirstHead`/`SecondHead` as the next routine names them, and its cursors are `ClassZeroNode`/`ClassOneOrTwoNode`. SCHIRM assigns `crDefault` like every other unit. Comments: GFX's calendar record is no longer called a cursor record; ENDE explains its `+ 4`/`+ 6` bounds offsets; GRAPHICS.PAS's TMetafile note drops a GDI constant that does not exist and says what `Inch = 0` does. Layout: DARSTELL, SOUND, SCHIRM and GELDMENU break or join calls like their siblings.
- Byte-checked: the INFOBOXU read spelling with its local types removed builds identical.
- Declined: ABRECHNE 401 and 617-619 indents (round-14 shape).
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`) with the other editor's files at HEAD; `make check` 522 passed, `make metadata` and `make docs-check` clean in the verify worktree.

## 2026-12-10: full-read review, round-23 names and one constant

- Asked: "continue until no more nitpicks"; round-23 reviewers A to G (every unit read; A, B and G found nothing).
- Change: SCHIRM's startup-timer view field is `Tag` (`TStartupTimerTagView`, `SavedTag`), as START names the same +12 field and as `TComponent.Tag` sits there, and its comment says what is cleared and restored. DATEN's `RepairBuilding` view is `TRepairItemView` (nothing in it concerns a purchase). OBJEKT's whale step writes `MAP.WhaleActorKind` instead of `2`, as the spawn code does. SOUND's Y:X comment is plural for its two calls.
- Tests: `test_recovered_forms.py` expects the `Tag` spelling.
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`) with the other editor's files at HEAD; `make check` 522 passed, `make metadata` and `make docs-check` clean in the verify worktree.

## 2026-12-10: full-read review, round-24 comment, name and joins

- Asked: "continue until no more nitpicks"; round-24 reviewers A to G (every unit read; B, D and F found nothing).
- Change: EREIGN's sprite-metrics size check is named `SpriteMetricsSizeCheck`. SCHIRM's `TMainWindowStateView` comment counts twenty-two streamed fields, since one 4-byte block carries `ScrollCoordinateX` and `ScrollCoordinateY`. SABOTAGE, MIDIPLAY and DATEN join five two-line statements that fit in 127 columns.
- Declined: joins whose sibling calls cannot join (TIMEEVNT, AUKTION, CREDIT; HIGHSCOR 239 precedent); the INFOBOXU alias comment (round-17 alias ruling); BAUEN 1120, which continues inside an open bracket; DATEN 833 list bound (deliberate); ABRECHNE 1830 indent (statement + 4 as at 1155).
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`) with the other editor's files at HEAD; `make check` 522 passed (status test rerun after `make status-measure`), `make metadata` and `make docs-check` clean in the verify worktree.

## 2026-12-10: full-read review, round-25 names, comments and a join

- Asked: "continue until no more nitpicks"; round-25 reviewers A to G (every unit read; D and G found nothing).
- Change: ANIM's `TTileDrawParametersView` names the fields copied into `Draw.Width` and `Draw.OffsetX` as `Width` and `OffsetX` (they were `OffsetX` and `Left`), as the sibling pattern loop fills the same fields from `Width` and `ShiftX`. BAUEN's points pointer types are `PConstructionActorPoints`/`PPConstructionActorPoints`, like their `PConstructionActorWords`/`Bytes`/`Cells` siblings; one call re-wraps. GRAPHICS's four unread frame locals follow the `UnusedFrameBytes`/`UnusedFrameWord` convention, and two of them get the comment their twins carry. START's two pads before `BackgroundBitmap` say they cover `AuxiliaryButton` (278 bytes, as in `TStartWindowStateView`). UBERMENU joins a variant arm that fits in 127 columns.
- Declined: DATEN's header role line (generated by `tools/unit_names.py`); UBERMENU's neighbor-mask road kinds as `FirstRoadTerrainKind + N` (the table reads as kind values).
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`) with the other editor's files at HEAD; `make check` 522 passed, `make metadata` and `make docs-check` clean in the verify worktree.

## 2026-12-10: full-read review, round-26 names and HIGHSCOR language arms

- Asked: "continue until no more nitpicks"; round-26 reviewers A to G (every unit read; B, C and F found nothing).
- Change: HIGHSCOR's `{$IFDEF ENGLISH}` arms that repeat the same code are merged. `LoadHighScoreCaptions` had two identical arms; `SortHighScoreTables` and the `ShowHighScoreWindow` caption draws differ in one literal each, now an inline `{$IFDEF ENGLISH}13{$ELSE}6{$ENDIF}` and `{$IFDEF ENGLISH}214{$ELSE}220{$ENDIF}` as UBERMENU does; the resource routines share their first two `FreeMem`/`GetMem` calls. EREIGN's size check is `PlacementRuleTableSizeCheck`, after the table it checks. MONITOR's `ShowNewsEntry` local is `StructureKind`, as it holds `ReadBoundedStructureTileKind` while `Queue^[Index].Kind` is the news kind. UBERMENU's free routine names its text alias `Texts`, as its four siblings do.
- Tests: `test_native_recovery.py` expects the `StructureKind` spelling.
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`) with the other editor's files at HEAD; `make check` 522 passed (521 before the test update, then the updated test file passed), `make metadata` and `make docs-check` clean in the verify worktree.

## 2026-12-10: full-read review, round-27 names, comments, casts and layout

- Asked: "continue until no more nitpicks"; round-27 reviewers A to G (every unit read; B and F found nothing).
- Change: WORLDOBJ's unread node bytes are named after the field that follows them (`UnreadByteBeforeLookup`, `UnreadByteBeforeNodeX`). AUKTION's four unread record bytes use the `Pad<hex>` spelling instead of `Gap<hex>`. DATEN's `GetTileStatisticsCategory` drops six `Byte(...)` casts of its `Byte` parameter (byte-checked). HIGHSCOR's `InitializeHighScoreWindow` initializes its three buttons once instead of in both language arms. SCHIRM says what 34 and 59 are (the `ButtonImageRow` strip in `MainControlLayoutRows`, `SCHIRM.INC` row 5: top 34, height 25). ANIM's `TAnimationLookupSpan` comment names `SCHLUSS.Data3200`, as its line-35 sibling does. Layout: ABRECHNE breaks a remainder update at `+` like its band twin; AUKTION's two `BitBlt` calls break like 229-230; TIMEEVNT and MIDIPLAY get the blank line after the uses block.
- Declined: one `case` for BACKGROU's `Timer1Timer` language arms (round-16 decision; arms differ beyond one literal); packing ANIM 1194-1202 `or` operands.
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`) with the other editor's files at HEAD; `make check` 522 passed, `make metadata` and `make docs-check` clean in the verify worktree.

## 2026-12-10: full-read review, round-28 casts and a join

- Asked: "continue until no more nitpicks"; round-28 reviewers A to G (every unit read; A, B, D, F and G found nothing, C's one item declined).
- Change: UIBASE's `TBitmapSlider.Draw` drops six `POwnedBitmapReference(...)` casts of `Slider.Images` elements, which already have that type. GELDMENU passes a bare `@Window` at 600 and 892, as the same calls at 570 and 881 do. SCHIRM joins the overview `ShowContextHint` arguments like its finance sibling. All byte-checked.
- Declined: unqualifying DATEN's English `Dialogs.MessageDlg` call (round-16 mixed-qualification ruling); fill-packing UBERMENU `BitBlt` and SCHIRM scrollbar arguments (no house rule requires it).
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`) with the other editor's files at HEAD; `make check` 522 passed, `make metadata` and `make docs-check` clean in the verify worktree.

## 2026-12-10: group-E re-review, round-29 name

- Asked: "continue until no more nitpicks"; round 29 re-read only SCHIRM, UBERMENU, GELDMENU and UIBASE (plus their INCs), the one group with round-28 changes; the other six groups were clean in round 28 and their files are unchanged since.
- Change: SCHIRM's `AnimationsTimerTimer` local over `DATEN.ScheduledEventPhaseBytes` is `FramePhase` (was `FrameTick`): it wraps at 30 and feeds `TriggerPhaseScheduledNodeEvents(FramePhase)`, and STATEIO streams the same bytes as `ScheduledEventPhase`.
- Declined: GELDMENU 787 `120` as `HistorySampleCapacity` (no evidence it is the same quantity); WORLDOBJ's local `SpawnPhaseCount` for SCHIRM's `mod 30` (not in scope there).
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`) with the other editor's files at HEAD; `make check` 522 passed, `make metadata` and `make docs-check` clean in the verify worktree.

## 2026-12-10: group-E re-review, round-30 menu entry fields

- Asked: "continue until no more nitpicks"; round 30 re-read SCHIRM, UBERMENU, GELDMENU and UIBASE (plus their INCs).
- Change: UBERMENU's fee and price buttons write `UnitFee` and `CategoryPrice`, the names `DrawMenuRows` reads for the same offsets (18 and 22) in the same menu modes. The `TMenuEntryView` variant that named those bytes `Fee` and `Price` had no readers left and is removed; the record stays 26 bytes. Byte-checked.
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`) with the other editor's files at HEAD; `make check` 522 passed, `make metadata` and `make docs-check` clean in the verify worktree.

## 2026-12-10: full-read review, round-32 names, casts, joins and indents

- Asked: "continue until no more nitpicks"; round-32 reviewers A to G (every unit read; C found nothing).
- Change: ABRECHNE's scenario-13 local is `CellRegionId`, since `RegionId` inside `with RegionCursor^` names the `TRegionState` field. INFOBOXU's mask aliases are `TInfoBoxGroupButtonFlags`/`TInfoBoxModeGroupFlags` after the tables they cast. BAUMENU's `InitializeBuildMenu` loop is `Mode` (9..20, as `LoadBuildMenuCaptionsAndBounds` names it) and `DrawBuildMenuChoiceList` uses `ChoiceIndex`, as `RemoveBuildMenuChoice` does. GELDMENU drops five `PFinanceHistoryTable(...)` casts of `HistoryGraphs`, which has that type; UBERMENU drops ten `Pointer(...)` casts around `Menu.bild` in `DrawBitmapText` calls, as 431-433 already do. SCHIRM and UIBASE continuation lines after an operator inside an open bracket get the +2. GFX, START, SOUND and DARSTELL join six two-line statements that fit in 127 columns. Casts byte-checked.
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`) with the other editor's files at HEAD; `make check` 522 passed, `make metadata` and `make docs-check` clean in the verify worktree.

## 2026-12-10: full-read review, round-33 names, comments and qualifiers

- Asked: "continue until no more nitpicks"; round-33 reviewers A to G (every unit read; D and E found nothing).
- Change: UEMAP2's local path type is `TOverviewGameDirectoryPath`, as BAUMENU names the same text/data directory pair. EREIGN's 94-byte check is `RenderOptionStorageSizeCheck`, after what it measures. DATEN's toggle field record is `TSessionToggleStorage` (it is passed as `ToggleStorage` to `UIBASE.ToggleBitmapSelection`). ENDE and SABOTAGE drag handlers drop `TControl(Self).`/`Self.` before `Left`, `Top`, `Width` and `Height`, as KOMPASS and the rest of ENDE write them (byte-checked). ANIM breaks a tile-state store at the index comma instead of leaving `255;` alone. SOUND notes that the original sabotage-not-possible test never passes (the loop exits at 6). STATEIO's English `AdditionalEndingMoviesAvailable := True` gets the "kept" comment: dropping it changes `holiday_en.exe` at byte 323.
- Tests: `test_recovered_forms.py` asserts the unqualified ENDE drag clamp.
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`) with the other editor's files at HEAD; `make check` 521 passed before the test update and `test_recovered_forms.py` 39 passed after it; `make metadata` and `make docs-check` clean in the verify worktree.

## 2026-12-10: full-read review, round-34 identity casts, joins and a pad name

- Asked: "continue until no more nitpicks"; round-34 reviewers A to G (every unit read; C, D and F found nothing).
- Change: identity casts dropped where the value already has the target type. UEMAP2: 17 `ShortInt(MapFacing)` (as 1605-1654 already write it), two `Integer(Window.VerticalScrollValue)` (as the horizontal twin), and ten `TBitmap`/`Graphics.TBitmap` wrappers around `TBitmap` fields. START: 162 `Pointer(StartImage)` arguments to `ClearSelection(C: Pointer)` and one `TBitmap(Window.BackgroundBitmap)`. SCHIRM: `Pointer(...)` around form images passed to `Pointer` parameters (layout rows, `DrawBitmapText`, `Enable`, mouse handlers). UBERMENU: twelve `Pointer(bild)`. GELDMENU: `GetCursorPos` takes the `TPoint` drag fields directly, and the then-unused unit-level `PPoint` type is removed. ANIM joins two tile-match conditions that fit in 127 columns. INFOBOXU's leading `TInfoBoxState` pad is `Pad0`, after its start offset like `Pad22` and `Pad1AB`. All byte-checked.
- Declined: SCHIRM 1189/1196 `with TControl(Pointer(...))` (changes the `with` target type); GELDMENU `PFinanceCaptionControlView` vs `UIBASE.PBitmapControlCallView`.
- Tests: `test_recovered_forms.py` asserts the uncast SCHIRM arguments.
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`) with the other editor's files at HEAD; `make check` 522 passed, `make metadata` and `make docs-check` clean in the verify worktree.

## 2026-12-10: full-read review, round-35 identity casts and parameter names

- Asked: "continue until no more nitpicks"; round-35 reviewers A to G (every unit read; G found nothing, C's one item declined).
- Change: more identity casts dropped, each checked against the declared type. DATMENU: 40 `TImage(Dateimenuebild)` (the field is `TImage`) and 9 `Pointer(...Dateimenuebild)` to `Pointer` parameters. START: 36 `PShortString(@MAP.Start*)^` around `string` globals. ANIM: two `Byte(TileKind)` of a `Byte` parameter, 16 `Integer(Tile? - MAP.ViewportOrigin?Signed)` of Integer differences, four outer `Integer(...)` around Integer sums; one facing arm then joins. GELDMENU: `Byte(Count)`/`Byte(First)` of `Byte` fields. WORLDOBJ passes the finance window as `@GELDMENU.PFinanceWindowStateView(MAP.FinanceMenuFormPtr)^` and the overview form as `@PByte(MAP.OverviewMapFormPtr)^`, as its sibling calls and the other units do. BAUMENU names the untyped menu parameter `Menu` and the typed one `Obj`, as its other routines do. All byte-checked.
- Declined: splitting DATEN's one-line `for ... do stmt` loops (no house rule).
- Tests: `test_baumenu_choices.py` expects `var Menu`.
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`) with the other editor's files at HEAD; `make check` 522 passed, `make metadata` and `make docs-check` clean in the verify worktree.

## 2026-12-10: full-read review, round-36 names, casts and shared language text

- Asked: "continue until no more nitpicks"; round-36 reviewers A to G (every unit read; none clean).
- Change: names. SCHLUSS region loops use `TileY` (was `MapY`), as every other `TileRegionIdHalfMap^` index does. INFOBOXU's info-box bytes at 421 and 433 are `DistanceLookupValue`/`ValueRatioScore` (and `Info*` on the form), as `TInfoBoxDescriptor` and WORLDOBJ name them. SCHIRM's finance hint rects are `ItemBounds`, the GELDMENU field at the same offset. MONITOR's footprint point is `FootprintTile` and WORLDOBJ's demolition target is `TargetPoint` (both were `Pos`, hiding `System.Pos`). ABRECHNE's origin-actor alias over the list cursor is `Node`, as its `FirstChildAccountingCursor` siblings name it.
- Change: casts and spellings. BAUEN 107/120 use the `PP...(@...)^^` spelling the rest of the file uses. UEMAP2 1586, START (64 `Pointer(TStartform(MAP.StartFormPtr).Bild)`) and UBERMENU `ScrollBar.Draw` drop `Pointer(...)` around images passed to `Pointer` parameters. MONITOR drops `TControl(...)` around `Hauptbild.Refresh`. AUKTION compares `GetTickCount` without `LongInt(...)`. All byte-checked.
- Change: layout. DATMENU's `RestoreFileMenuButton` and `DrawFileMenuCaptions` keep only the differing lines inside `{$IFDEF ENGLISH}`; `IsValidSaveFileBaseName` drops a doubled pair of parentheses. ANIM joins two facing arms like arm 0.
- Declined: EREIGN's `PreviewActorCount` alias (round-17 alias ruling); DATMENU `DrawPressedFileMenuButton` partial merge (three IFDEF blocks); INFOBOXU `InfoUnreadAfterMoney` (a byte array, not a `UnitValue`).
- Tests: `test_native_recovery.py` expects `@FootprintTile`; `test_recovered_forms.py` reads the English and German builds of the DATMENU caption routines by resolving each `{$IFDEF}`.
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`) with the other editor's files at HEAD; `make check` 522 passed, `make metadata` and `make docs-check` clean in the verify worktree.

## 2026-12-10: full-read review, round-37 names, casts and orphaned types

- Asked: "continue until no more nitpicks"; round-37 reviewers A to G (every unit read; B clean, the rest not).
- Change: names. ANIM `UpdateRoadTrafficSpriteOffsets` calls its local `TerrainKind` (was `Terrain`, which `DrawSceneSprite` uses for sprite tables), as UBERMENU names the same `ReadBoundedTerrainBaseKind` result. MONITOR's control hit rectangles are `TSharedMonitorControlBounds.Regions` (was `Rows`): `IsMonitorControlHit` indexes them by the `Region` number its callers pass.
- Change: casts and types. BAUEN 930/1533 read and clear `RouteStartDirections` through one pointer cast; the now-unused `PActorByteTableSlot` and `PPConstructionActorBytes` are removed. DARSTELL casts the `Pointer` fields `MAP.SharedBitmapSlots.*` straight to `TBitmap` and drops the unused `PBitmapReference`. All byte-checked.
- Change: constants. GELDMENU sizes the `CloseLabelBank` allocation with `SizeOf(TFinanceCloseLabelView)` (256, as `SizeOf(string)` was), matching its sibling allocations. AUKTION's `SabotageRowToItem` bound is `SabotageActionCount - 1` (8, as before).
- Tests: `test_native_recovery.py` expects `Bounds.Regions[...]` and the `Regions` field.
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`) with the other editor's files at HEAD; `make check` 522 passed, `make metadata` and `make docs-check` clean in the verify worktree.

## 2026-12-10: full-read review, round-38 aliases, casts and names

- Asked: "continue until no more nitpicks"; round-38 reviewers A to G (every unit read; B, C, F and G clean).
- Change: aliases. GELDMENU casts `MAP.GameCalendar` with `GFX.PCalendarTextView`, as SCHIRM, DATEN and MONITOR do, and drops its local `TFinanceCalendar`/`PFinanceCalendar`. ABRECHNE `HasPlayerWonScenario` uses GELDMENU's `PFinanceWindowStateView`, as the unit does at 100, and drops its local `PScenarioFinanceHistoryView`.
- Change: casts. ANIM casts the `Pointer` field `MAP.SharedBitmapSlots.SceneBackgroundBitmap` straight to `Graphics.TBitmap`, as GAMELOAD and GFX do, and drops the unused `PBackgroundBitmapSlot`. EREIGN's four `IsPackedPositionVisible` tests pass `Position.Value`, the `TEventPoint` variant over the same bytes that the unit uses elsewhere, instead of `MAP.PLongIntValue(@...Position.X)^`; each now fits one line. All byte-checked.
- Change: names. MONITOR `PlayMonitorVideo` saves into `SavedTimerEnabled`/`SavedMainEnabled` (were `SavedTimer`/`SavedEnabled`).
- Declined: ENDE `@Window^` arguments to `Pointer` parameters; passing `Window` changed `holiday.exe` at byte 355.
- Tests: `test_native_recovery.py` expects the MONITOR names; the `test_g10.py` completion probe declares `PFinanceWindowStateView` beside its stub `TFinanceWindowStateView`.
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`) with the other editor's files at HEAD; `make check` 522 passed, `make metadata` and `make docs-check` clean in the verify worktree.

## 2026-12-10: full-read review, round-39 identity casts and shared aliases

- Asked: "continue until no more nitpicks"; round-39 reviewers A to G (every unit read; B, D and E clean).
- Change: identity casts. ANIM, ABRECHNE and SCHIRM drop `Word(...)` around `Random(...)` (16 sites; `System.Random` already returns `Word`). ENDE casts the `Pointer` globals `MAP.EndMenuResources.*BitmapPtr` straight to `Graphics.TBitmap` and passes `@Byte(MAP.EndingFormPtr^)`, as GAMELOAD does, dropping `PEndMenuBitmapSlot` and `PEndingFormSlot`. BACKGROU reads the `string[144]` globals `MAP.UpgradeDirectoryPath` and `MAP.PendingGeneratedMapFileName` directly and drops `TSessionPath`/`PSessionPath`. BAUEN passes each coordinate-queue routine the queue view type its parameter takes, as at 120 and 669, instead of the other view cast back. All byte-checked.
- Change: aliases. BACKGROU uses `START.PStartWindowStateView` and `UIBASE.TOptionWords` (drops `TSessionStartInit`, `PSessionStartInit`, `TSessionOptionWords`). TIMEEVNT and its German twin in DATEN use `MAP.PLongIntValue` (drop `PPackedPosition`). INFOBOXU names its `TInfoBoxCategoryTable` aliases `PInfoBoxCategoryNames` and its row-mask alias `PInfoBoxRowMasks` in every routine, and its action view field takes `PInfoBoxBuildingView` (drops `PInfoBoxActionNode`).
- Change: names. SOUND's packed map position overlay is `TPackedMapPointWords` (was `TPlacementLowHighWordPair`; no placement node is involved).
- Declined: INFOBOXU's footer `PInfoFooterRules` keeps its name (the shared name puts line 402 at 128 columns).
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`) with the other editor's files at HEAD; `make check` 522 passed, `make metadata` and `make docs-check` clean in the verify worktree.

## 2026-12-10: full-read review, round-40 sweep of duplicate aliases and image casts

- Asked: "continue until no more nitpicks"; round-40 reviewers A to G (every unit read; none clean). The round-39 sweep rule ("local aliases that duplicate an exported type") turned up more cases in every group, so this round closes the class across the tree.
- Change: directory strings. Reads of the `string[144]` globals (`MAP.UpgradeDirectoryPath`, `MAP.MapScenarioSoundPaths.*Directory`, `MAP.SpeechDirectoryPaths[0]`) drop their `P...(@X)^` casts in WAVEFX, SOUND, HIGHSCOR, COMMONTX, SCHLUSS, ENDE, LADEN and STATEIO 332. Reads of the `Char`-array `MAP.TextFilesDirectory` in SCHLUSS, SESSION, DATEN, INFOBOXU and GELDMENU cast with the RTL `PString` (all use SysUtils) instead of local `^string`/`^string[144]` types; MONITOR drops its local `PShortString` for the exported one. UEMAP2, BAUMENU and DARSTELL use `MAP.GameDataDirectory`/`MAP.BitmapDirectory` instead of their own `absolute` overlays. WORLDOBJ, ENDE and COMMONTX keep local `^string` types for `Char`-array or pointer reads: they do not use SysUtils, and `GFX.PShortString` is not exported (declared after `implementation`).
- Change: other aliases. GFX and DATEN overlay packed positions with `TSignedMapPoint`/`TMapPoint` instead of local `TPackedMapPointView`s; DATEN uses `GFX.TSignedMapPoint`, `GFX.PPlacementTileRuleTable` and `SCHLUSS.PPlacementNode` directly. ABRECHNE and WORLDOBJ use `PByteValue` instead of local `^Byte` types, and ABRECHNE drops its same-name `TAccountingBoundStorageView` alias. UEMAP2 and SESSION use `GFX.PPointerSlot`, SESSION `MAP.PByteValue`. DARSTELL drops eleven aliases of its own or MAP's types. SCHIRM and ENDE use `WinTypes.PPoint` for the drag points.
- Change: casts. `Pointer(...)` around form images passed to `Pointer` parameters is gone from HIGHSCOR, KOMPASS, LADEN, INFOBOXU, CREDIT, WASNUN, BAUMENU, MONITOR and HELP (280 sites). ENDE frees its bitmaps through `TObject(...)`. GAMELOAD and GFX pass `MAP.FinanceMenuFormPtr^` instead of a `PByteValue(PPointerSlot(@...)^)^` round trip. OBJEKT drops an outer `Word(...)` around a `Word * Word` product. All byte-checked.
- Declined: START's five identical slider view records (each names its slider); GFX `TMultiTileFootprintTable` (exported, used by MONITOR); BAUEN `InitializeBuildState` `PConstructionRules` (matches the unit's other routines); UEMAP2/BAUMENU `Char`-array text overlays; GELDMENU `SelectFinanceItemImage` `Pointer(...)` arms (symmetric with non-image arms).
- Tests: `test_recovered_forms.py` expects `PPoint`, `TObject(...).Free` and the direct `MAP.UpgradeDirectoryPath` read; `test_overview_interpolation.py` stubs `GFX.PPointerSlot`; the `test_g10.py` accounting and renderer probes declare `PByteValue` and take MAP's `PGroundFrameEntries`.
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`) with the other editor's files at HEAD; `make check` 522 passed, `make metadata` and `make docs-check` clean in the verify worktree.

## 2026-12-10: full-read review, round-41 remaining duplicate aliases

- Asked: "continue until no more nitpicks"; round-41 reviewers A to G (every unit read; B and F clean). The findings are leftovers of the round-40 sweep.
- Change: ABRECHNE and ANIM read `MAP.GameDataDirectory` instead of their own `absolute GameDataPathHead` overlays; no such overlay remains in the tree. ANIM, BAUMENU and UEMAP2 read `CurrencyTextPtr`/`HeadingCaption` through SysUtils `PString` instead of local `^string` types. ANIM and EREIGN overlay X/Y pairs with `GFX.TSignedMapPoint`. ANIM casts with `MAP.PGroundFrameEntries` and its sprite views use DARSTELL's pointer types directly. ABRECHNE uses `SCHLUSS.PPlacementNode` and `GFX.PFootprintViews` in `ExpirePendingPlacements`. DATEN uses `SCHIRM.POverviewRefreshTargetView` and `START.PStartWindowStateView`. ENDE uses `PByteValue` and INFOBOXU's `PIntegerValue` instead of local `^Byte`/`^Integer` types.
- Change: casts and layout. BAUMENU 624 passes `Obj.MenuImage` and KOMPASS 114 the compass image without `Pointer(...)`. SCHIRM joins the two drag-offset statements, which fit since round 40's `PPoint`. All byte-checked.
- Declined: ABRECHNE's unit-level `PAccountingKinds`/`PAccountingBoard` (part of the 34-41 alias family the accounting probes in `test_g10.py` build on); EREIGN `TMapPointStorage`; DATEN `PSessionMainState`/`PSessionMoneyState`; BAUEN `PConstructionCosts`.
- Tests: the `test_g10.py` accounting text-loader probe reads `GameDataDirectory` unqualified.
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`) with the other editor's files at HEAD; `make check` 522 passed, `make metadata` and `make docs-check` clean in the verify worktree.

## 2026-12-10: full-read review, round-42 wave divisors and file-list buttons

- Asked: "continue until no more nitpicks"; round-42 reviewers A to G (every unit read; A, B, C, E and G clean).
- Change: WORLDOBJ reads and writes the sine-wave divisors through `MAP.ActorLedgerAndWave.PrimaryWaveDivisor`/`SecondaryWaveDivisor`, as its save code does, and drops its own `TSineDivisorView` overlay of the same storage. DATMENU calls `HandleMouseDown`/`HandleMouseUp` on its `TBitmapButton` fields directly instead of through `UIBASE.PBitmapButton(@...)^`, as its `Enable` calls already do. Both byte-checked.
- Declined: START `PBitmapButton(@ScenarioModeButton)^` and DATMENU `PBitmapList(@FileListState)^`/`(@Window.Scroll)^` (the fields have other types); WORLDOBJ zero-based ledger views and local `Balances`; ABRECHNE `@PCalendarFieldsView(GameCalendar)^` arguments (compile-sensitive, like ENDE's `@Window^`).
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`) with the other editor's files at HEAD; `make check` 522 passed, `make metadata` and `make docs-check` clean in the verify worktree.

## 2026-12-10: full-read review, round-43 pointer-slot casts and hint-kind field

- Asked: "continue until no more nitpicks"; round-43 reviewers A to G (every unit read; B, D and E clean).
- Change: ABRECHNE `RunAccountingPhase` reads `MAP.TimedEventTablePtr^` like every other unit and drops its local `TimedEvents` overlay of the same storage. BAUEN `WriteBuildState`/`ReadBuildState` dereference the `Pointer` fields of `MAP.AIConstruction` and `MAP.AIQueues.BuildingChoiceBuckets` directly instead of through `PPointerSlot(@...)^^` (18 lines), as `InitializeBuildState` does. Both byte-checked.
- Change: names and layout. `TImageBitmapFormView.Flag` (DATVIEWS and its German twin in DATMENU) is `HintKind`, the `THelpform` field at the same offset. DATMENU joins the two-operand `HandleMouseUp` condition, which fits since round 42.
- Declined: GELDMENU `GFX.PPointerSlot(@MAP.MenuWindowOffset)^^` (the global is a `Word`); BAUMENU `PBuildPreviewDefinitions`; MONITOR unused interface `PWordValue`/`PPointerSlot`.
- Tests: the `test_g10.py` accounting-phase probe declares `TimedEventTablePtr` over its `TimedEventTableStorage`.
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`) with the other editor's files at HEAD; `make check` 522 passed, `make metadata` and `make docs-check` clean in the verify worktree.

## 2026-12-10: full-read review, round 44 (all seven reviewers clean) and main-form casts

- Asked: "continue until no more nitpicks"; round-44 reviewers A to G read every unit and all seven reported no actionable findings.
- Change: reviewer D noted that BAUMENU casts `@MAP.MainScreenFormPtr^` where MONITOR casts the `Pointer` global itself. BAUMENU, KOMPASS and UEMAP2 (five type casts) now write `THauptschirm(MAP.MainScreenFormPtr)`/`TControl(MAP.MainScreenFormPtr)`. Byte-checked.
- Declined: the `@MAP.MainScreenFormPtr^`/`@MAP.InfoBoxFormPtr^` call arguments in UEMAP2, DATEN, AUKTION and TIMEEVNT (argument forms are compile-sensitive, like ENDE's `@Window^`).
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`) with the other editor's files at HEAD; `make check` 522 passed, `make metadata` and `make docs-check` clean in the verify worktree.

## 2026-12-10: full-read review, round-45 form-pointer casts and line joins

- Asked: "continue until no more nitpicks"; round-45 reviewers A to G (every unit read after 59bcdd47; A, C, D and F clean).
- Change: GELDMENU casts `MAP.FinanceMenuFormPtr` and `MAP.MainScreenFormPtr` directly (`TControl(...)`, `THauptschirm(...)`, five lines) instead of through `@GFX.PByteValue(...)^`, as round 44 did elsewhere. GFX and GAMELOAD do the same for `POverviewWindowView(MAP.OverviewMapFormPtr)^`. All byte-checked.
- Change: layout. START drops a comment that restates the four method signatures beside it. HELP `ShowContextHint` and WASNUN `DrawProgressWindow` join their `DrawBitmapText` calls (119 and 127 columns).
- Declined: GFX and GAMELOAD `TForm(@PByteValue(MAP.InfoBoxFormPtr)^)` (the direct `TForm(MAP.InfoBoxFormPtr)` changes `holiday.exe`); the `@GFX.PByteValue(...)^` call arguments in GELDMENU and SCHIRM (compile-sensitive).
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`) with the other editor's files at HEAD; `make check` 522 passed, `make metadata` and `make docs-check` clean in the verify worktree.

## 2026-12-10: full-read review, round-46 qualifiers, casts and form-view comments

- Asked: "continue until no more nitpicks"; round-46 reviewers A to G (every unit read at 64585b3e; A, F and G clean).
- Change: UEMAP2 (3 casts) and START (29 field declarations) write `TBitmap` without the `Graphics.` qualifier, as both files already do elsewhere; neither unit's scope has WinTypes' `TBitmap`. SCHLUSS passes `@Board0`..`@Board3` to `ClearRegionStatistics` without the `PRegionStatistics` cast, as WORLDOBJ does. All byte-checked.
- Change: SCHIRM and DATEN refresh the overview map through `TUebersichtsmap2(MAP.OverviewMapFormPtr).MapBild` (published, +0x18c) and SCHIRM drops the `TOverviewRefreshTargetView`/`TOverviewRefreshTarget` overlays this orphaned. Byte-checked.
- Change: comments. SCHIRM names `ENDE.TEndeform` as the object behind `MAP.EndFormPtr` (private `QuitInProgress` at +0x180, after `EndeImage` at +0x17c, the TForm field end per GELDMENU's 380-byte pad). BAUMENU describes `TBuildMenuState` as a view of the whole `TBaumenue` instance (380 + 4 + 127 bytes, matching `PrivateStateStorage`).
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`) with the other editor's files at HEAD; `make check` 522 passed, `make metadata` and `make docs-check` clean in the verify worktree.

## 2026-12-10: full-read review, round-47 indents and qualifier

- Asked: "continue until no more nitpicks"; round-47 reviewers A to G (every unit read at 9b041e93; A, C, D, E and F clean).
- Change: UEMAP2 indents the four scroll-thumb continuation lines (1017, 1032, 1223, 1239) by 6, one open bracket deep, as SCHIRM's identical thumb arithmetic does. DUMMY declares `CloseBitmap: TBitmap` without the `Graphics.` qualifier, as its `TBitmap.Create` call does (no WinTypes in scope). Byte-checked.
- Declined: CREDIT, LADEN, KOMPASS and INFOBOXU interface `Graphics.TBitmap` (their implementations see WinTypes and use the qualified name throughout); SCHIRM 1330-1332 split arm; START 565 blank line.
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`) with the other editor's files at HEAD; `make check` 522 passed, `make metadata` and `make docs-check` clean in the verify worktree.

## 2026-12-10: full-read review, round-48 cursor locals and TRect

- Asked: "continue until no more nitpicks"; round-48 reviewers A to G (every unit read at 1f956ab9; all but E clean).
- Change: the `TPoint` locals filled by `GetCursorPos` are `CursorPos` (as in BAUMENU's `TBaumenue` handler) instead of `Cursor`, which in the `THauptschirm` and `TUebersichtsmap2` methods hid the form's `Cursor` property (SCHIRM `HauptbildMouseDown` also sets `Hauptbild.Cursor`). Six routines in SCHIRM, UEMAP2 and BAUMENU; SCHIRM's button-strip test wraps after its second `and` to stay within 127 columns. SCHIRM `TTimerRects` uses `WinTypes.TRect` instead of its local `TTimerRect` copy. Byte-checked.
- Tests: `test_recovered_forms.py` cursor-compass wrapper assertions use `CursorPos`.
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`) with the other editor's files at HEAD; `make check` 522 passed, `make metadata` and `make docs-check` clean in the verify worktree.

## 2026-12-10: full-read review, round-49 economy view name and kept restores

- Asked: "continue until no more nitpicks"; round-49 reviewers A to G (every unit read at b47a9f32; C, D, E, F and G clean).
- Change: ABRECHNE's overlay of `MAP.EconomyModelStorage` is `EconomyModel: TEconomyDecayView` instead of `Financial: TAccountingFinancial`; its one field is `DecayProbabilities` at offset 24, as in `MAP.TEconomyModelStateView`. The local view stays because it indexes category 3, past MAP's `[0..2]` bound. Byte-checked.
- Change: UEMAP2 `MapBildMouseDown`/`MapBildMouseMove` mark their X/Y restores with a `kept:` comment. Evidence: deleting the pair in `MapBildMouseDown` makes `holiday.exe` differ at byte 507.
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`) with the other editor's files at HEAD; `make check` 522 passed, `make metadata` and `make docs-check` clean in the verify worktree.

## 2026-12-10: full-read review, round-50 DATMENU Self casts

- Asked: "continue until no more nitpicks"; round-50 reviewers A to G (every unit read at 23c2b639; all but F clean).
- Change: DATMENU casts `Self` directly (`@PByteValue(Self)^`, `PFileMenuControlView(Self)^`, 40 sites) instead of through `Pointer(Self)`, as ENDE, PAUSE and DATMENU's own 1074/1084 already do. Byte-checked.
- Tests: `test_recovered_forms.py` English file-menu assertions use the direct cast.
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`) with the other editor's files at HEAD; `make check` 522 passed, `make metadata` and `make docs-check` clean in the verify worktree.

## 2026-12-10: full-read review, round-51 EREIGN condition indent

- Asked: "continue until no more nitpicks"; round-51 reviewers A to G (every unit read at 324f1ed5; all but A clean).
- Change: EREIGN's sand-neighbour test (948-950) continues at +4 inside the open `((`, as the other `if ((... or` breaks in UBERMENU, UEMAP2 and EREIGN 1174-1175 do. Whitespace only; byte-checked.
- Declined: GFX 1294/1308, EREIGN 519 and ANIM 1114 `X := (... -` continuations at +2; UEMAP2 470 missing `Integer(...)`; GAMELOAD/GFX `Pointer(Graphics.TBitmap.Create)` (round 35 pattern).
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`) with the other editor's files at HEAD; `make check` 522 passed, `make metadata` and `make docs-check` clean in the verify worktree.

## 2026-12-10: full-read review, round-52 unused parameter name

- Asked: "continue until no more nitpicks"; round-52 reviewers A to G (every unit read at a53c63a8; all but G clean).
- Change: INFOBOXU `InitializeInfoBoxEntryBitmaps` names its unread `Pointer` parameter `UnusedWindow`, as HIGHSCOR and UEMAP2 do for the same case (interface and implementation headers). Byte-checked.
- Declined: renaming `InitializeInfoBoxEntryBitmaps` itself ("Entry" matches `DrawInfoGroup`); merging INFOBOXU's identical case arms 5 and 6 (jump-table layout).
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`) with the other editor's files at HEAD; `make check` 522 passed, `make metadata` and `make docs-check` clean in the verify worktree.

## 2026-12-10: full-read review, round-53 UnusedWindow parameters and operand join

- Asked: "continue until no more nitpicks"; round-53 reviewers A to G (every unit read at 5bde785c; all but E and G clean).
- Change: SCHIRM's six routines that never read their window parameter (`RedrawMainMap`, `ShowInfoBoxAtCursor`, `HideMainInfoBox`, `IslandInfoButtonHook`, `GlobalInfoButtonHook`, `DrawMainWindowHeading`) name it `UnusedWindow`, as round 52 did in INFOBOXU (interface and implementation headers). A scan of every implementation header with a `Window` parameter found no others. Byte-checked.
- Change: INFOBOXU joins the bridge-span operand at 741-742 (125 columns) to match the road operand on 740. Byte-checked.
- Tests: `test_recovered_forms.py` looks up `ShowInfoBoxAtCursor` and `DrawMainWindowHeading` by their new headers.
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`) with the other editor's files at HEAD; `make check` 522 passed, `make metadata` and `make docs-check` clean in the verify worktree.

## 2026-12-10: full-read review, round-54 local names

- Asked: "continue until no more nitpicks"; round-54 reviewers A to G (every unit read at 8cec388a; all but A and F clean).
- Change: ANIM `ClearTileActorsAndSpawnDemolition` names its `NormalizeMapPoint` result `Origin` (was `Spot`), as 35 of the tree's 51 such outputs are named. SOUND `BeginOilSpill` names its overlay of `MAP.OilSpillCenterX` `SpillCenter` (was `LastCoord`); `FinishOilSpill` reads the same storage as the spill centre. Byte-checked.
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`) with the other editor's files at HEAD; `make check` 522 passed, `make metadata` clean in the verify worktree.

## 2026-12-10: full-read review, round-55 DATEN var block

- Asked: "continue until no more nitpicks"; round-55 reviewers A to G (every unit read at 0af9df0e; all but C clean).
- Change: DATEN `ReturnToStartMenu` declares `WindowIndex` once and puts only the two English-only locals inside `{$IFDEF ENGLISH}`, as HIGHSCOR 521/570 do, instead of repeating the whole `var` block per language. Each edition keeps the same locals in the same order. Byte-checked.
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`) with the other editor's files at HEAD; `make check` 522 passed, `make metadata` and `make docs-check` clean in the verify worktree.

## 2026-12-10: full-read review, round-56 render variant field

- Asked: "continue until no more nitpicks"; round-56 reviewers A to G (every unit read at fd538d4e; all but F clean).
- Change: DARSTELL `RenderMapColumns`'s local `TMapColumnRenderState` field over `MAP.RenderTileVariant` is `Variant` (was `Phase`); it is loaded only from `TileVisualVariantMap`, and the record's other fields already follow their MAP globals' names. Byte-checked.
- Declined: DARSTELL `ViewX`/`ViewY` overlays next to MAP's `ViewportOrigin*Signed`; ANIM local `TMapImageWindowView` vs `TAnimationMapWindowView`; ABRECHNE 918-919 split case `else`; UBERMENU 1052 extra parentheses.
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`) with the other editor's files at HEAD; `make check` 522 passed, `make metadata` and `make docs-check` clean in the verify worktree.

## 2026-12-10: open items after round 57 (mask/source names, sound aliases)

- Asked: "Fix all left open ones. As long as game still compiles byte identical"; round 57 had all seven reviewers clean at 41341503, leaving the items that needed MAP.PAS.
- Change: mask and source field names now follow the raster op. In MAP `TSpriteRenderStateView` (`MaskX`/`MaskY` and `SourceX`/`SourceY`, `ClipMask*` and `ClipSource*`), `TSpriteBackgroundScratchView.ClipMask*` (now `ClipSource*`), and ANIM `TAnimationSpriteMetrics` and `TTileDrawParametersView`, the names were swapped: the SRCAND blit (ANIM.PAS `DrawSceneSprite`) read `Source*` and the SRCINVERT blit read `Mask*`, while the pattern loop filled `Source*` from `AndX`/`AndY` and DARSTELL's `ImageX`/`ImageY` went into `ClipMask*`. Every use in ANIM is renamed with the declarations.
- Change: MAP names sound effects 43 and 44 `SoundEffect3Alias` and `SoundEffect2Alias`; `PlaySoundEffect` in SOUND and WAVEFX remaps them to 3 and 2 before any table index, so they never pass `SoundEffectCount = 42`. ANIM's two calls use the names. `tools/test_recovered_forms.py` asserts the named arms and the constant values.
- Change: MAP's `TAdvertisingCaptions`/`TRenovationCaptions` spell `string[20]` like the rest of the tree.
- Checked, no change: every HIGHSCOR `Category*Toggle.Activate` clears all toggles but its own (the form has no Category7 toggle). GFX's `TCalendarState` comment ("eight data bytes followed by its constructor VMT word") holds: a compile-time probe gives `SizeOf(TCalendarState) = 10`.
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`) after each change; `make check` 522 passed, `make metadata` and `make docs-check` clean in the verify worktree. MAP.PAS hunks are staged on their own; the other editor's uncommitted MAP.PAS and OPTIONEN.PAS edits stay unstaged.

## 2026-12-10: MAP.PAS readability review, round 58

- Asked: "Do the maps stuff too as long as byte identical binary"; round-58 reviewers M and N read MAP.PAS (committed copy at 66e40814), which earlier rounds skipped.
- Change: the four size assertions `PointerInputStateSize`, `AIConstructionViewSize`, `AIQueueViewSize`, `InfoBoxTablePointersSize` are `*SizeCheck` like every other `1 div Ord(SizeOf(...) = N)` constant (referenced nowhere else).
- Change: layout. The `LowerTerrain` restore loop headers join (as at the raise routines); `UpdateAllTerrainSlopes`'s `while` continuations take the bracket-depth indent; `ChooseRiverSourceCandidate`'s then/else bodies go on their own lines; the palm variant assignment breaks after `+` instead of inside `Random(`.
- Change: the flood-fill comment names every outer local its nested routines reach (`TileX`, `TileY`, `ResumeStep` too); `SetCell(StartTileX, StartTileY)` drops identity `Byte` casts; `HasAdjacentRiverTile` indexes `TerrainBaseKindMap^[a, b]` like every other use.
- Kept, commented: the two `if SlopeKind > LastSupportedSlopeKind` statements store `SlopeKind` in both branches; merging them makes holiday.exe differ at byte 499, so each gets a `kept:` comment.
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`) in the verify worktree and in the main checkout with the uncommitted MAP.PAS/OPTIONEN.PAS edits present; `make check` 522 passed, `make metadata` and `make docs-check` clean. Only the reviewed hunks are committed; the uncommitted `EditRadius` work in MAP.PAS gets the same loop-header join in the working copy.

## 2026-12-10: MAP.PAS review, round 59

- Asked: "Do the maps stuff too as long as byte identical binary"; round-59 reviewers M and N re-read MAP.PAS at 2c0e2d32.
- Change (abbc65d0): MAP's `GraphicsPathSpan` is `BitmapPathSpan`: it spans exactly `BitmapPathHead` (4 bytes) and `BitmapPathTail` (244), as `GameDataPathSpan` is named after `GameDataPathHead`. Layout: `RefreshTerrainTile` breaks at `+` instead of inside `TerrainBaseKindMap^[X, Y]`; `UpdateAllTerrainSlopes` puts `(SlopeKind <= LastSupportedSlopeKind)` on its own line like its twin in `UpdateTerrainSlopesInRect`.
- Change (follow-up): abbc65d0 left out the `rebrew-data.toml` half of the rename (the file is read-only to plain copies); the `BitmapDirectory` (MAIN 0x00224f98) backing is now `BitmapPathSpan`, set with `uv run rebrew data set --backing`.
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`); `make check` 522 passed, `make metadata` and `make docs-check` clean in the verify worktree with both halves applied. Only reviewed hunks are committed from MAP.PAS.

## 2026-12-10: MAP.PAS review, round 60

- Asked: "Do the maps stuff too as long as byte identical binary"; round-60 reviewers M (clean) and N re-read MAP.PAS at 11869c55.
- Change: the palm variant continuation in `InitializeMapStructures` sits at column 18 (was 20, set in round 58): statement 12, two open brackets, plus 2 for the operator break, the same count its next line (16) already uses.
- Declined: `ChooseRiverSourceCandidate`'s `AttemptCount > SourceSearchLimit` can never hold after the `>=` loop exit, but changing it changes code.
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`); `make check` 522 passed, `make metadata` and `make docs-check` clean in the verify worktree.

## 2026-12-10: MAP.PAS review, round 61

- Asked: "Do the maps stuff too as long as byte identical binary"; round-61 reviewers M and N re-read MAP.PAS at 52944179.
- Change (0a950011): `RaiseTerrainVertexWithCost`'s bounds test joins onto one line (127 columns); the blank line between the flood fill's last nested routine and its body goes, as in every other routine.
- Change (follow-up): BAUEN's `IsValidActorBuildSite` had the same blank line after both nested routines and loses it; `status.json` and this entry, which 0a950011 left out.
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`); `make check` 522 passed, `make metadata` and `make docs-check` clean in the verify worktree.

## 2026-12-10: MAP.PAS review, round 62

- Asked: "Do the maps stuff too as long as byte identical binary"; round-62 reviewers M and N (N clean) re-read MAP.PAS at e3524e28.
- Change: no blank line between a top-level routine's last nested routine and its body `begin`. MAP's `RaiseHeightWithinBounds` and `LowerHeightAboveZero` and BAUEN's three top-level routines were the only five in the tree with one (`rg -cU '^  end;\n\nbegin' src/main/*.PAS`); MAP already had ten without.
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`); `make check` 522 passed, `make metadata` and `make docs-check` clean in the verify worktree.

## 2026-12-10: MAP.PAS review, round 63

- Asked: "Do the maps stuff too as long as byte identical binary"; round-63 reviewers M and N re-read MAP.PAS (and the relaid BAUEN lines) at 8230375c.
- Change: MAP's `{ ADDRESS: MAIN 0x0022737a }` uses lowercase hex like every other ADDRESS comment and `rebrew-data.toml`. `GenerateClosedPathTerrain`'s two `Random(... -` breaks and the `RaiseRandomTerrainPolygon` call take the +2 for an operator break inside an argument list, which the round-9 sweep had left out of MAP.PAS.
- Change: BAUEN's three nested routines no longer follow a blank line after the `var` locals, as everywhere else in the tree.
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`); `make check` 522 passed, `make metadata` and `make docs-check` clean in the verify worktree.

## 2026-12-10: MAP.PAS review, round 64

- Asked: "Do the maps stuff too as long as byte identical binary"; round-64 reviewers M (clean) and N re-read MAP.PAS and the relaid BAUEN lines at 373c33fd.
- Change: BAUEN's `IsValidActorBuildSite` header is followed directly by its first nested routine's ADDRESS comment; it was the only nested-routine header in `src/` followed by a blank line.
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`); `make check` 522 passed, `make metadata` and `make docs-check` clean in the verify worktree.

## 2026-12-10: MAP.PAS logic quirks documented

- Asked: "fix it", after the round-65 report named two logic quirks that a code change cannot fix without changing the EXE.
- Change: comments only. `ChooseRiverSourceCandidate`'s `AttemptCount > SourceSearchLimit` test never passes (the `repeat` exits at `>=`), so a failed search returns True with the last random cell. `LevelVertexToHeightWithCost` leaves `EditResult` unset for border and out-of-map vertices; its six callers in `TryLevelTerrainEdge` discard the result (MAP.PAS, `rg -n LevelVertexToHeightWithCost src`).
- Note: the MAP.PAS staging seen in rounds 59 and 61 came from those commands' own shape: a heredoc ended the `&&` chain, so the `git add`/`git apply --cached` lines after it ran even though an earlier copy failed. Follow-ups 11869c55 and e3524e28 completed both commits.
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`); `make check` 522 passed, `make metadata` and `make docs-check` clean in the verify worktree.

## 2026-12-11: original game bugs documented

- Asked: "Document those game bugs but don't touch them."
- Change: GFX and GAMELOAD `ReleaseGameSession` note that `StatusStripBackgroundBitmap` and `GroundAnimation2Bitmap` (created in `LoadGameBitmaps`) are never freed (`rg` finds no `Free` of either). `docs/findings.md` gains a table of the original bugs kept for the byte match, pointing at each commented site.
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`); `make check` 522 passed, `make metadata` and `make docs-check` clean in the verify worktree.

## 2026-12-11: placeholder names replaced

- Asked: "The goal is to have the code as readable as possible while remaining byte identical compilation. So no placeholder names or fixed addresses"; five read-only proposal passes (P to T) over 318 placeholder identifiers, each name backed by a reader, writer, overlay or exact layout span (file:line in each pass's report).
- Change: role names for proven fields: MAP `KindHighWord`, `FirstNameIndexHighWord`, `ConstructionActorWordTables`, `WaveMixerHintAndCurrencyStorage` (was `TileAnchorB`), `MenuEntriesSelector`, `TextFilesPathTail`, `CanvasHandlesBefore*`; ANIM `MissHolidayActorSpawned` and `ClearMissHolidayActorSpawned`; GRAPHICS icon header `HotSpotX`/`HotSpotY`/`WidthBytes`/`PlaneCount`/`BitsPerPixel` (Win16 CURSORICONINFO layout).
- Change: form-view spans named for the published fields they cover (`FormFields`, `FormFieldsAfterHeight`, `ScrollTimers`, `Bitmaps`, `MenuImage`, ...) in CREDIT, UEMAP2, MAP, DATMENU, DATVIEWS, INFOBOXU, GELDMENU, BAUMENU, UBERMENU, DATEN, MONITOR, OPTIONEN, ABRECHNE; START's `PadAfter<X>` control tails are `<X>Rest`.
- Change: 28 generated data chunks get the name of the overlay they back through `NAMED_DATA_PIECES` in `tools/gen_data.py` (e.g. `RenovationPeriodBytes`, `ScenarioKindSetBytes`, `SavedGameMarkerText`); `gen_data.py --check` clean.
- Change: fields nothing reads or writes start with `Unused`; MAP fields only saved and loaded are `SavedOnlyWord1`..`23`, `SavedOnlyCell`, `SavedOnlySpan`. No hex offset remains in those names.
- Kept: GRAPHICS `UnknownHandleCache1..3` and UIBASE `UnknownStateByte` (assigned, role unproven); composite page bases (`Data1600`, `Data3200`, ...) viewed as several unrelated types; published form fields (RTTI).
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`) after each group; `make check` 522 passed, `make metadata` and `make docs-check` clean in the verify worktree. Tests that asserted old names were updated.

## 2026-12-11: naming review, round 67

The user asked for good names on every variable, function and global, and for anything missed to be included.

- Change: locals, parameters and record fields renamed after what the code does with them. Examples: MONITOR `Index` to `NewsIndex`, `Stamp` to `EventClock`; MAP `PosX`/`PosY`/`PackedPosition` to `FailureX`/`FailureY`/`PackedFailurePosition`; EREIGN `TActorEventSlot.State` and ANIM `TSpawnVehicle.Kind` to `KindSpecificSelector` (the slot field they fill); `BuildingPrice` to `Price` (set from `RevenueRate`, stepped by `StepPrice*`); AUKTION `DoubleClickFlag` to `TitleCollapsed`, `Snapshot` to `LastBidAmount`; SOUND `Lo`/`Hi` to `X`/`Y`, `Actor`/`Owner` to `InitiatingActor`/`TargetOwner` (the overlaid slot fields); GELDMENU `Items` to `ItemBounds`, `Mode` to `ViewMode`, size checks named after the types they check; DATMENU control view fields named like the form fields they overlay; ANIM `OpaqueWord*` to `Unused*`.
- Kept: MAP `TLocalByteMask` (the main tree holds uncommitted edits to those lines).
- Evidence: per-name reads and writes listed by full-file reviews of every unit; `rg -w` collision checks for each new name.
- Verified: both editions rebuild identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`); `make check` 522 passed; `make docs-check` and `make metadata` clean in the verify worktree. Tests that asserted old names were updated.

## 2026-12-11: placeholder names, round 68

The user asked for no placeholder names. A census of `Unresolved*`, `Unknown*` and `Opaque*` names found 25 left.

- Change: fields nothing reads become `Unused*` (`UnusedSlotFlag`, written in ANIM/EREIGN/OBJEKT and never read; `UnusedTextBuffer`, only allocated and freed; `UnusedMessage`, `UnusedHelpSetting`, `UnusedOptionWord`, `UnusedActorValues`, `UnusedTextInputByte` and others). Fields only initialized, saved and loaded become `SavedOnly*`. The skipped prefixes of the WORLDOBJ ledger views are `SkippedBeforeClassZeroCounts`, `SkippedBeforeLoanBalances`, `SkippedBeforeLoanCharges`; 380-byte form prefixes are `FormFields`, as in MAP. UEMAP2 `UnresolvedSavedTailBytes` splits into `PanAnchorX`, `PanAnchorY` (offset 460, the right-click pan anchor `TOverviewPanAnchorView` writes) and `SavedOnlyTailWord`.
- Kept: GRAPHICS `UnknownHandleCache1..3` (VCL unit; created, never read).
- Evidence: every use listed with `rg -w`; written-only and save/load-only status read from each site.
- Verified: both editions rebuild identical (`cmp`); `make check` 522 passed; `gen_data.py --check`, `make docs-check` and `make metadata` clean in the verify worktree.

## 2026-12-11: naming review, round 69

The user asked for good names on every identifier. A second full-file naming pass over every unit, including the runtime GRAPHICS unit, read the code after rounds 67 and 68.

- Change: 23 names now say what the code does with them. Examples: MAP `SetCell` to `EnterCell` (moves the flood fill, writes no cell); BAUEN `SelectQueuedBuildCandidate` to `SelectQueuedRouteStart` (writes only route-start fields); GFX `GetRegionTileRangeFlag` to `GetRegionRoadOrBridgeFlag`; OPTIONEN `DifficultyLinkedToggle` to `DisastersEnabledToggle` (writes `GameFeatureFlags[5]`, which gates storm surge, earthquake and oil spill events); UEMAP2 `ActiveControl` to `PressedControl`; INFOBOXU `StoredHeight`/`StoredWidth` to `LayoutHeight`/`LayoutWidth` (the layout cursor while drawing); SOUND packed-tile overlays to `PackedTile`; WORLDOBJ statistics boards to `FirstBoard`/`SecondBoard` as in ABRECHNE; GRAPHICS locals to the names their sibling routines use.
- Not changed: UIBASE slider `PointerX`/`PointerY` (mouse-up stores a plain position there, so `GrabOffset` would be wrong for that write); DARSTELL `TMapColumnRenderState` field names (renaming would rewrap most of `RenderMapColumns`); AUKTION `PByteValue` and `TPackedMapPointArgument` stay because PAUSE, CREDIT, MAPTOOLS, ABRECHNE and SCHIRM use them.
- Evidence: per-name reads and writes from the review of each file; `rg -w` collision checks.
- Verified: both editions rebuild identical (`cmp`); `make check` 522 passed; `gen_data.py --check`, `make docs-check` and `make metadata` clean in the verify worktree. Tests that asserted old names were updated.

## 2026-12-11: address-named padding, round 70

The user asked for no fixed addresses in names.

- Change: 15 padding fields and globals named after their DS address (`Pad659B`, `Pad0DFC`, ...) become `UnusedAfter<preceding field>` (AUKTION's two global blocks: `UnusedAuctionBytesBeforeWord`, `UnusedAuctionBytesAfterWord`). The DS-address comments in AUKTION `TAuctionStateView` (`{6544}` ...) are removed.
- Evidence: `rg -w` shows each name only at its declaration.
- Verified: both editions rebuild identical (`cmp`); `make check` 522 passed; `make docs-check` and `make metadata` clean in the verify worktree.

## 2026-12-11: naming review, round 71

A third full-file naming pass over every unit, reporting only names that are clearly wrong, misleading or placeholders. Ten of 13 review groups found nothing.

- Change: GELDMENU `FinanceAccountPeriod8` to `FinanceAccountInvestments` (its only writers subtract building base prices, WORLDOBJ, and won auction bids, AUKTION); INFOBOXU `Capacity`/`InfoCapacity` to `CountOrPercent`/`InfoCountOrPercent` (printed against the building's real capacity; the descriptor overlay already used `CountOrPercent`); INFOBOXU `Sub5F9` to `UnusedControlList`; GFX local `IsRoadOrBridge` to `RoadOrBridgeFlag` (a Byte); BACKGROU `TSessionStartOptions` to `TStartFormPlayerSetupView` and its `Name` field to `PlayerDisplayName` (the round 69 rename that was not applied).
- Verified: both editions rebuild identical (`cmp`); `make check` 522 passed; `make docs-check` and `make metadata` clean in the verify worktree.

## 2026-12-11 — Pascal to C translation with byte-identical build

The project owner asked for a tool that converts the Delphi source to C and compiles it to identical bytes. `tools/pas2c.py` translates Pascal to C syntax and back losslessly; `tools/build_from_c.py` builds both editions from the C by lowering it to Pascal for the pinned Delphi 1 toolchain, the only compiler that emits these bytes. The C is not valid input for a C compiler.

Verified: `tools/build_from_c.py` printed `MATCH` for `dist/HOLIDAY.EXE` (`dfdfe07f…`) and `dist/HOLIDAYE.EXE` (`cfdda08c…`), built from the working tree including uncommitted MAP and OPTIONEN edits; `pytest tools/test_pas2c.py` 71 passed (all 63 units round-trip exactly).

## 2026-12-11: uncommitted work merged

The user asked to merge all uncommitted work.

- Change: `FREE_DATA` MAP edits (`EditRadius` 36 instead of 20 for terrain edit grids, with an early `StatusTerrainTooSteep` exit when an edit reaches the grid edge) and OPTIONEN edits (track toggle captions read from the options text file when present); the Pascal to C tools recorded in the entry above; `experiments/watcom` (hand C translations of small procedures compared against the reference bytes). Not committed: `experiments/watcom/od.obj` (build output) and `.playwright-mcp/` (browser tool log).
- Verified: both default editions rebuild identical (`cmp`); `make check` 593 passed (includes `tools/test_pas2c.py`); `make docs-check` and `make metadata` clean in the verify worktree. The `FREE_DATA` build was not checked here.

## 2026-12-11: review round 73 and blocked items

The user asked to review again and to fix the items left blocked.

- Change, names: MAP `TLocalByteMask` to `TLocalByteGrid` (no longer blocked); DARSTELL `TMapColumnRenderState` fields named as the MAP render globals they overlay (`SpanWidth`, `DestinationY`, `RowParity`, `ExtraRowIndex`, `ColumnIndex`, `StructureKind`, `TileVariant`), with the rewraps that needed; HIGHSCOR `TScoreBitmapView` to `THighScoreFormView`; SCHLUSS `UnrecoveredState` to `SummaryLabelsAndFlags` (8 summary labels plus 4 flag bytes, 2172 bytes); BAUEN `Budget` to `Amount` (the auction amount); BACKGROU `Options` to `EconomyLevelSliderValue`; OBJEKT `Finish` to `Origin` (offset 34, the spawn origin); MAP `TTimedEventRow.Data` and the `EventData` parameters to `Amount` (every reader passes money); EREIGN `HalfSpriteWidth` to `SpriteHalfWidth`; ABRECHNE `ActorThresholdInput` to `CapacityPercent` (same byte as the category node field) and `IsActorBankrupt` to `IsActorNewlyBankrupt` (False once the event flag is set); UBERMENU/WORLDOBJ `NewCount`/`PlacedTileCount` to `NewlyOwnedTileCount` (only tiles with no owner are counted and charged); INFOBOXU `StoredSizeThroughRegion`, `Category`, `TextRowMasks` to `LayoutHeightThroughRegion`, `ClassID`, `RowVisibilityMasks`; DATEN data piece `GameFeatureFlags_L0002` to `GameFeatureFlagTailBytes` (`tools/gen_data.py` `NAMED_DATA_PIECES`).
- Change, GRAPHICS: string resource ids replaced by their `Consts` names (`SInvalidBitmap` ...); DIB header sizes written as `SizeOf` sums; `DIBScanlineBytes(RowBits)`, `OldDestBitmap`; Borland compact regions spaced and reflowed to house style (`begin` on its own line, `else` bodies on their own line).
- Change, other: stale EREIGN comment (`height-counter` to `ElevationPixels`); OPTIONEN `TControlDispatchView` comment says it is unreferenced; DATMENU save-menu language arms share their `end`/`else` lines; UBERMENU `StepPriceUp` unqualified like its siblings.
- Documented, kept: ABRECHNE `UpdateRegionCompositeScores` band loop overwrites `WeightedMeanPercent` per band and never writes `BandScoreInputs` (comment at the site, row in `docs/findings.md`).
- Verified: both editions rebuild identical (`cmp`) after each group; `make check` 593 passed; `make docs-check` and `make metadata` clean in the verify worktree.

## 2026-12-11 — C compilers measured against Delphi 1 code

The project owner asked how close a C compiler gets to the Delphi bytes. `experiments/c-match/` compiles ten hand-translated procedures and compares each with `original/holiday.exe`. Open Watcom 2.0 matched 0/10 over ten flag sets. Borland C++ 3.1 (`-ml -2 -O -r-`) matched 2/10, and 9/10 after `delphify.py`, a length-preserving object rewrite (BX→DI, `mov bp, sp` encoding, `pop bp`→`leave`). `GetOppositeCardinalDirection` stays unmatched. No build or gate depends on the experiment.

Verified: `experiments/c-match/borland.sh` printed `raw: exact 2/10` and `delphify: exact 9/10`; `experiments/c-match/sweep.sh` printed `exact 0/10` for every flag set.

## 2026-12-11: review round 74

The user asked to continue until a full review finds no nitpicks while both editions stay byte-identical. Thirteen review groups covered every unit, `src/runtime/GRAPHICS.PAS` and `src/data/*.INC`; MAP, ANIM, DARSTELL, UBERMENU and their small units had no findings.

- Change, names: the `grounpos.dat` table family `GroupPosition*`/`GroupSprite*` to `GroundPosition*`/`GroundSprite*` (file rows are sand, grass, water and transition sprites, indexed by `GROUNDNR.DAT`, drawn from `GroundAtlasDC`), with the DARSTELL/ANIM `Group` views to `Ground` and the MONITOR header; EREIGN `RenderConstructionPreview` to `RenderMapToolPreview` (render half of `UpdateMapToolPreview`, same tool modes); sabotage `Description2` to `UsableOnText` (drawn under the "Usable on:" label); ABRECHNE `RatingBandReserved` to `UnusedAfterRatingBandChanged`; GFX `GetMappedCategoryName` parameter `Category` to `ClassID` (indexes `ClassSlotIndices` like DATEN's `ClassID` lookup) and `Width2` to `UnsignedWidth` (ANIM's name for the Word view); FREE_DATA BACKGROU local `Length` to `MediaLength`.
- Change, layout: START language arms share `PadBeforeAuxiliaryButtonText`, `Scenario6ToggleRest` and `AuxiliaryButton` (German `PadAfterScenario6Toggle` was their 549-byte sum); OPTIONEN `SelectMusicTrack` uses `SCHLUSS.TMidiPlaylistNamesView` like BAUMENU and MIDIPLAY instead of three duplicate local types; SESSION/DATEN write and read `WindowUiState.EnabledStates` by its own field; BAUEN, TIMEEVNT and GRAPHICS splits that fit in 127 columns after renames joined.
- Change, GRAPHICS: `private` sections at 2/4 like the other visibility sections; `then` bodies on their own line where an `else` follows; typed constants indented; Borland compact declarations spaced; `{$F+}`/`{$F-}` lines that governed no routine body removed with the blank runs they left; `Longint` spelled `LongInt` throughout.
- Change, other: OPTIONEN `TControlDispatchView` comment names its GELDMENU and SCHLUSS users instead of calling it unreferenced; `test_track_selection_...` checks the shared playlist type and its `string[12]` extent.
- Verified: both editions rebuild identical (`cmp`); both `--free-data` builds compile; `make check` 593 passed; `make docs-check` and `make metadata` clean in the verify worktree.

## 2026-12-11: review round 75

The user asked to continue until a full review finds no nitpicks while both editions stay byte-identical. Thirteen groups reviewed every unit, `src/runtime/GRAPHICS.PAS` and `src/data/*.INC`; eight found nothing.

- Change, names: UBERMENU `TMenuPurchaseButton`/`PurchaseButton` to `TMenuRepairButton`/`RepairButton` (its `Activate` calls `DATEN.RepairBuilding`, bound to the R key), with the generated `MenuRepairButtonVMT*`/`TNativeMenuRepairButton` names in `tools/gen_data.py`, `src/data/UBERMENU.INC` and `rebrew-data.toml` (`rebrew data set --name`); START view fields `StartImageRest` to `BitmapFields` (the 26 or 28 bitmap fields after `StartImage`) and `CreditLabelsRest` to `CreditAndSecondaryWideLabelsRest` (it also spans `SecondaryWideLabel`).
- Change, other: STATEIO saves and loads the 4-byte viewport origin and hovered tile through `PackedViewportOrigin` and `HoveredTilePosition` instead of their X halves; OPTIONEN key codes 187 and 189 carry UBERMENU's comments; GRAPHICS `Classes.Rect` unqualified like its siblings; `test_g10` menu fixtures follow the rename.
- Verified: both editions rebuild identical (`cmp`); `make check` 593 passed; `make docs-check` and `make metadata` clean in the verify worktree.

## 2026-12-11: review round 76

The user asked to continue until a full review finds no nitpicks while both editions stay byte-identical. Thirteen groups reviewed every unit, `src/runtime/GRAPHICS.PAS` and `src/data/*.INC`; nine found nothing.

- Change, names: AUKTION and SABOTAGE `DragOrigin` to `DragOffset` (cursor minus form origin; MONITOR, BAUMENU and DATMENU already name the `MAP.WindowDragOffset` overlay so); UBERMENU `PlaceSelectedConstructionLine` local `Point` to `LastPoint` (the `var LastPoint` argument it receives).
- Change, types: INFOBOXU `DispatchInfoBoxAction` reads class IDs through `GFX.TByteIndexedPlacementRules`, as `DrawInfoBoxTextRow` does, instead of a local 20-byte record copy.
- Change, GRAPHICS: case `else` statements on their own line; `begin`/`end` around single `for` bodies in `ColorToIdent`, `IdentToColor` and `DeselectBitmap` removed; a `with AndInfo do` that used no `AndInfo` field removed.
- Rejected: ANIM 2034-2035 join (129 columns).
- Verified: both editions rebuild identical (`cmp`); `make check` 593 passed; `make docs-check` and `make metadata` clean in the verify worktree.

## 2026-12-11: review round 77

The user asked to continue until a full review finds no nitpicks while both editions stay byte-identical. Thirteen groups reviewed every unit, `src/runtime/GRAPHICS.PAS` and `src/data/*.INC`; ten found nothing, GRAPHICS and the data files included.

- Change, names: MAP `TAuctionDecisionView.SelectorBits` to `Selector` (compared with 21/22 and used as an index, never as bits; AUKTION names the same word `Selector`); DATEN `IsRegionTileClear`/`FindClearRegionTileDistance` and ABRECHNE `AdjustOriginActorsNearClearRegionTile` to `...ClearRegionRoadTile...` (the test requires road or river-bridge terrain, `GetRegionRoadOrBridgeFlag`); DATEN set `CoarseEffectTerrainKinds` to `PalmGrowthTerrainKinds` (its one use is the palm-growth test; renamed in `tools/gen_data.py` and `src/data/DATEN.INC`); MAP `EconomyModelState.CategoryCosts` and its table types to `CategoryCapacities` (WORLDOBJ adds and removes building `Capacity`), with BAUEN's compared argument `AddedCost` to `RegionValue`; SOUND `WaveMixPlay` parameter `P` to `Params` like its WAVEFX twin.
- Change, comments: GFX tile-rule comment moved back above `TPlacementTileRuleView`, which `TPlacementBaseScore` had separated from it; MAP notes that SOUND reads `BuildingEventSlotsOffset` as a far pointer whose selector is `AIWaitTicks[0]`.
- Verified: both editions rebuild identical (`cmp`); regenerated data matches `src/data/*.INC`; `make check` 593 passed; `make docs-check` and `make metadata` clean in the verify worktree.

## 2026-12-11: review round 78

The user asked to continue until a full review finds no nitpicks while both editions stay byte-identical. Thirteen groups reviewed every unit, `src/runtime/GRAPHICS.PAS` and `src/data/*.INC`; ten found nothing.

- Change, names: ANIM `TAnimationFrame` Word view `OffsetX`/`OffsetY` to `UnsignedX`/`UnsignedY`, beside `UnsignedDirection` (six EREIGN reads follow).
- Change, layout: eleven GRAPHICS statements and declarations that fit in 127 columns joined (`TPenStyle`, `TBrushStyle`, the resource-manager `while`, `StretchBlt`, `GetSystemPaletteEntries`, `CreateDIBitmap`, `CreateIcon`, the metafile header test, `MapModes`, `ReadDIB`).
- Documented, kept: WORLDOBJ bridge demolition sums `DemolitionPerTile` into `BridgeDemolitionCost` but never charges it, so removing a bridge is free while other demolition is charged (comment at the site, row in `docs/findings.md`).
- Verified: both editions rebuild identical (`cmp`); `make check` 593 passed; `make docs-check` and `make metadata` clean in the verify worktree.

## 2026-12-11: review round 79

- What changed:
  - Names: ANIM `GetRotatedTileVariant` became `GetRotatedSlopeKind`, and MAP `ProjectedTileVariant` became `ProjectedSlopeKind`. Both hold the rotated terrain slope kind, the value DARSTELL stores as `R.SlopeKind` (DARSTELL.PAS:578). `TileVariant` names the separate visual variant.
  - LADEN: dropped the `MapFileHead` alias. It duplicated `MapFileCache.Head`, and the list routines now use that field.
  - OPTIONEN: `Pointer(bild)` became `bild` at the 140 call sites whose parameter is already `Pointer`. `TControl(...Hauptbild).Refresh` became `...Hauptbild.Refresh`. Rounds 34 and 36 had already removed these casts from the other units.
  - MAP: three overwritten stores (in `IsRaisedTerrainCellQueued`, `LevelCellCornersToHeight` and `AdvanceRiverOneTile`) and the always-true `CellStatus = 0` test in `ValidateFreeRaiseTerrainCell` carry kept comments.
  - OBJEKT: a kept comment on the second detour pass of `ChooseActorDetourOrRemove`, which never advances `ProbeTile`. It is also a new row in the findings.md table of game bugs kept for the byte match.
  - Tests: test_native_recovery.py, test_recovered_forms.py and the two OPTIONEN assertions use the new names and forms.
- Why: the round-79 review findings, requested by the user ("continue until 0 nitpicks on the whole codebase while retaining the identical compilation").
- Evidence:
  - For each kept comment, removing the statement or test (four separate main builds) changed HOLIDAY.EXE.
- Verification:
  - `./build.sh main` and `./build.sh english` match `original/holiday.exe` and `original/holiday_en.exe` byte for byte, and both `--free-data` builds succeed.
  - `make check`: 593 passed. `make docs-check` passes.
  - `make metadata` and `make status-measure` regenerated `rebrew-functions.toml` and `status.json`.

## 2026-12-11: review round 80

- Names:
  - The DARSTELL/MAP rotation tables named "upper ground" and "lower ground" are now `River` and `Road` (`RotatedRiverTilesPtr`, `RotatedRoadTilesPtr`, `TRiverRotations`, `TRoadRotations` and their pointer and row types). The "lower" table is indexed by `GroundKind - FirstRoadTerrainKind` and selects `Terrain.Road` sprites. The "upper" table is indexed by `GroundKind - FirstRiverBridgeTerrainKind` and selects `Terrain.River` sprites (DARSTELL 654-687). The table sizes, 45 and 40, match the two kind ranges.
  - `StructureOverviewPadding` is now `StructureClassEffectExtent`. MODATYP.DAT labels the value `_MaxGrueneinfluss_`, a maximum influence radius, next to `_MaxLageeinfluss_` (`CoarseMapEffectExtent`). UEMAP2 grows the structure-class redraw rectangle by it the same way it grows the coarse-value rectangle.
- Casts removed:
  - START: `PStartImageView(Bild)` passed to `Pointer` parameters (77 places).
  - SCHIRM: `Self.` on `HasPointerShiftState`.
  - GFX and GAMELOAD: `PPointerSlot(@MAP.GroundNumberTablePtr)^` in `FreeMem`.
  - GRAPHICS: the inner `Pointer(...)` in the icon header cast.
- AUKTION: the item bitmap names now read through `MONITOR.PSharedMonitorMediaNames` (`.Image`) instead of the local `string[38]` overlay of the same buffer.
- `kept:` comments mark stores overwritten before any read, and tests whose result is fixed:
  - ABRECHNE (2), ANIM (4), AUKTION, BAUEN (2), BAUMENU, DATEN (3), EREIGN (3), GFX (2), MAP, MONITOR (2), OBJEKT, SESSION, SOUND (2), UBERMENU.
- ANIM: one two-line statement joined (127 columns).
- Tests: test_g10.py uses the new names. test_recovered_forms.py asserts the unqualified `HasPointerShiftState` read, which still goes through the static link.
- Why: the round-80 review findings, requested by the user ("continue until 0 nitpicks on the whole codebase while retaining the identical compilation").
- Evidence:
  - Every new `kept:` comment was checked by removing the statement or test it covers, one at a time, and rebuilding. Each removal changed the EXE.
  - Each removed cast and the AUKTION view change was built on its own and left both EXEs identical.
- Not changed, since these are cross-routine or arithmetic deductions rather than local defects: EREIGN 532, SESSION 471 and DATEN 1575 (the callee repeats the store), ABRECHNE 369, 740, 763 and 1832, and MIDIPLAY/BAUMENU `MidiResultCode`, which follows the result-code idiom.
- Verification:
  - `./build.sh main` and `./build.sh english` match `original/holiday.exe` and `original/holiday_en.exe` byte for byte, and both `--free-data` builds succeed.
  - `make check`: 593 passed. `make docs-check` passes. `make status-measure` updated status.json.

## 2026-12-11: review round 81

- Changes:
  - AUKTION: the nested `MaxInt32` condition in `ResolveAuctionWithComputerBid` now follows the continuation-indent rule (indents 10 and 14).
  - GFX: the kept comment over the line-table stores names only the three zero stores. `Lines[1].EndIndex := 1` is a real store, read by the single-character path.
  - OPTIONEN: the dispatch-view comment names slot 5 as UIBASE's `RestoreBackground(C: Pointer; var Back: TBitmap)`, never called through this view, instead of calling it unresolved. docs/source-layout.md says the same.
  - New kept comments:
    - ABRECHNE: `TransformedCategoryRows` is transformed but never read, and the band scores use the untransformed rows. `TransformStatisticsVector` writes only its argument.
    - EREIGN `UpdateMapToolPreview`: `Slots^[0].Kind := 0` is overwritten by the mode 6 and 7 arms.
    - BAUEN `StepActorFootprintLeveling`: the phase is written back to the value just tested.
- Why: the round-81 review findings, requested by the user ("continue until 0 nitpicks on the whole codebase while retaining the identical compilation").
- Evidence:
  - Removing each newly commented statement changed HOLIDAY.EXE.
  - Replacing DATMENU's `@Window^` arguments with `Window` also changed the EXE, as ENDE's did in round 38, so they stay.
  - Six of the 13 review groups reported no actionable findings.
- Verification:
  - `./build.sh main` and `./build.sh english` match `original/holiday.exe` and `original/holiday_en.exe` byte for byte, and both `--free-data` builds succeed.
  - `make check`: 593 passed. `make docs-check` passes.

## 2026-12-11: review round 82

- What changed: in DATMENU, the procedural-type `Handler` field now fits on one line at 127 columns. It was left split after a parameter rename.
- Why: the round-82 review, requested by the user ("continue until 0 nitpicks on the whole codebase while retaining the identical compilation").
- Evidence:
  - 12 of the 13 review groups reported no actionable findings.
  - In UEMAP2, the 12 `@POverviewWindowView(Window)^` and 10 `@POverviewWindowView(Self)^` arguments were tried as plain `Window` and `Self`. Both changed the EXE, so they stay, as ENDE and DATMENU did.
  - `TRegionState.Board1`..`Board3` keep their names. `Board0` holds the category statistics that WORLDOBJ writes and BAUEN/ABRECHNE read. `Board1` is read only for its total (ABRECHNE, SOUND, INFOBOXU). `Board2` and `Board3` are only cleared and summed. That is no evidence for a role-based name.
- Verification:
  - `./build.sh main` and `./build.sh english` match `original/holiday.exe` and `original/holiday_en.exe` byte for byte, and both `--free-data` builds succeed.
  - `make check`: 593 passed. `make docs-check` passes.

## 2026-12-11: review round 83

- Changes:
  - MAP names:
    - `RegionScoreLinkCursor` became `SecondChildReferenceCursor`. It is the name ABRECHNE's accounting-phase overlay already gives the same storage slot (offset 516). Every use walks a region's `SecondChildReferences` list, and the sibling globals are `FirstChildReferenceCursor` and `First`/`SecondChildAccountingCursor`.
    - `AccountingRatingBandReserved` became `UnusedAfterAccountingRatingBandChanged`, matching its overlay twin (`UnusedAfterRatingBandChanged`) and MAP's `UnusedAfter*` padding names. Nothing reads it.
    - tools/test_g10.py uses the new cursor name.
  - BAUMENU kept comment: `CenterX`/`CenterY` are read only by the FREE_DATA preview scaling.
  - UEMAP2 `BlitOverviewTiles`: the last two BitBlt calls no longer break operands after `+` that fit on one line, matching their sibling call.
- Why: the round-83 review, requested by the user ("continue until 0 nitpicks on the whole codebase while retaining the identical compilation").
- Evidence:
  - 9 of the 13 review groups reported no actionable findings.
  - Removing the BAUMENU stores changed HOLIDAY.EXE.
- Tried and left unchanged: calling the UBERMENU `ScrollBar.Draw` and the six button `Enable` calls directly instead of through `PMenuControlCalls` keeps the EXE identical. It breaks the g10 menu probes, though, because their state-record form view has no methods, so the call view stays.
- Verification:
  - `./build.sh main` and `./build.sh english` match `original/holiday.exe` and `original/holiday_en.exe` byte for byte, and both `--free-data` builds succeed.
  - `make check`: 593 passed. `make docs-check` passes.

## 2026-12-11 review round 84: occupancy-rating overlay names, startup timer cast

- What: renamed the DARSTELL "Damage" overlay names to RatingMark/Rating (TRatingMarkRectangleTableWords, field RatingMarks,
  TRenderRatingRects/PRenderRatingRects, local RatingBand, RatingMarkRectangleWords, MAP.RenderRatingMarkRectsPtr) and the
  OPTIONEN toggle to TOptionsRatingOverlayToggle/RatingOverlayToggle with its native VMT names (tools/gen_data.py,
  src/data/OPTIONEN.INC, rebrew-data.toml 0x00222396 via `rebrew data set`); docs/findings.md DARSTELL prose now says
  occupancy-rating. START drops TTimerTagView/PTimerTagView and writes `TTimer(...StartupTimer).Tag` directly.
- Why: the layer draws each building's occupancy band, not damage. DARSTELL.PAS:787 picks the band from
  `TileRatingMap div 10`; ABRECHNE.PAS:1276 fills that map with allocated quantity * 100 div capacity; the toggle caption in
  TEXTE/OPTIONEN.TXT is "Auslastung"; the original DATA/DARSTELL.DAT:60 names the table gfxAuslastungszeigerpos.
- Who: round-84 review group i finding; user asked to continue until zero nitpicks with identical compilation.
- Verified: both builds byte-identical (normal and --free-data); make check, make docs-check and make status-measure pass;
  no source line over 127 columns.

## 2026-12-11 review round 85: redundant parentheses, English-unused local documented

- What: EREIGN.PAS 2068/2084/2100/2116 drop the parentheses around the first `not ANIM.MatchesActorStepTerrain(...)` operand
  (`not` binds tighter than `or`). BAUMENU.PAS `UpdateHoveredMainMenuItem` gets a kept note on `ItemIndex`, which only the
  German arm reads.
- Why: round-85 review groups c and l; user asked to continue until zero nitpicks with identical compilation. Eleven of
  thirteen groups reported no actionable findings.
- Evidence: guarding the `ItemIndex` declaration with `{$IFNDEF ENGLISH}` built DIFFERS (English stack frame), so the
  declaration stays and the comment records why.
- Verified: both builds byte-identical (normal and --free-data); make check (593 passed), make docs-check and
  make status-measure pass; no source line over 127 columns.

## 2026-12-11 review round 86: redundant parentheses, var-list and for-header joins, MONITOR application alias

- What: ANIM's 22 `AssignActorSlotFields` calls drop the parentheses around whole arguments and are refilled (no line over
  127). Every `(not X)` operand with a plain identifier (EREIGN, SOUND, BAUEN, ABRECHNE, SCHLUSS; 12 sites) loses its
  parentheses, matching the bare `and not Found` form used about 25 times elsewhere. GRAPHICS `WriteMetafileData` var list and
  DATEN `TListCallbacks.Draw` for-header continuation joined (101 and 124 columns). MONITOR `PlayMonitorVideo` drops the
  local `App: TApplication absolute Forms.Application` and calls `Application.ProcessMessages`; the
  tools/test_native_recovery.py assertion follows.
- Why: round-86 review groups b, g, j, l and m; user asked to continue until zero nitpicks with identical compilation.
- Evidence: DARSTELL 566 `StartRow * 16 + (-16)` rewritten as `- 16` built DIFFERS, so it stays (same shape as the
  round-55 SCHIRM `+ (-126)`).
- Verified: both builds byte-identical (normal and --free-data); make check (593 passed), make docs-check and
  make status-measure pass; no source line over 127 columns.

## 2026-12-11 review round 87: index parentheses, auction media-names alias, earthquake locals

- What: EREIGN's four `MAP.TerrainTransitionsPtr^[(...)]` reads drop the parentheses around the whole index (continuations
  re-indented to the bracket depth). AUKTION's local `ItemBitmapNames` alias of `MAP.NewsMediaNamesPtr` becomes `MediaNames`,
  the name MONITOR uses for the same overlay. SOUND `ApplyEarthquakeDamageBatch` declares its three Word locals in one list.
- Why: round-87 review groups c, e and h; user asked to continue until zero nitpicks with identical compilation. Ten of
  thirteen groups reported no actionable findings.
- Evidence: GRAPHICS 1457 `Pointer(@Points)^` passed as plain `Points` fails to compile (open array to untyped var), so it
  stays.
- Verified: both builds byte-identical (normal and --free-data); make check (593 passed), make docs-check and
  make status-measure pass; no source line over 127 columns.

## 2026-12-11 review round 88: finance view argument spelling, wave mixer kept stores

- What: SOUND 373/451/491 pass `@GELDMENU.PFinanceWindowStateView(MAP.FinanceMenuFormPtr)^` instead of
  `GELDMENU.PFinanceWindowStateView(@PChar(MAP.FinanceMenuFormPtr)^)`, the spelling SOUND 830 already uses. WAVEFX
  `InitializeWaveMixer` gets the kept note its German twin carries at SOUND 1166.
- Why: round-88 review groups b and h; user asked to continue until zero nitpicks with identical compilation. Eleven of
  thirteen groups reported no actionable findings.
- Evidence: dropping WAVEFX 193-194 (`FillChar(Mixer.Waves[1], ...)`, `Mixer.MixSession := 0`) built DIFFERS. The plain
  `GELDMENU.PFinanceWindowStateView(MAP.FinanceMenuFormPtr)` argument also built DIFFERS, so the `@...^` wrapper stays.
- Verified: both builds byte-identical (normal and --free-data); make check (593 passed), make docs-check and
  make status-measure pass; no source line over 127 columns.

## 2026-12-11 review round 89: build-menu restore name, position fields, sabotage alias, case-label kept notes

- What: BAUMENU `FillBuildMenuRect` renamed `RestoreBuildMenuRect` (it SRCCOPYs the layout background back over the rect,
  like its sibling `RestoreBuildMenuControlBitmap`); tools/test_baumenu_hit.py follows. WORLDOBJ `PlaceConstruction`
  local `TPositionWords` fields `LowWord`/`HighWord` become `X`/`Y` (GFX.TMapPoint packs X low, Y high; the callees take
  TileY/OriginY first). SOUND 772 passes the routine's `XY` alias instead of `MAP.PLongIntValue(@X)^`. ABRECHNE 1588
  (`7, 9, 8, 6:`) and GELDMENU 595 (`4, 7, 5, 6:`) get kept notes on their label order.
- Why: round-89 review groups d, h, k and l; user asked to continue until zero nitpicks with identical compilation. Nine of
  thirteen groups reported no actionable findings.
- Evidence: sorting either case-label list built DIFFERS, so the order stays and the notes record why.
- Verified: both builds byte-identical (normal and --free-data); make check (593 passed), make docs-check and
  make status-measure pass; no source line over 127 columns.

## 2026-12-11 review round 90: case label and arm order documented

- What: kept notes above the 15 remaining unsorted case-label lists (ANIM 2125, BAUEN 589, BAUMENU 889/965/986/1102,
  DARSTELL 337, DATMENU 417/452, ENDE 131, EREIGN 985/1239, GELDMENU 641-642, SOUND 162), matching the round-89 notes in
  ABRECHNE and GELDMENU. docs/codegen-patterns.md gains "Case labels and arms": label and arm order are part of the
  generated code; unsorted label lists carry a kept note, arms stay in native order without one.
- Why: round-90 review groups c, d, g and l flagged unsorted labels and arms with no note; user asked to continue until
  zero nitpicks with identical compilation. Nine of thirteen groups reported no actionable findings.
- Evidence: `.scratch/unsorted_labels.py` lists every unsorted numeric label line; `.scratch/sortlabel.py` sorted each of
  the 14 numeric lists one at a time and every build DIFFERS; sorting BAUMENU 1102's `VK_F1..VK_F12, Ord('1')..Ord('9'),
  VK_PAUSE:` DIFFERS; moving INFOBOXU `DispatchInfoBoxAction`'s `3:` arm above `4:` DIFFERS.
- Verified: both builds byte-identical (normal and --free-data); make check (593 passed), make docs-check and
  make status-measure pass; no source line over 127 columns.

## 2026-12-11 review round 91: mixed case-label notes, full GRAPHICS headers, small cleanups

- What: added the label kept note above the eight unsorted case-label lists that mix numbers with named constants (ANIM 2135/2475/2488, UBERMENU 793/799, OPTIONEN 1084/1090, WORLDOBJ 1108) and changed the count in docs/codegen-patterns.md from 17 to 25. Gave the six GRAPHICS routines that used the short implementation header (ColorToRGB, ColorToIdent, IdentToColor, MemAlloc, TBitmap.NewImage, TBitmap.ReadStream) their full parameter lists. Replaced GFX TCalendarState.Initialize's local `PShortString = ^string` with SysUtils `PString`, dropped the identity `Integer(...)` cast in MAP's palm-tree variant seed, moved EREIGN RenderMapToolPreview's `label` above its `var`, and joined DARSTELL's SRCINVERT argument onto the previous line to match the SRCAND sibling.
- Why: round-91 review. The round-90 label scan only matched all-numeric lists; GRAPHICS's short headers left parameters declared hundreds of lines above the body; the other items were inconsistencies with the rest of the tree.
- Evidence: each label list was sorted on its own and rebuilt, and every one gave DIFFERS (`.scratch/sorttest.sh`). Constant values: MAP.PAS ExplosionActorKind 25, DemolitionActorKind 37, SurfRentalTileKind 109; VK_ADD 107, VK_SUBTRACT 109. `.scratch/shorthdr.py` finds no other short headers for parameterized routines in src/main or src/runtime.
- Verified: `.scratch/bt.sh` IDENTICAL for main and English after every kept change; full gate (both builds, 127-column check, make metadata, make status-measure, make check 593 passed, make docs-check).

## 2026-12-11 review round 92: unit endings

- What: removed the blank line before the final `end.` in ENDE, GFX, HELP, REACH, SABOTAGE, SESSION and SOUND, so every unit in src/main ends the same way. src/runtime/GRAPHICS.PAS keeps its Borland layout.
- Why: round-92 review. All 13 review groups reported no actionable findings; this layout inconsistency came up while checking the GFX/SOUND reviewer's note.
- Evidence: a tail scan of the tracked `src/**/*.PAS` files found these seven src/main units with the blank line and 40 units without it.
- Verified: `.scratch/bt.sh` IDENTICAL for main and English; full gate (both builds, 127-column check, make metadata, make status-measure, make check 593 passed, make docs-check).

## 2026-12-11 review round 93: ANIM identical-arm kept note

- What: reworded the ANIM comment above the two identical `PixelOffsetY` arms to the tree's kept form: `{ kept: both arms store the same PixelOffsetY, but merging them changes the generated code. }`, matching MAP's SlopeKind notes.
- Why: round-93 review; 12 of 13 groups reported no actionable findings, and this was the only finding.
- Evidence: merging the two arms into one assignment builds DIFFERS (`.scratch/bt.sh`), so the note's claim holds.
- Verified: `.scratch/bt.sh` IDENTICAL for main and English with the comment change; full gate (both builds, 127-column check, make metadata, make status-measure, make check 593 passed, make docs-check).

## 2026-12-11 HOLIUVBE rebuilt byte-identically

- What: added `src/holiuvbe/main.c` (launcher) and `src/holiuvbe/uvbelib.c` (SciTech UVBELib 5.3 Build 52 reconstruction), `tools/build_holiuvbe.py` with `tools/test_build_holiuvbe.py`, and a `make holiuvbe` target; updated the HOLIUVBE text in docs/game-binaries.md and the target comment in rebrew-project.toml.
- Why: the user asked to reproduce holiuvbe.exe the way holiday.exe is reproduced.
- Evidence: Watcom C/C++ 10.5 CD from WinWorld (ISO SHA-256 `e7d8275b71f05c782b69918365c770716bde8f56a08fcdc62fe23dc43d808b9b`, stored in the local toolchain store with the 10.6 CD); its CLIBL runtime matches the original's banner and segment sizes. UV_install's register allocation was not reproduced by the 10.0a, 10.5 or 10.6 compilers under any tried source form or switch, so the script patches eight asserted WDISASM blocks taken from the original's disassembly. The NE module reference order needs the PMPRO61 imports in a WLIB library searched after windows.lib.
- Decided: the user approved downloading the abandonware CDs and filing them in the toolchain store.
- Verified: `make holiuvbe` prints SHA-256 `0c193447355141d7f0cb5c5c4ca60acb5eac3c4403109b4539246b62a75847b7`; `cmp` with original/game/holiuvbe.exe is clean; `rebrew binary ne-compare --target holiuvbe` reports File identical: True; `pytest tools/test_build_holiuvbe.py` 4 passed; ruff clean; `make docs-check` and token_check clean. `make check` has 175 failures from Delphi builds (`OPTIONEN.INC(172): Unknown identifier`) in files this change does not touch.

## 2026-12-11 review round 94: tourist tile slot names, tool-mode test grouping

- What: renamed the region-child node slots that hold tourist tile positions: `AuxiliaryTilePositions`/`AuxiliaryTileCount` to `TouristTilePositions`/`TouristTileCount` (SCHLUSS `TFirstRegionChild`, WORLDOBJ node view), WORLDOBJ `ClearStoredNodeAuxiliaryTiles` to `ClearStoredNodeTouristTiles`, and its local `TAuxiliaryNode`/`PAuxiliaryNode` to `TTouristTileNode`/`PTouristTileNode`; tests follow. Grouped the three ANIM tool-mode tests as `((... <= 21) and (... >= 8)) or ...`, matching the SCHIRM siblings.
- Why: round-94 review; 11 of 13 groups reported no actionable findings. The slots only ever hold tourist tiles; the ungrouped `and`/`or` was the only one left in src/main (`.scratch/andor.py`).
- Evidence: WORLDOBJ passes each stored slot to `DATEN.ClearTouristTileAtPosition`; ABRECHNE `AddTouristTileNearNode` fills the same bytes through `TTouristTileStorageView.TilePositions`/`TileCount` after `PlaceTouristTile`, and `RemoveLastStoredTouristTile` clears them.
- Verified: `.scratch/bt.sh` IDENTICAL for main and English after each change; full gate (both builds, 127-column check, make metadata, make status-measure, make check 597 passed, make docs-check).

## 2026-12-11 HOLIUVBE build from the toolchain image; status re-measured

- What: `tools/build_holiuvbe.py` and `make holiuvbe` now take only `--image`/`WATCOM_IMAGE` and run the Watcom tools from the new recompile-toolchains `watcom-10.5-win16` image (branch `watcom-10.5-win16`, commit d1f4df1, unreleased), instead of a hand-extracted CD mounted into a wibo image. docs/game-binaries.md shows the new command. Earlier, status.json was re-measured (commit 03041595) because the rebrew-project.toml comment edit changed the status source hash.
- Why: the user asked to fix the tooling gaps upstream; the compiler-only watcom 10.x images had no libraries, so the build depended on a local CD extraction.
- Evidence: the image pins the WinWorld 7z (sha256 `57a0d9ef63e51c9a9ee443664f54e46589019fc43b882997a290fef1076da677`) and installs BINNT, BINW, H and LIB286 under /opt/watcom-10.5-cd. The `make check` Delphi failures seen earlier came from stale ignored copies in src/main (OPTIONEN.INC from 09:18, before the 14:00 rename); `tools/prepare_build_inputs.py main` and `english` refreshed them.
- Verified: `make holiuvbe WATCOM_IMAGE=rebrew/watcom:10.5-win16` prints SHA-256 `0c193447355141d7f0cb5c5c4ca60acb5eac3c4403109b4539246b62a75847b7` and `cmp` with the original is clean; recompile-toolchains `make test` 134 OK. In holidaydecomp: pytest 641 passed before the status re-measure, whose only failure was the stale status test, fixed by it; `make check` still stops at ruff E741 in the uncommitted tools/cbuild/asmopt.py from another session.

## 2026-12-11 review round 95: accounting weight fields, inline edition arguments

- What: renamed MAP `TAccountingBoundStorageView`'s `Lower`/`Upper` to `WeightNumerators`/`WeightDenominators` (ABRECHNE uses follow; BlendTowardTargetScore re-wrapped at its `+`). SCHLUSS's three `SkipEndingTextLines` calls write their per-edition count inline (`{$IFDEF ENGLISH}28{$ELSE}16{$ENDIF}`) like HIGHSCOR and UBERMENU, instead of a seven-line directive block. The MAP `UnusedSlotFlag` comment names the field it describes, since it sits above a four-field line.
- Why: round-95 review; 10 of 13 groups reported no actionable findings.
- Evidence: ApplyWeightedScoreFactor computes `((Upper - Lower) * Score + (Lower * Score * Factor) div 50) div Upper` and BlendTowardTargetScore blends by `Lower / Upper`, so the pair is a weight fraction; ABRECHNE.DAT rows such as `1 2 0 255` keep the real range in the third and fourth columns (`PercentLower`/`PercentUpper`).
- Verified: `.scratch/bt.sh` IDENTICAL for main and English after each change; full gate (both builds, 127-column check, make metadata, make status-measure, make check 597 passed, make docs-check).

## 2026-12-11 recompile-toolchains watcom-10.5-win16 sent upstream

- What: docs/game-binaries.md now points at recompile-toolchains PR 8 (release 1.21.0) for the `watcom-10.5-win16` image instead of an unreleased branch.
- Why: the user asked to fix the open upstream items. GitHub main had three commits the local mirror lacked, so the branch was rebased onto it and sent as a PR; the mirror push that diverged from GitHub was undone. The rebrew side (vendor 1.21.0, register the profile, trust winworldpc.com, smoke golden) is a rebrew PR that depends on PR 8.
- Verified: recompile-toolchains `make lint` (with ShellCheck 0.12 findings fixed) and `make test` pass on the rebased branch; its toolchains.json is byte-identical to the copy vendored in rebrew; `rebrew toolchain smoke watcom-10.5-win16` OK; `make docs-check` clean.

## 2026-12-12 review round 97: QuantizeCategoryValueBand kept-bug note

- What: `ABRECHNE.QuantizeCategoryValueBand` gets a `kept:` comment, and docs/findings.md "Original game bugs kept for the byte match" gets a row for it.
- Why: the routine computes `(Value - Lower) * 10 div Upper - Lower` where its sibling `QuantizeBaseValueBand` divides by the `Upper - Lower` range; findings.md (2026-11-12, table accounting clamp at 1:0907) recorded the native order but the bug table did not list it.
- Evidence: ABRECHNE QuantizeCategoryValueBand and QuantizeBaseValueBand bodies; `BaseTargetRange` set from the abrechne.dat bounds next to the category target reads.
- Verified: both editions IDENTICAL to the originals; no line over 127 columns; make metadata, make status-measure, make check (597 passed) and make docs-check (41 pages) clean. All other 12 review groups reported no findings.

## 2026-12-12 review round 98: search flag name, one-label case note

- What: MAP `IsRaisedTerrainCellQueued` local `Stopped` renamed to `Found`; BAUEN `MeetsActorBuildSiteRules` gets a `kept:` note on its one-label `case`.
- Why: the flag is set only when a queued cell matches and is the function result, and `Found` is the tree's name for that role; the one-label `case` reads like a leftover without the note.
- Evidence: MAP.PAS 1019-1033; BAUEN one-label `case` rewritten as `if ... = 10 then if ...` builds DIFFERS.
- Verified: both editions IDENTICAL to the originals; no line over 127 columns; make metadata, make status-measure, make check (597 passed) and make docs-check (41 pages) clean. The other 11 review groups reported no findings.

## 2026-12-12 review round 100: routine names that hide side effects, Shift test spelling

- What: HIGHSCOR `SortHighScoreTables` renamed to `SortAndSaveHighScoreTables`; SOUND `WriteSoundEventState`/`ReadSoundEventState` renamed to `WriteSabotageAndBuildingEventState`/`ReadSabotageAndBuildingEventState`; SCHIRM `HauptbildMouseMove` tests `Shift = []` like its MouseDown and MouseUp siblings instead of `Byte(Shift) = 0`.
- Why: the sort routine ends with `WriteHighScoreFiles`, so opening the window rewrites the score files; the SOUND routines save and load the sabotage and building event slots and no sound data, and the other MONITOR state routines are named after what they save; the three mouse handlers now spell the empty-shift test one way.
- Evidence: HIGHSCOR.PAS SortAndSaveHighScoreTables body; SOUND.PAS state routine bodies and MONITOR.PAS 1120-1190 callers; SCHIRM.PAS 786/831/849.
- Verified: both editions IDENTICAL to the originals; no line over 127 columns; make metadata (renames only), make status-measure, make check (597 passed, with tools/test_english_highscores.py and tools/test_recovered_forms.py updated to the new source text) and make docs-check (41 pages) clean. The other 10 review groups reported no findings.

## 2026-12-12 review round 101: key and constant label-order notes, inline timer tag

- What: kept label-order notes on five unsorted case-label lists that use key codes or named constants (SCHIRM `Ord('2'), VK_PAUSE, Ord('P'):` and `219, Ord('I'):`, WORLDOBJ `MAP.PalmTreeTileKind, MAP.CampingSiteTileKind, MAP.KioskTileKind:`, ENDE `VK_SPACE, VK_ESCAPE:`, OPTIONEN `VK_ESCAPE, VK_RETURN:`); docs/codegen-patterns.md count 25 to 30; BACKGROU `FormShow` sets `Timer1.Tag := {$IFDEF ENGLISH}110{$ELSE}100{$ENDIF};` in place of two language arms that differ in one literal.
- Why: the earlier label scans covered all-numeric and mixed number/constant lists only; a scan of every case-label list with `Ord(...)`, `VK_*` or `MAP.*` labels, with the constants resolved, found these five out of order without a note.
- Evidence: `.scratch/sorttest.sh` swapping the labels into ascending order builds DIFFERS for all five; VK_PAUSE = $13, VK_ESCAPE = 27, VK_SPACE = 32, VK_RETURN = 13, MAP.PAS 120-122 tile kinds 12/0/21.
- Verified: both editions IDENTICAL to the originals; no line over 127 columns; make metadata, make status-measure, make check (597 passed) and make docs-check (41 pages) clean. The other 11 review groups reported no findings.

## 2026-12-12 review round 102: one-label case notes

- What: `kept:` notes on the eight unnoted `case` statements whose only arm has one label (BAUMENU 1346, GELDMENU 281/347/849, SCHIRM 805, SOUND 661/680/693), matching the BAUEN note from round 98; docs/codegen-patterns.md states the rule and that one-arm cases with several labels or a range need no note.
- Why: the round-102 BAUEN group noted GELDMENU 849 as an unnoted one-label case; a tree scan for one-arm cases found seven more, and a lone label reads like a leftover without the note.
- Evidence: each site rewritten as an `if` test (SCHIRM 805 wrapped in `begin ... end` for its `else if` chain) builds DIFFERS; BACKGROU 570 as an `in [...]` set test also builds DIFFERS, and it stays as a multi-label case without a note.
- Verified: both editions IDENTICAL to the originals; no line over 127 columns; make metadata, make status-measure, make check (597 passed) and make docs-check (41 pages) clean. All 13 review groups reported no other findings.

## 2026-12-12: update rebrew to 6.147.0

- Change: rebrew pin and `[tool.uv.sources]` tag tarball moved from 6.122.0 to 6.147.0; `uv lock` updated only rebrew. `uv.lock` is in the status fingerprint, so `status.json` and both status graphics were regenerated (`make status-measure`, `make status-graphics`): only `source_sha256` and the `rebrew` version label changed.
- Evidence: https://github.com/maci0/rebrew/releases/tag/v6.147.0.
- Decided by: user request to update all rebrew users to the latest release.
- Verified: `uv run --frozen rebrew --version` printed `rebrew 6.147.0`; `./build.sh main` and `./build.sh english` rebuild `dist/HOLIDAY.EXE` and `dist/HOLIDAYE.EXE` identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`); `make check` 590 passed, 6 skipped.

## 2026-12-12: status graph code accounting from status.json

- Change: `make status-measure` records each edition's `accounted_text_bytes` and `total_text_bytes` in `status.json`, and `tools/gen_status_graphics.py` reads them from there instead of from Rebrew's live status. Code accounting needs `original/holiday.exe` and `original/holiday_en.exe`, which CI does not have, so CI rendered `0 / 0 bytes (N/A)` and `gen_status_graphics.py --check` failed every `make check` on main since the graphs were added.
- Evidence: the CI render differed from `assets/reconstruction-status.svg` only in the two code-accounting bars; the measured values (407,191 / 601,310 and 61,977 / 616,896 bytes) equal those already in the committed graph, so both SVGs are unchanged.
- Decided by: user request to fix the red CI.
- Verified: both editions rebuild identical to the originals (`cmp`); with `original/` executables, `dist/`, `bin/` and `build/` removed, `make check` passes (237 passed, 360 skipped). New test `test_code_accounting_comes_from_status_json_not_the_original_binary` failed before the change.

## 2026-12-15: update uv to 0.13.15 and ruff to 0.17.7

- Change: uv moved from 0.13.10 to 0.13.15 in `required-version`, the CI workflow and the README; CI's `astral-sh/setup-uv` moved from v5 to v10.4.2; the ruff dev pin moved from 0.16.9 to 0.17.7, and `uv lock` changed only ruff. `uv.lock` is in the status fingerprint, so `status.json` was regenerated with `make status-measure`: only `source_sha256` changed.
- Decided by: user request to update uv, ruff and ty across their repositories.
- Verified: `./build.sh main` and `./build.sh english` rebuild `dist/HOLIDAY.EXE` and `dist/HOLIDAYE.EXE` identical to `original/holiday.exe` and `original/holiday_en.exe` (`cmp`); `make check` 617 passed, 6 skipped.

## 2026-12-15: Win32 gameplay crashes from data layout

- Change: Win32 builds (`HD_WIN32`) give each data table one constant, assemble tables that span retail chunks in the new `src/main/SPANDATA.PAS`, narrow record fields over 16-bit storage from `Integer` to `SmallInt` (SOUND event dispatch views, ANIM, BAUEN, SCHIRM, MONITOR, WORLDOBJ, MAP), and pack map points with `GFX.PackTile` where Win16 laid a `LongInt` over two stack words (fixes formerly limited to `MULTIPLAYER`). Removed unused aliases `PlayerColorOrder`, `WaveAudioInstalled`, `FinanceToggleSelection` and `TSessionLabelView`; added `DATEN.OwnerColorState`. New `tools/test_win32_data.py`; probes and `gen_data.py` follow the removed aliases.
- Why: user report: in CrossOver, b6ed712's `HOLIDAY32HD.EXE` raised an access violation at 0046F562 and then recurring division-by-zero dialogs from January. 0046F562 read the SOUND building-event table with a 12-byte stride over 8-byte slots; the division by zero (004C2465) read misplaced table data.
- Decided by: user request to fix the bug.
- Verified: `make win32` and `make multiplayer` build, and both retail EXEs stay identical (`cmp`). Under Wine at 1920x1080 with `/de`, b6ed712 raised division by zero within the first game month in scenarios 1 and 2 and free play; the fixed HD build ran scenarios 1, 2, 6 and free play with 7 rivals into April to August 1996 with no exception, and an info box opened on a building. The new test fails on b6ed712's source (105 subtests) and passes now; `make check` 620 passed, 6 skipped (2 status-graph failures fixed by `make status-measure`). Not verified: a run to scenario completion, CrossOver on macOS. Open: a moving whale in HD can leave sprite copies on the sea; whether b6ed712 shows it is unknown, because that build fails before reaching it.
