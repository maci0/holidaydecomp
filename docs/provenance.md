# Provenance ledger

Append-only decisions and corrections. Record the date, change, reason, evidence and validation scope. Current metrics belong in [STATUS.md](../STATUS.md); this ledger is not a copied progress table.

## 2026-11-05 — reconstructed source restored

The separate repository initially carried the generator but omitted the generated reconstructed Pascal. The project owner requested the missing source and a decompilation tracker. Commit `19d1022` restored the tracked Pascal/project files, managed Rebrew stores, NE segment facts and cleanup preservation. Source-only and reference-dependent checks were reported separately.

Evidence: [source tree](../src/main), [cleanup test](../tools/test_project.py), [function store](../rebrew-functions.toml) and [status receipt](../status.json).

## 2026-11-05 — documentation and vault organized

The project owner requested a knowledge base like guild-rebrew and an Obsidian vault. The repository root is the vault; notes use ordinary relative links and one owner per topic. Local settings follow guild-rebrew's arrangement and remain ignored. Current source state is linked from the tracker, while historical notebooks are indexed without importing their old headline claims.

Validation: generated unit-map consistency, Markdown destination/anchor checks and idempotent vault-setting tests. Obsidian desktop rendering is not implied by those checks.

## 2026-11-05 — form source and resource build aligned

The project owner identified the missing forms. Readable layouts and an editable structured model now accompany the Pascal source, and the normal resource build consumes that model. The observed embedded `Icon.Data` value and standalone original application icon are omitted. Raw reference extraction remains a separate local research operation.

Evidence: [form model and callback index](../src/main/forms/README.md), [form codec tests](../tools/test_form_sources.py) and the subsequent current build receipt. Resource changes require a fresh measurement; earlier original-icon overlap is not reused.

## 2026-11-05 — address comment syntax tested

The project owner requested address comments using `//` if the old compiler accepted it. The pinned compiler rejected that syntax with Error 36; the brace-comment control compiled. The generator therefore emits `{ ADDRESS: MAIN 0x... }` from managed source bindings, with no identity invented for unbound helpers.

Evidence: [syntax receipt](evidence/comment-syntax.json), [generator](../tools/gen_tree.py), [annotation test](../tools/test_form_sources.py). NE layout metadata also makes zero-based indices and one-based segment numbers explicit.

## 2026-11-06 — thinterg grid readers 0:0x3ed1, 0:0x3f15

Landed bodies for Proc0_3ED1 (G5510) and Proc0_3F15 (G5514) following Proc0_3DC9/3E0D/3E8D pattern: Integer params/result, signed guards, sentinel 0. Probe .scratch/probes/grid_readers.pas (unit BMATCHU) via tools/byte_match.py: 23/23 instructions, F1 1.00, 40-byte prefix (diff at grid address operand). Regenerated via tools/gen_tree.py patch, rebuilt, region 2 windows tail-matched. Tests: test_byte_match 17 ok, test_recovered_forms 15 ok, gen_tree --check ok.
## 2026-11-06 - baufen forwarders 1cff and 1d12 recovered

Recovered two empty scaffold stubs in BAUFEN via byte_match probes: Proc3_1CFF forwards to Proc3_11CE(1, A0) and Proc3_1D12 forwards to Proc3_1374(A0). Both probes score shape F1 1.00 with full instruction agreement. Declarations retyped to single Pointer parameter on body evidence (les di,[bp+6], retf 4); callees retyped accordingly (Proc3_11CE to Word+Pointer, Proc3_1374 to Pointer). Changes made in tools/gen_tree.py and regenerated src/main/BAUFEN.PAS. Build passes (25435 lines, 192597 bytes code). Test suite shows 7 pre-existing native failures and no new failures vs clean tree.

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
## 2026-11-06 - Proc23_02E9 body landed in UEBERMAP

Landed 23:0x02e9 in UEBERMAP.PAS via tools/gen_tree.py, regenerated with tools/regen_build_compare.py. Probe .scratch/cand-02e9.pas tag cand02e9c scores shape F1 0.97, 60 instructions against 56, 176 bytes against 164, enter 2 and retf 0xa exact, 32-byte common prefix. The four extra instructions are one les di, ptr [bp + 6] reload per grid access; the original reuses the A3 base with les di, ptr es:[di + 0x20e]. A2 is retyped from Byte to ShortInt because the original sign-extends it with cwde before shl ax, 3; Byte emits xor ah, ah instead. Body is Far1517(A0, A1, W0, W1, W2, W3) over F20E at F213, A2. Whole image ne-compare after: segment 23 content 41B, overall overlap 198082/672992 bytes; no byte-equality claim. Form tests pass.

