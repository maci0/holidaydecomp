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
