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