## 2026-11-10 - merge work/holiday-micro-03-highscor into integrate/all

Kept both TPauseform bodies (PausebildClick and FormKeyDown as `Proc8_3BAC(Self)`), which main already carried; the only conflict was trailing whitespace on the FormKeyDown entry in `tools/gen_tree.py`, resolved to the line without it. Nothing dropped. Evidence: `git diff` of the conflict hunk, `tools/gen_tree.py` regenerated, `./build.sh`, `rebrew binary ne-compare --window 16` 198,445 bytes (unchanged), unittest suite with only the 7 known native failures plus the stale-status check.

## 2026-11-10 - merge work/holiday-micro-02-datwin into integrate/all (superseded)

Superseded: main already carries the 050B forwarder, 0697/06F1 projections, the TState4 fix (W408/W40A Integer pair) and the 074D writer with I5530/I5532 absolutes. The three `tools/gen_tree.py` hunks kept main's version, which contains the branch edits plus later work (TRecP L2C/B10F split, TView32C0, L6338 view); the branch only added a `.scratch` probe path to the 074D note, dropped because it names an untracked file. `rebrew-functions.toml` hunks differed only in `updated_at` timestamps; kept main's. Evidence: 3-way merge with conflicting hunks resolved to ours gives a tree identical to the previous integrate/all commit (`git diff HEAD --stat` empty), so build and tests are unchanged.

## 2026-11-10 - merge work/holiday-micro-07-map into integrate/all

Main already had the branch's code: Proc23_20F2 clamp body, Proc23_200E signature, and direct Proc23_20F2/Proc23_2869 lcalls in 216E and 28E5 with the Arm helpers removed. Conflicting note hunks for 20F2 and 216E kept main's shorter text (the branch versions added a `.scratch` probe path). Kept the branch's two non-conflicting notes: 200E records the `retf 4` / `les di,[bp+6]` retyping evidence, and 28E5 replaces main's stale note that still claimed the arms reuse Arm216E. Dropped the branch's STATUS.md/status.json (284,947-byte measurement from a 618,752-byte rebuild, not comparable) and its `updated_at` timestamps. Evidence: `./build.sh` and `rebrew binary ne-compare --window 16` 198,445 bytes (unchanged), unittest suite with only the 7 known native failures plus the stale-status check.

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

Superseded: main has the Proc23_25A8 setter `(Value: Integer; var Obj: TOver23)` calling 281C, storing F1CA and calling 2785, exactly as the branch landed it. The `UEBERMAP.PAS` hunk is the neighbouring Proc23_257F declaration, where main's `A2: Integer; var Obj: TOver23` replaces the branch's older `A2: Word; A3: Pointer`; the `gen_tree.py` hunk differs by a trailing tuple comma. Evidence: 3-way merge with conflicting hunks resolved to ours gives a tree identical to the previous integrate/all commit.

## 2026-11-10 - merge work/holiday-map-round-10 into integrate/all (superseded)

Superseded: main has both commits' content, the Proc23_25A8 setter and the Proc23_257F callers passing `A0^` for the `var TOver23` formal. The only conflict was a trailing tuple comma on the 25A8 entry in `tools/gen_tree.py`; kept main's. Evidence: 3-way merge with the conflicting hunk resolved to ours gives a tree identical to the previous integrate/all commit.

## 2026-11-10 - merge work/holiday-dependencies-round-14 into integrate/all (superseded)

Both sides reclassify the MAP 0x6338 slot from Pointer to LongInt. Kept main's form, `L6338: LongInt` with `P6338view: Pointer absolute L6338` for the two `BlockWrite(A0, P6338view, 4)` sites, already used by OPTION 12:0x0534 and SOUND 20:0x24BC. Dropped the branch's spelling, which keeps the name `P6338` and passes the LongInt to BlockWrite directly: an untyped `var` argument compiles to the same address push in both, so it is no better by bytes, and adopting it would rename every integrated use. No rebrew-data row names the slot. Evidence: `git grep P6338view\|L6338 HEAD` and the branch equivalent; 3-way merge with conflicting hunks resolved to ours gives a tree identical to the previous integrate/all commit.

