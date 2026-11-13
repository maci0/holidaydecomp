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

## 2026-11-12 - recover DARSTELL bitmap blit

Recovered 10:0002 through local views of existing storage and stock canvas/BitBlt calls. A full 114-byte probe comparison preserves constants and field offsets while excluding call fixups and DS placements. The broad shape comparison alone missed swapped raster-operation words; the stricter regression caught and corrected them. The ordinary build succeeds and contains the same complete masked body; no raw-match verdict is assigned. Kuna rejects the NE container.

## 2026-11-12 - recover menu forwards and accounting arithmetic

Recovered MENU 0BE9 (16 bytes) and 0123 (41 bytes), plus ABRECHNE 0829 (58 bytes), with complete retained-probe checks distinguishing excluded DS/call operands from literal constants, fields and stack cleanup. Both menu entry points remain unlinked in the ordinary build. Added no synthetic startup roots. Detailed scopes and commands are in findings.md.


## 2026-11-12 - withdraw the encoded coordinate binding

The iterated-data report was cross-checked: native DS:$12C0 has coordinate pairs in the logical expansion and unrelated values in the encoded stream. Withdrew 10:0002's DataVal.Pair12AA alias and restored its stub pending G04's loader fix and regeneration of logical storage. Its complete-body code-generation receipt remains evidence, but it does not establish a valid data operand. Other retained procedures do not read the encoded coordinate table.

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
