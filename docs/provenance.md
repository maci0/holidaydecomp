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