## 2026-11-10 - merge work/holiday-micro-02-datwin-refresh into integrate/all

Kept the branch's 4:0x32C0 KleinbildMouseDown tail `TControl(PView32C0(Self)^.StoredFarPtr32C0).Refresh` and its TView32C0 comment naming the Refresh callee; dropped main's `Far22C6(PView32C0(Self)^.StoredFarPtr32C0^)`. The auto-merge had left both as duplicate keys in `_RECOVERED_METHOD_BODIES` (the later, main's, won). Both builds match all 52 non-call bytes of the 58-byte native body, but in main's build the far call is relocated to an empty local stub (`55 89 e5 c9 ca 04 00`), while in the branch's build it lands on a 19-byte body identical to native 30:0x22C6 (`5589e5c47e06065726c43d26ff5d48c9ca0400`), so the branch fixes the call operand. Whole-image overlap is unchanged at 198,445 bytes. Evidence: `.scratch/method_cmp.py THauptschirm KleinbildMouseDown 5 58` and `.scratch/call_target.py` against both builds, unittest suite with only the 7 known native failures plus the stale-status check.

## 2026-11-10 - merge work/holiday-haus-round-13 into integrate/all

Kept the branch's new TFernseher.tvleiimageMouseDown 9:0x288F body (main had an empty stub), its GetCursorPos (USER ordinal 17) import through WinProcs/WinTypes in HAUS's implementation uses, and its test. The tvleiimageMouseUp `Height :=` setter was already in main. Two fixes were needed:

- The branch tip does not compile: `PPoint9 = ^TPoint` sat in HAUS's interface type block, where WinTypes is not in scope (`HAUS.PAS(55): Error 19: Undefined type in pointer definition (TPoint)`, reproduced by building the branch tip alone). Moved `PPoint9` into the method's local `type` declaration, which also replaces the branch's inert `tvleiimageMouseDown_retired_local` key.
- Native pushes `[bp+0xc]` (X) and then `[bp+0xa]` (Y) before `lcall 1939`, so the call is `Proc9_1939(X, Y)`, matching the sibling `Proc9_15E6(X, Y)` and `Proc9_1A4B(X, Y)` handlers. The branch had `Proc9_1939(Y, X)`. Corrected it in the generator and in the branch's test; the rebuilt push order now matches native.

The body is a weak byte match, 16 of 147 bytes: the `PChar(Self) + offset` spelling reloads Self for every field where native uses one `les di`, and the longer body turns the short-circuit `jl` exits into `jge`/`jmp` pairs. Whole-image overlap went from 198,445 to 198,465 bytes. Evidence: `.scratch/method_cmp.py TFernseher tvleiimageMouseDown 10 147`, `./build.sh`, `rebrew binary ne-compare --window 16`, unittest suite with only the 7 known native failures plus the stale-status check.

## 2026-11-10 - status and metadata after merging the 13 blocked branches

Refreshed `rebrew-functions.toml` with `tools/gen_rebrew_functions.py` (21 rows from stub to candidate notes, from earlier lane merges plus 9:0x288F) and regenerated STATUS.md/status.json with `tools/gen_status.py --measure` after a fresh `./build.sh`. Overlap in exact 16-byte windows: main 197,998 bytes (same-offset 9,133, rebuild 320,512); integrate/all before these 13 merges 198,445; after 198,465 of 672,992 (same-offset 9,125, rebuild 321,536). The only change among the 13 that moved the overlap is the 9:0x288F body (+20 bytes); same-offset bytes fell by 79 because that body grows the image. Suite: 130 tests, the 7 known `test_native_recovery.py` failures, no others; ruff, metadata, status, forms and docs checks pass.

## 2026-11-10 - bump rebrew 6.20.0 to 6.30.0

Pinned `rebrew==6.30.0` in `pyproject.toml` (requirement and `[tool.uv.sources]` wheel URL), relocked with uv 0.13.6 (`uv lock`: rebrew 6.24.0 to 6.30.0, typer 0.27.3 to 0.29.0, new transitive pydantic, pydantic-core, pyyaml, annotated-types, typing-extensions, typing-inspection), and updated the README version line. Latest release per `gh release list -R maci0/rebrew` (v6.30.0, 2026-11-10). Regenerated STATUS.md/status.json after a fresh `./build.sh`: overlap 198,465 of 672,992 bytes, same-offset 9,125, rebuild 321,536, identical to the 6.20.0 merge result, so the bump moved no measurement. Suite: 130 tests, 1 failure (`test_build_menu_keyboard_binds_its_native_receiver_helper`, one of the 7 known baseline failures); the other 6 now pass with the uncommitted `tools/test_native_recovery.py` edits in the tree, so their change is not attributed to the bump.

## 2026-11-10 - bump rebrew 6.30.0 to 6.31.0

Pinned `rebrew==6.31.0` in `pyproject.toml` (requirement and wheel URL), relocked with uv 0.13.6 (`uv lock`: only rebrew changed), updated the README version line. Latest release per `gh release list -R maci0/rebrew` (v6.31.0, 2026-11-10). After a fresh `./build.sh` and `tools/gen_status.py --measure`: overlap 198,465 of 672,992 bytes, same-offset 9,125, rebuild 321,536, identical to 6.30.0. Suite: 130 tests, 1 failure (`test_build_menu_keyboard_binds_its_native_receiver_helper`), same as under 6.30.0.

## 2026-11-12 - bump rebrew 6.31.0 to 6.32.1

Pinned `rebrew==6.32.1` in `pyproject.toml` (requirement and wheel URL), relocked with uv 0.13.6 (`uv lock`: only rebrew changed), updated the README version line. Latest release per `gh release list -R maci0/rebrew` (v6.32.1, 2026-11-11). After a fresh `./build.sh` and `tools/gen_status.py --measure`: overlap 198,465 of 672,992 bytes, same-offset 9,125, rebuild 321,536, identical to 6.31.0. Suite: 130 tests, 1 failure (`test_build_menu_keyboard_binds_its_native_receiver_helper`), same as under 6.31.0.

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

Recovered Proc17_4BFA as a Byte function with signed Pred7c row indexing and 19-byte stride. The complete native grid callee identifies THINTERG.Proc0_3E8D's Integer result; the Boolean-shaped far stub is not used. Probe: 16/16 shapes, 37/45 raw bytes, only DS/call differences. Locked build and 28 recovered-form tests pass. No allocation count or table contents inferred.

## 2026-11-12 - small-image mouse release

Recovered THauptschirm.KleinbildMouseUp through the existing non-owning receiver view, adding the observed virtual slot $20 without constructing a synthetic game object. Probe: 21/21 shapes, 54/58 raw bytes, only the Refresh operand differs. Its 19-byte TControl.Refresh helper matches raw. Locked build and 29 recovered-form tests pass; the actual virtual callee identity remains unknown.

## 2026-11-12 - close-button press dispatch

Recovered THauptschirm.CloseBildMouseDown with a non-owning view of receiver $2F1 and stored pointer $1A0, reusing the evidenced slot-$1C contract. Probe: 21/21 shapes, 54/58 raw bytes, only Refresh operand differs. Locked build and 30 recovered-form tests pass. Actual receiver initialization and virtual callee identity remain unresolved.

## 2026-11-12 - close-button release dispatch

Recovered THauptschirm.CloseBildMouseUp with the press handler's existing non-owning view and the observed slot $20. Probe: 21/21 shapes, 54/58 raw bytes, only Refresh operand differs. Locked build and 31 recovered-form tests pass. No actual virtual callee identity is claimed.

## 2026-11-12 - corner-image press

Recovered THauptschirm.eckimageMouseDown through the canonical SEG24.Proc24_0797 declaration after reviewing its complete 99-byte native body. Uses the existing $19C pointer and borrowed $40C record, then TControl.Refresh. Probe: 20/20 shapes, 48/56 raw bytes, only direct-call operands differ. Locked build and 32 recovered-form tests pass; the SEG24 helper body remains unrecovered.

## 2026-11-12 - button-image mouse history

Recovered THauptschirm.ButtonImageMouseMove with its Shift byte, gated coordinate history, and resolved no-argument BAUFEN.Proc3_399A call. Probe: 16/16 shapes, 30/50 raw bytes; history offsets 0/2/4/6/8 are independently checked. Locked build and 33 recovered-form tests pass. The BAUFEN helper source remains a separate dependency.

## 2026-11-12 - main-image mouse history

Recovered THauptschirm.HauptbildMouseMove and shared the existing history view without new storage. Probe: 24/24 shapes. Complete production callback comparison: main 55/75 and button 30/50 raw bytes, only DS/call operands differ; the button frame is preserved. Locked build and 34 recovered-form tests pass.

## 2026-11-12 - selected-player and compass update

Recovered near Proc4_2D31 after reviewing both native callees. Current shared declarations require a Byte-to-Word conversion and selector/offset pair; argument bits match native, while two extra instructions leave a 33-byte candidate against 27 native bytes, F1 0.9166667, prefix 6/27. The exact gap and removal condition are recorded at the call and in findings. Full build retry, 35 recovered-form tests, and metadata check pass. No other unit changed.

## 2026-11-12 - sorted animation dispatch

Recovered Proc17_38C4's signed sorted loop, active-slot gate, and renderer arguments. Native 3A19 reads only the fourth argument's low byte; narrowing its formal preserves cleanup and all four EREIGN literal-zero callers compile unchanged. Probe: 81/81 shapes, 193/219 raw bytes, only DS/call differences. Locked build and 36 recovered-form tests pass. Renderer behavior and caller placement remain unverified.

## 2026-11-12 - borrowed keyboard frame and checkpoint

Recovered Proc4_2D4C using the caller-proven SS parent frame, retaining the B407 gate, five calls, and near six-byte cleanup. Three measured spellings select a 109-byte cached-frame candidate against native 94 bytes, F1 0.704225; the default matcher had selected a library body, so actual candidate measurements are recorded separately. Locked build and 37 recovered-form tests pass. At the prior twenty-procedure checkpoint, 150 tests reproduce the seven baseline native failures plus expected status freshness, with no new failures; imports remain exactly the clean baseline's module list and 224 ordinal APIs.

## 2026-11-12 - message-pump field save and restore

Recovered Proc4_2DAA with exact four-byte field save/clear/restore and the existing B5FBE byte write. Verified the complete 23-byte Application.ProcessMessages helper outside one far-call operand and the final refresh's zero-argument interface. Probe: 27/27 shapes, 77/95 raw bytes, only DS/call differences. Locked build and 38 recovered-form tests pass; inner object class and live keyboard parent remain unresolved.

## 2026-11-12 - heading bitmap reload

Recovered Proc4_1DF3 with its Pointer argument, two control widths and compiler-managed filename concatenation. Probe: 30/30 shapes, 68/92 raw bytes, only verified address operands differ; the 13-byte filename literal is identical. Complete 415-byte TPicture.LoadFromFile, exception descriptor, callback and code-segment exception class establish the library call identity separately. Locked build and 39 recovered-form tests pass. Root allocation extent, file-loading behavior and live retention remain unverified.

## 2026-11-12 - timer enable and restored height

Recovered Proc4_283B through TTimer.Enabled and TControl.Height after rejecting the incompatible TControl.Enabled body. Both complete setters are verified, and the native timer-update callee was read. Probe: 16/16 shapes, 31/43 raw bytes, only DS/call differences. Locked full build and 40 recovered-form tests pass. No other unit changed; runtime timer/layout behavior remains unverified.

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

Recovered Proc4_04BC's cursor, two-Word grid output, relative coordinates and exact argument order. Read both native callees plus the complete 971-byte output writer. The external compass header still spells its Pointer as two Words; Seg/Ofs preserves the interface but adds one four-byte LES. Actual probe: 83B vs 79B, F1 0.981818; normalized diagnostics earn no byte claim. Locked build and 47 recovered-form tests pass. Header correction and live conversion remain outstanding.

## 2026-11-12 - ending-form drag movement

Recovered EndeImageMouseMove with mode=2 and left-button gates, borrowed cursor cells and its own form geometry. Probe: 56/56 shapes, 90/130 raw bytes, only verified addresses differ. All six complete comparison/setter callees match raw. Locked build and 48 recovered-form tests pass; live drag behavior remains unverified.

## 2026-11-12 - signed ending bounds test

Recovered near Proc4_347D as Boolean with two signed coordinates and a signed-byte index. Mouse callers establish an eight-row minimum borrowed view; complete 53-byte inclusive bounds callee matches raw. Row-base spelling removes four extra additions: 28/28 shapes, 65/77 raw bytes, only address operands differ. Locked build and 49 recovered-form tests pass. Rectangle contents remain unverified pending the other lane's iterated-data correction.

## 2026-11-12 - ending button restore dispatch

Recovered Proc4_367C and repaired its local callees' byte/Pointer/value-string declarations from complete native bodies. Case spelling and dereferenced-pointer forwarding remove the measured memory-compare/receiver-forwarding gap. Final probe: 36/36 shapes, 66/82 raw bytes, only DS/call differences. Locked build and 50 recovered-form tests pass. Callee bodies and live button rendering remain unverified.

## 2026-11-12 - main heading text renderer

Recovered Proc4_1E4F through the main-form image and first existing text row, preserving unused inputs and the native signed-width view. The complete 1,413-byte GFX renderer confirms the existing twenty-byte argument contract. Probe: 17/17 shapes, 36/46 raw bytes, only DS/call differences. Locked build and 51 recovered-form tests pass; live rendering and data contents remain unverified.

## 2026-11-12 - normal ending-button text painter

Recovered Proc4_3603 through the established renderer and borrowed bounds view. Compiler-managed value-string copying reproduces the $100 frame and native ten-byte cleanup. Probe: 52/52 shapes, 109/121 raw bytes, only row/call address differences. Locked build and 51 existing recovered-form tests pass; the full-body assertion checks the ABI without a duplicate source-shape test. Live rendering/data contents remain unverified.

## 2026-11-12 - pressed ending-button text painter

Recovered Proc4_3588 with its byte/value-string/Pointer contract, compiler-managed copy and native 3/2 offsets. Probe: 52/52 shapes, 111/123 raw bytes, only row/call address differences. Locked build and 51 existing recovered-form tests pass; live rendering/data contents remain unverified. The preceding 165-test checkpoint reproduces only the eight known failures, with ruff passing.

## 2026-11-13 - ending rectangle restore

Recovered Proc4_34CA's inclusive rectangle copy through actual bitmap/image canvas properties. Complete getters, VMT class names, two callbacks, finally descriptor and GDI ordinal establish the operands independently. Caller probe: 75/75 shapes, 154/190 raw bytes, only verified addresses differ. Locked build and 51 existing recovered-form tests pass. Live restoration/data contents remain unverified.

## 2026-11-13 - ending press bitmap dispatch

Recovered Proc4_36CE with the original source bitmap choices, inclusive copy, zero source coordinates and two pressed-text rows. The byte/Pointer interface and native 1/4/6 caller contract are explicit; no fallback or storage is invented. Probe: 111/111 shapes, 217/271 raw bytes, only address differences. Locked build and 51 existing recovered-form tests pass. Live presses/data contents remain unverified.

## 2026-11-13 - timer-disable callee repair

Replaced Proc4_24A0's empty local callee with the proven TTimer.Enabled=False property on the existing main-form component. Probe: 10/10 shapes, 17/23 raw bytes, only DS/real-call differences; complete setter identity checked. Locked build and 51 existing recovered-form tests pass. Live timer behavior remains unverified.

## 2026-11-13 - timer-enable callee repair

Replaced Proc4_24B7's placeholder call with TTimer.Enabled=True and removed the unused DATWIN support stub after checking all source callers. The independent START definition is unchanged. Probe: 10/10 shapes, 17/23 raw bytes, only DS/real-call differences. Locked build and 51 existing recovered-form tests pass; live timer behavior remains unverified.

## 2026-11-13 - ending mouse-down feedback

Recovered EndeImageMouseDown's left-button gate, 1/5/7/2 hit priority, press indices, refresh/audio order and relative drag setup. Explicit Self-address forwarding removes the measured three-byte call gap. Final probe: 89/89 shapes, 179/247 raw bytes, only address differences. Locked build and 51 existing recovered-form tests pass. Live clicks, audio and data contents remain unverified.

## 2026-11-13 - ending keyboard actions

Recovered FormKeyDown's busy gate, hide/timer path, Enter file action and final form action. Complete native external callees establish string/Pointer semantics despite their current two-Word declarations. A local typed view preserves the actual symbol and four-byte argument without new storage. Actual probe: 149B vs 135B, F1 0.929293, frame $104 vs $100; no raw match claimed. Locked build and 51 existing recovered-form tests pass. External header corrections and live file behavior remain outstanding.

## 2026-11-13 - ending mouse-release actions

Recovered EndeImageMouseUp's feedback, release tests, timer/file actions, drag height and left-only mode clear. Actual probe: 348B vs 334B, F1 0.9709543568, with the known fourteen-byte external-ABI adaptation. Independent paired-instruction diagnostics verify all thirteen branch destinations and the filename literal; no raw match claimed. Locked build and 51 existing recovered-form tests pass. External header corrections and live behavior remain outstanding.

## 2026-11-13 - initial ending text

Recovered Proc4_3AAD's two normal button labels and two direct text rows with native colors, positions and widths. Pointer declaration preserves four-byte cleanup; no current external caller changes. Probe: 56/56 shapes, 112/152 raw bytes, only data/call address differences. Locked build and 51 existing recovered-form tests pass. Live layout/data contents remain unverified.

## 2026-11-13 - ending form setup and bitmap lifetime

Recovered FormShow's timer/form prelude, signed centering, bounds, two bitmap lifetimes, file names, background copy and initial labels. Caller probe: 165/165 shapes, 288/422 raw bytes; filename literals and class bindings checked. Complete virtual file-helper comparison exposes a real $40/$00 stream-open mode difference in the pinned library. Locked build and 51 existing recovered-form tests pass. No library was patched; external form suppression, file-sharing parity and live rendering remain unverified.

## 2026-11-13 - animation coordinate projection

Recovered near Proc17_30BA's four orientations, shared intermediates and two far var outputs. Integer parity casts remove four unintended LongInt operations: final 288/288 shapes, 692/878 raw bytes, DS displacements only. Locked build and 51 existing recovered-form tests pass. The preceding 165-test checkpoint and import comparison reproduce only known failures and baseline imports. Live projection/context initialization remain unverified.

## 2026-11-13 - terrain wrapper callee repair

Replaced Proc17_4C27's unresolved bounds and zero-return terrain placeholders with actual GFX/DARSTELL symbols, removing the unused local stub. The terrain header's missing Byte return requires a typed stack view: measured 56B vs native46, F1 0.7647058824, no raw match claimed. Locked build and 51 existing recovered-form tests pass. Owning-header repair and live terrain behavior remain outstanding.

## 2026-11-13 - animation sprite capture

Recovered Proc17_3496's canvas capture, sprite extents, terrain branches, projected rectangle, pixel copy and sort offsets. Existing allocation sizes bound the non-owning slot/sprite views. Explicit type labels recover the native jump table: 207/207 body shapes, 497/657 raw bytes, all 55 destinations checked. Locked build and 51 existing recovered-form tests pass. External terrain behavior and initialized values remain unverified.

## 2026-11-13 - main origin refresh wrapper

Recovered DATWIN Proc4_0787 with evidenced signed origin arguments, existing overview/state receivers and six established callees. The 85B probe has 31/31 shapes and 51/85 raw bytes, with only DS/call operands differing. Locked build and 51 recovered-form checks pass. Live redraw and remaining dependent game bodies remain unverified.

## 2026-11-13 - vertical scrollbar background

Recovered DATWIN Proc4_0C8B using the existing bitmap owner and image canvas, preserving two low-word position evaluations and SRCCOPY. Complete position getter and library evidence establish the operands. Probe: 108B, 43/43 shapes, 80/108 raw bytes; only DS/call addresses differ. Locked build and 51 recovered-form checks pass. Live drawing remains unverified.

## 2026-11-13 - horizontal scrollbar background

Recovered DATWIN Proc4_1413 with established bitmap/image owners, LongInt position truncation and SRCCOPY. Probe: 108B, 43/43 shapes, 80/108 raw bytes, DS/call operands only. Locked build and 51 recovered-form checks pass. Live drawing remains unverified.

## 2026-11-13 - vertical scrollbar thumb

Recovered DATWIN Proc4_0BF4's two bitmap raster passes and Refresh, reusing existing owners and verified library bindings. Probe: 151B, 59/59 shapes, 117/151 raw bytes, DS/call operands only. Corrected the preceding getter extent notes to 188B. Locked build and 51 recovered-form checks pass; live drawing remains unverified.

## 2026-11-13 - horizontal scrollbar thumb

Recovered DATWIN Proc4_137C's raster passes and image Refresh with existing storage and established library operands. Probe: 151B, 59/59 shapes, 117/151 raw bytes, DS/call operands only. Locked build and 51 recovered-form checks pass; live drawing remains unverified.

## 2026-11-13 - orientation scrollbar update

Recovered DATWIN Proc4_05A7 with all local callees resolved and existing Pointer callers preserved. Measured 220B/68 instructions vs native213B/67, F1 .9037037; the remaining structural gap is a four-byte receiver cache. The complete operand/CFG audit checks all nine branches. Locked build and 51 recovered-form checks pass; live orientation and initialized flag values remain unverified.

## 2026-11-13 - vertical scrollbar sizing

Recovered DATWIN Proc4_0A55's four geometry setters and complete background copy through established owners and library calls. The physical twelve-byte signature remains intact. Probe: 186B, 63/63 shapes, 142/186 raw bytes, DS/call operands only. Locked build and 51 recovered-form checks pass; live resizing remains unverified.

## 2026-11-13 - horizontal scrollbar sizing

Recovered DATWIN Proc4_11DD's geometry and background capture with established bitmap/image owners and library calls. Probe: 186B, 63/63 shapes, 142/186 raw bytes; only DS/call operands differ. Locked build and 51 recovered-form checks pass. Live resizing remains unverified.

## 2026-11-13 - indexed control layout

Recovered private near DATWIN Proc4_1C79, preserving six argument bytes, signed row index and zero-to-Show rule. All three complete visibility library bodies and their shared setter edge were verified outside calls. Probe: 112B, 40/40 shapes, 78/112 raw bytes, table/call operands only. Locked build and 51 recovered-form checks pass; initialized rows and live layout remain unverified.

## 2026-11-13 - main form geometry

Recovered DATWIN Proc4_1CE9's signed centering and all child/scrollbar layout calls through established receivers. The native body's 253B excludes the following thirteen-byte filename literal. Probe: 85/85 shapes, 187/253 raw bytes, DS/call operands only. Locked build and 51 recovered-form checks pass; live layout and initialized rows remain unverified.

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

Recovered Proc4_07DC's four signed transforms, clamping, origin update and actual animation/map dispatch. Native var-record ABI preserves eight argument bytes; all three owned callers were updated and checked, two in the linked image and the currently unlinked keyboard helper in an isolated probe. Body: 633B, 234/234 shapes, 527/633 raw bytes, mode/call operands only. Locked build and 51 recovered-form checks pass; external map shift, population and live scrolling remain unverified.

## 2026-11-13 - native no-op and regression checkpoint

Verified five DATWIN empty bodies as genuine native no-ops and retained their already-correct Pascal. Four match all seven stored bytes in isolated compiler bodies; the final body matches six stored bytes plus its evidenced zero-filled return immediate. No loader/catalog edits. The completed 168a21b checkpoint runs 165 tests with exactly the prior eight failure identities and one skip; Ruff passes and all 224 baseline import pairs remain unchanged. Live gameplay and whole-file identity remain unverified.

## 2026-11-13 - main image press and centering

Recovered HauptbildMouseDown's actual modifier branches, dispatch providers, compass state and centered right-button movement through the new var-state callee. Probe: 354B, 119/119 shapes, 290/354 raw bytes, DS/call operands only. Locked build and 51 recovered-form checks pass. Live interaction and external dispatch/render dependencies remain unverified.

## 2026-11-13 - keyboard movement static link

Replaced Proc4_2D4C's explicit SS-frame workaround with a compiler-nested procedure and captured actual Self. The generator retains one source/metadata owner and emits the helper once under the keyboard method. Probe improves 109B/38 instructions to native94B/33, with 68/94 raw bytes and DS/call operands only. Locked build and 51 recovered-form checks pass; the parent keyboard body and live interaction remain unfinished.

## 2026-11-13 - keyboard direction static link

Nested Proc4_2D31 with its Byte argument and implicit BP Word, retaining one generator/metadata owner and actual callees. Best body remains33B vs native27, F1 .9166667; the two accounted external-header adaptations explain all remaining non-address differences. Locked build and 51 recovered-form checks pass. External header convergence and the parent keyboard body remain unfinished.

## 2026-11-13 - keyboard mode static link

Nested Proc4_2DAA with a Byte mode and implicit BP Word, preserving its callback save/pump/restore behavior and actual redraw binding. Probe: 95B, 27/27 shapes, 77/95 raw bytes, DS/call operands only. Locked build and 51 recovered-form checks pass. The parent keyboard body and live mode changes remain unfinished.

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
