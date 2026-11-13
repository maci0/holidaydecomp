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
