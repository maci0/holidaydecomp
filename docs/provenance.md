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

Merged into `integrate/all2` after work/hd-g04. Conflicts: `tools/gen_tree.py` method locals/bodies and the unit `uses` hook kept both lanes (G04 Auktion/Sabo entries plus G01 Hintergrund/DummyForm; WinTypes for unit 5 and Dialogs for unit 0); `tools/test_emit_chains.py` kept the merged G04 counts (969 covered, 20 pairs, 23 siblings); `tools/test_logical_segments.py` took G01's superset (typed constant-pool view test). The merged tree failed to compile because G04 retyped SEG24 entries (`Proc24_0116/05D6/07FA/08CB/19C0` to `(Pointer; var)`) and `AUKTION.Proc5_08AC` to `(Selector, Amount: LongInt)` while G01's DATEN callers passed split words. Rewrote those nine DATEN calls to the typed forms and dropped the unused `TPointerWords2`/`TWordPair2` local types. Native evidence: 2:1432 and 2:152D push `[bp+0Ch]`, `[bp+0Ah]`, then `les di,[bp+6]; push es; push di` (the typed form; the `Seg/Ofs` form emits a second `les`), and 2:3084 pushes each LongInt field after one address computation (`push es:[di+1Ah]; push es:[di+18h]`). `DATEN` calls to `Proc24_0958/0998` keep G01's function-pointer shortcut. Gate: `./build.sh`, `gen_tree.py --check`, unit tests with only the known native and status failures.
