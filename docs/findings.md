# Finding index

These records link concrete questions to current source and tests. They are scoped findings; the [status tracker](../STATUS.md) remains authoritative for stored progress and per-function verdict counts.

## Signed flag index

**Observation:** DATEN's `2:0x2AC7` and `2:0x2ADE` setters use a signed byte index, reflected by `A0: ShortInt` in [DATEN.PAS](../src/main/DATEN.PAS). The index selects a byte in `MAP.Pad651A`; the setters then refresh state through `Proc2_2AF5`.

The historical correction was from a mistaken zero-extension reading to `cbw`, which sign-extends AL. This establishes why Byte/Word are different candidates; it does not establish valid application index bounds or every callee's semantics.

## Self and Sender

**Observation:** Self and Sender occupy different far-pointer slots in the reviewed event families. [HIGHSCOR.PAS](../src/main/HIGHSCOR.PAS) includes PausebildClick forwarding Self, and the [form index](../src/main/forms/README.md) links each wired callback to its metadata address.

The recovered declaration and receiver use are source evidence. Correct native callee identity and the complete function's operands still need their own comparison; a matching push shape is insufficient.

## Empty callback frame

**Observation:** `TGeldmenuform.MenuImageMouseMove` remains semantically empty but declares `Reserved: Integer` to retain a two-byte local frame. See [GELD.PAS](../src/main/GELD.PAS) and the [recovered-form source tests](../tools/test_recovered_forms.py).

Empty source, empty native semantics and a frameless implementation are different claims. Removing the local can change bytes without adding behavior.

## Numeric volume

**Observation:** [SOUND.PAS](../src/main/SOUND.PAS), native `20:0x2453`, uses numeric LongInt state and the expression `X * $28F + (X * $28F) * $10000` before MMSYSTEM ordinal 416.

An earlier review mistakenly assumed the multiply helper's result was discarded between the first two calls. The corrected review tracked the live result; the second multiply consumes the first product. For X=1, the low-32 result is `0x028F028F`. This is arithmetic with wrapping semantics under the original settings, not pointer arithmetic.

[The native recovery test](../tools/test_native_recovery.py) checks the selected body/import family. This is not proof that the entire audio subsystem or all input ranges work.

## Close-handler ownership

**Observation:** THINTERG's close handler releases nine references through MAP's `ShutdownObjects` view, then writes `caFree` through Action. See [THINTERG.PAS](../src/main/THINTERG.PAS), [MAP.PAS](../src/main/MAP.PAS) and [recovered-form tests](../tools/test_recovered_forms.py).

The original reference sites and Action contract do not prove an original array name, concrete subclasses or allocation owner. Older notebooks that placed this array directly in THINTERG describe an earlier reconstruction; the current source is authoritative for present placement.

## Comment syntax control

**Reproduced:** the pinned Delphi 1 compiler rejects `//` and accepts brace comments. The [receipt](evidence/comment-syntax.json) records both control programs. [The generator](../tools/gen_tree.py) uses brace address comments; [the test](../tools/test_form_sources.py) prevents a return to incompatible syntax or invented helper addresses.

## Thinterg grid readers G5510 and G5514

**Candidate:** 0:0x3ED1 reads G5510 else 0, 0:0x3F15 reads G5514 else 0, Integer params and result. Shape F1 1.00 via byte_match probe; byte prefix 40 of 68. Same pattern as 3DC9 and 3E0D. Full byte identity needs data layout match.
## Baufen forwarders 1cff and 1d12

**Reproduced (shape):** Proc3_1CFF (3:0x1cff, 19 bytes) pushes 1, loads its far-pointer parameter at [bp+6] and forwards it to Proc3_11CE(1, A0); Proc3_1D12 (3:0x1d12, 17 bytes) forwards its far-pointer parameter to Proc3_1374(A0). Both byte_match probes reach shape F1 1.00 with all instructions agreeing; byte prefixes are 11/19 and 9/17 because the far-call operands differ between probe and original. Declarations use a single Pointer parameter, evidenced by les di,[bp+6] and retf 4; stack size is unchanged from the prior two-Word declarations. See src/main/BAUFEN.PAS and the generator rows in tools/gen_tree.py.

No raw byte verdict is claimed. Whole-build ne-compare and the native recovery suite still show the same pre-existing failures as the clean tree.
## Overview gate index

**Candidate:** 23:0x02e9 (Proc23_02E9) is the overview-map hit gate. Its body is the single Far1517(A0, A1, W0, W1, W2, W3) call over F20E at F213, A2 in UEBERMAP.PAS. A2 is signed: the original sign-extends it with cwde before shl ax, 3, and F213 takes the same cwde before imul ax, ax, 0xb0. The 0xb0 row stride and 8-byte cell stride fix the grid index as [F213, A2]. DCC pushes call arguments in source order, so the source spelling reproduces the original push run. The residual four-instruction difference is the les-reload class. This does not establish that the gate is byte-matched in the linked image.

## HIGHSCOR and START review, 2026-11-12

Reference SHA-256: `dfdfe07f7cc34cc1717c1a1419f2ab773a13d074e8bbcb0d33659c3e6575dd07`. Source baseline `af155c0`, compiler `rebrew/delphi:1.0-win16`, project `-$S-`, pinned frozen environment. Complete extents below use zero-based segment addresses. Source changes belong to `tools/gen_tree.py` and its two generated units; no new storage or native roots are introduced. Isolated probes establish code shape, not full-program linkage or operand identity.

Kuna NE control: `kuna decompile original/holiday.exe 0x80fb0 --addr --json` rejected this file with “Unknown MS-DOS file”; no functions were returned. Continue with the project NE disassembler.

Native baseline control: rebuilding unchanged `af155c0` and running `uv run --frozen python tools/run_tests.py test_native_recovery` reproduces seven assertion failures: menu receiver, both key/hide subtests, flag refresh `2ADE`/`2AF5`, volume `2453`/`254F`. These are baseline failures for these local inputs, beyond the single failure anticipated in the assignment. No fixes to other units are attempted.

### 8:0x0FB0, 13 bytes

Candidate `HIGHSCOR.Proc8_0FB0` clears words at DGROUP `660A` and `660C`, using word views at offsets 10 and 12 in existing `MAP.Pad6600`. This preserves the native near return and adds no allocation. The complete native body has seven instructions. `uv run --frozen python tools/byte_match.py --target 8:0x0fb0 --source .scratch/0fb0.pas --tag g07-0fb0` measured shape F1 0.93, an extra zeroing instruction, six common prefix bytes and no exact occurrence; the candidate is 15 bytes. Absolute data operands are wildcarded by this tool. `uv run --frozen python tools/regen_build_compare.py` builds successfully; whole files differ. The helper is private and has no new reachability root, so emitted linkage is unverified. Next: test an identifier-based word alias to retain AX between stores, then verify the eventual caller's emitted body.

### 8:0x154D, 23 bytes

Candidate `HIGHSCOR.Proc8_154D` writes bytes `6609 := 0`, `6608 := 2`, `6610 := 0` and calls the existing near `Proc8_0FB0`. Existing MAP storage is reused. `uv run --frozen python tools/byte_match.py --target 8:0x154d --source .scratch/154d.pas --tag g07-154d` measured eight of eight instructions agreeing, shape F1 1.00 and a 23-byte candidate; five common prefix bytes, zero exact occurrences. The tool excludes absolute data and call operands from shape. Full frozen rebuild succeeds and differs from the reference. The private callee's extra zeroing remains as recorded above. Next: establish retained caller linkage and check all three global displacements in the linked image.

### 11:0x0DB1, 60 bytes

Candidate `START.Proc11_0DB1(A0: Byte)` scans byte positions 2 through 8 at native base `0073`. Each equal byte receives the previous value of cell `0074`, then `0074` receives A0; there is no early exit. `POrder11(@DataVal.Pair0070[3])` is a view into existing storage, with index 1 at native `0074`. No allocation or external helper is introduced. Native `enter 2`, local byte at BP-1 and near `ret 2` are retained.

`uv run --frozen python tools/byte_match.py --target 11:0x0db1 --source .scratch/0db1-view.pas --tag g07-0db1-view` measures 21/21 instructions agreeing in shape, F1 1.00, 60 candidate bytes, 22 common prefix bytes, zero exact occurrences. Absolute data operands are wildcarded. The rejected direct `I + 3` spelling measured 66 bytes and shape F1 0.95 because DCC emitted two additions. An assert-based scratch check verified native cleanup/bounds and 768 byte-key/duplicate cases against first-match exchange semantics. Focused byte-match, patch-generator and form tests pass (48 tests). Full frozen build succeeds and whole files differ. Next: verify emitted linkage through the eight selection callbacks and resolve their dispatch records before changing their bodies.

START reorder source fingerprint: generator SHA-256 `3cf8d3c3579a112f1cfd30050bf7976c989978dc8f290277f35736943cfbe4fa`; generated START SHA-256 `37f8c7c666aadd68aa4bc07330f6207282756f7f10d7e9c753293ff1fa497f78`.

### START selection callback 11:0x0DED, 215 bytes

Candidate `Proc11_0DED` calls the near byte-reorder helper with 1, then forwards the four-byte value at receiver +17C and each of the seven nonselected rows at +23F7, +250F, +2627, +273F, +2857, +296F and +2A87 to `24:06FE`. All seven far targets resolve to that same native helper through `decompile.call_targets`; its own 39-byte body reads a receiver at BP+6, clears byte +10F when set and dispatches slot +14 with the four-byte value at BP+A, ending `retf 8`. Its unresolved near-dispatch reconstruction is separate from the caller ABI. `PRecP` is a view of the existing record behind `MAP.Pad66CA`, not storage.

`uv run --frozen python tools/byte_match.py --target 11:0x0ded --source .scratch/0ded-abi.pas --tag g07-0ded-abi` measures 62/62 instruction shapes, 215 candidate bytes, F1 1.00, six common prefix bytes, no exact occurrence. Call/data operands are excluded from shape. The initial probe omitted the two unused formal words and correctly failed the return comparison (213 bytes); restoring them restores native `retf 4`. Full build and 48 focused tests pass; whole images differ. Next: recover the other seven selection callbacks with this proven call shape, preserving their distinct row omissions.

Selection callback `11:0EC4` (215 bytes) recovered: reorder key 2, omit row `23F7`, reset rows 22DF, 250F, 2627, 273F, 2857, 296F, 2A87. Command: `uv run --frozen python tools/byte_match.py --target 11:0x0ec4 --source .scratch/0EC4.pas --tag g07-0ec4`. Result: 62/62 instruction shapes, F1 1.00, 215 candidate bytes; no raw byte equality. Native row offsets independently checked against the complete body. Frozen full build and 48 focused tests pass; external dispatch implementation remains separate.

Selection callback `11:0F9B` (215 bytes) recovered: reorder key 3, omit row `250F`, reset rows 22DF, 23F7, 2627, 273F, 2857, 296F, 2A87. Command: `uv run --frozen python tools/byte_match.py --target 11:0x0f9b --source .scratch/0F9B.pas --tag g07-0f9b`. Result: 62/62 instruction shapes, F1 1.00, 215 candidate bytes; no raw byte equality. Native row offsets independently checked against the complete body. Frozen full build and 48 focused tests pass; external dispatch implementation remains separate.

Selection callback `11:1072` (215 bytes) recovered: reorder key 4, omit row `2627`, reset rows 22DF, 23F7, 250F, 273F, 2857, 296F, 2A87. Command: `uv run --frozen python tools/byte_match.py --target 11:0x1072 --source .scratch/1072.pas --tag g07-1072`. Result: 62/62 instruction shapes, F1 1.00, 215 candidate bytes; no raw byte equality. Native row offsets independently checked against the complete body. Frozen full build and 48 focused tests pass; external dispatch implementation remains separate.

Selection callback `11:1149` (215 bytes) recovered: reorder key 5, omit row `273F`, reset rows 22DF, 23F7, 250F, 2627, 2857, 296F, 2A87. Command: `uv run --frozen python tools/byte_match.py --target 11:0x1149 --source .scratch/1149.pas --tag g07-1149`. Result: 62/62 instruction shapes, F1 1.00, 215 candidate bytes; no raw byte equality. Native row offsets independently checked against the complete body. Frozen full build and 48 focused tests pass; external dispatch implementation remains separate.

Selection callback `11:1220` (215 bytes) recovered: reorder key 6, omit row `2857`, reset rows 22DF, 23F7, 250F, 2627, 273F, 296F, 2A87. Command: `uv run --frozen python tools/byte_match.py --target 11:0x1220 --source .scratch/1220.pas --tag g07-1220`. Result: 62/62 instruction shapes, F1 1.00, 215 candidate bytes; no raw byte equality. Native row offsets independently checked against the complete body. Frozen full build and 48 focused tests pass; external dispatch implementation remains separate.

Selection callback `11:12F7` (215 bytes) recovered: reorder key 7, omit row `296F`, reset rows 22DF, 23F7, 250F, 2627, 273F, 2857, 2A87. Command: `uv run --frozen python tools/byte_match.py --target 11:0x12f7 --source .scratch/12F7.pas --tag g07-12f7`. Result: 62/62 instruction shapes, F1 1.00, 215 candidate bytes; no raw byte equality. Native row offsets independently checked against the complete body. Frozen full build and 48 focused tests pass; external dispatch implementation remains separate.

Selection callback `11:13CE` (215 bytes) recovered: reorder key 8, omit row `2A87`, reset rows 22DF, 23F7, 250F, 2627, 273F, 2857, 296F. Command: `uv run --frozen python tools/byte_match.py --target 11:0x13ce --source .scratch/13CE.pas --tag g07-13ce`. Result: 62/62 instruction shapes, F1 1.00, 215 candidate bytes; no raw byte equality. Native row offsets independently checked against the complete body. Frozen full build and 48 focused tests pass; external dispatch implementation remains separate.

### START full-record control and iterated DGROUP limitation

The full generated START source and all sibling Pascal units were copied locally to `.scratch/start-layout`. `uv run --frozen rebrew build delphi .scratch/start-layout/PROBE.DPR --output .scratch/start-layout/PROBE.EXE --work-dir .scratch/start-layout/dcc --dcc-args='-$S-'` compiled a setter against the actual `START.TRecP`, not a reduced record. Its 154-byte emitted body at segment 0 offset 2 stores the expected word pairs for F17C, F1F91, F20AB, F21C5, F22DF, F23F7, F250F, F2627, F273F, F2857, F296F and F2A87. An assert checks every one of these 24 displacements.

Coordinator warning: segment 34 is iterated NE data; encoded bytes must not be indexed as logical DGROUP. No new raw segment-34 values or VMT-derived type claims are made here. New aliases reuse existing storage and use addresses evidenced in instructions. Their placement and initial values remain subject to the pending loader correction owned elsewhere; instruction-shape agreement does not validate those data operands. In particular, file-path views at native 50BC/51E0 require a fresh logical-data audit after that fix.

### Runtime binding controls

Native System `33:20C4` is a 27-byte nil-check/destructor forwarder. The `TObject(...).Free` probe contains that complete body once, and `decompile.internal_call_address_targets` proves the recovered 22-byte wrapper calls it; all non-call wrapper bytes also agree. The earlier Pointer-value helper spelling emitted 25 bytes and was rejected; its best search hit was an unrelated library routine. Native System `33:019C` reads size at BP+6 and pointer words at BP+8/BP+A and ends `retf 6`, confirming the FreeMem call ABI; `33:0182` takes size at BP+6 and ends `retf 2`, confirming allocation. `33:15E7` copies a length-prefixed string with an explicit maximum and ends `retf 10`, confirming the 255-byte node payload copy. No original-source type name is inferred from those runtime bodies.

The node model is a 256-byte shortstring followed by a four-byte next pointer at +100, complete extent 104 bytes, evidenced independently by allocation size, next reads/writes and cleanup size. The lookup fallback is the complete code-segment shortstring at `8:1066`, `Fehler!!`; the rejected empty-string probe differed materially. Local declaration order controls the lookup's BP-2 count and BP-6 pointer. Native `32:0940` and `32:0983` use DOS INT 21h FindFirst/FindNext and put the name at record +1E; this matches the compiled TSearchRec control for the map-file loader.

HIGHSCOR `8:3DB1`: recovered candidate, 22 native bytes, 9/9 instruction shapes, F1 1.00 in probe `.scratch/3db1-free.pas`, command `uv run --frozen python tools/byte_match.py --target 8:0x3db1 --source .scratch/3db1-free.pas --tag g07-3db1-free`. Call/data operands excluded; no raw-byte verdict or new root. Generator SHA-256 `e96470d4683735dd6f68aab49364cde375da0ad9be2419ea0f5aebedc8084970`. Full frozen build and 48 focused tests pass; whole images differ.

HIGHSCOR `8:315C`: recovered candidate, 39 native bytes, 12/12 instruction shapes, F1 1.00 in probe `.scratch/315c.pas`, command `uv run --frozen python tools/byte_match.py --target 8:0x315c --source .scratch/315c.pas --tag g07-315c`. Call/data operands excluded; no raw-byte verdict or new root. Generator SHA-256 `d99c69a718affc6357867d1e552c63fffe4771651b59ecf6380202e48e6d287b`. Full frozen build and 48 focused tests pass; whole images differ.

**Candidate, measured:** complete native/candidate extents 198 bytes, 70/70
normalized instructions, shape F1 1.00, raw prefix 10/198; Forms -$S- probe.
Command: `uv run --frozen python tools/byte_match.py --target 24:0x01dc
--source .scratch/probe01dc.pas --tag g04-01dc --call 'Run(nil,B);'`.
The first layer is the 04ed rectangle transfer. The second bitmap-reference
pointer at +0f supplies the overlay. Its width is the low signed word of
`(LongInt(field+4) * LongInt(field+13)) div 100`. Native RTL 33:14a4 is the
32-bit product and 33:14e1 is signed division; both CPU branches and the 8086
fallback were read through their returns. The local absolute packed view keeps
+0b/+0f pointer-to-bitmap references and +13 LongInt; no new allocation.
Stock VCL/GDI providers are the same established family. Whole build and fifteen
patch-generator tests pass; metadata refreshed. Call operand differences
remain; no raw equality is claimed. Same reference hash as preceding receipts.

## 2026-11-12 - logical iterated NE segment bytes

**Reproduced:** the native DGROUP (zero-based segment 34, flags $0D59) stores
11,641 encoded bytes. Its repeated `(count:Word, size:Word, payload[size])`
records expand to **19,074 logical initialized bytes**. Reading DS offsets
against the encoded stream was wrong. `decompile.Image` now expands iterated
segments once using the existing NeImage segment inventory. The pinned Rebrew
`NeImage.seg_bytes` API explicitly returns physical bytes and is unchanged;
file comparison and relocation-block positions retain physical file scope.
The adapter rejects incomplete records and expansions beyond 64 KiB.

`uv run --frozen python -m unittest discover -s tools -p
'test_logical_segments.py'` passes both tests. The real-loader regression
asserts physical 11641 versus logical 19074, the VMT header at DS:1492
`0f 01 f1 fe 00 00 00 00`, and slot +8 at DS:149A, method offset $00B3.
Before expansion DS:149A contains `0d 44`; after expansion it contains `b3 00`.
A noniterated code segment is asserted unchanged; malformed payload/size tests
exercise the validation. Reference SHA-256 is
`dfdfe07f7cc34cc1717c1a1419f2ab773a13d074e8bbcb0d33659c3e6575dd07`.

Reran `tools/gen_data.py`, `tools/gen_pools.py`, `tools/gen_tables.py` with
`uv run --frozen python`. Data changes from 23 chunks / 11641 bytes to 38 chunks /
19074 bytes (the existing console chunk counter prints zero; counted through
`gen_data.chunks`). Pools stay 113 chains / 5074 bytes; tables stay 0 / 0.
Those generated asset-bearing outputs remain ignored. `./build.sh` succeeds:
329216-byte EXE, 193696 bytes code, 36978 bytes data. Loader receipt is local
`.scratch/logical-receipt.txt`; native test receipt `.scratch/native-logical-final.log`.

Reran all five native test methods after the fresh build. Their seven failing
subtests are exactly the unchanged baseline set: menu keyboard binding,
Kompass key handler, Fernseher hide handler, flag refresh 2ade/2af5,
volume/activation 2453/254f. **None now passes**, and none newly fails.
The change fixes logical data interpretation; it does not fix those separate
native reconstruction assertions. Existing allocation-policy interpretation
is retained; no claim about the complete runtime heap/stack extent is added.

## 2026-11-12 - internal far-call chain tails

**Reproduced:** `internal_call_address_targets` previously skipped a chain walk
whenever its head itself resolved as a CALL. For address-type 2 the stored
segment word is also the next chain link; resolving the head does not consume
the tail. Walk every type-2 chain through the existing validated chain helper.
Keep the direct type-3 offset/addend rule and direct-record precedence intact.
Each type-2 landing retains its own encoded offset word, not the head's offset.

`uv run --frozen python -m unittest discover -s tools -p
'test_internal_call_map.py'`: the new synthetic CALL-head/two-target test and
real-loader test failed before the fix (one missing mapping assertion and one
KeyError) and all six pass afterwards. The real test now resolves 24:0141 to
28:56AC and 24:010D to 24:005C from the native fixups. The synthetic case walks
a CALL head through a non-CALL word to a second CALL with a different offset.
Twelve `test_chained_head.py` tests also pass, including explicit direct-record
precedence, imports, bounds, cycles and zero-offset chains. Same reference hash
as the logical-segment receipt. This resolves call identities, not raw linkage
or function match verdicts.

HIGHSCOR `8:0FBD`: recovered candidate, 66 native bytes, 20/20 instruction shapes, F1 1.00 in probe `.scratch/0fbd-view.pas`, command `uv run --frozen python tools/byte_match.py --target 8:0x0fbd --source .scratch/0fbd-view.pas --tag g07-0fbd-view`. Call/data operands excluded; no raw-byte verdict or new root. Generator SHA-256 `011fc2dc6fcb4342e05b4ce46abb785032ebb43e07c923672f22573a125a579c`. Full frozen build and 48 focused tests pass; whole images differ.

HIGHSCOR `8:0FFF`: recovered candidate, 103 native bytes, 36/36 instruction shapes, F1 1.00 in probe `.scratch/0fff-view.pas`, command `uv run --frozen python tools/byte_match.py --target 8:0x0fff --source .scratch/0fff-view.pas --tag g07-0fff-view`. Call/data operands excluded; no raw-byte verdict or new root. Generator SHA-256 `68a5faf04868b678a9f8fb06b29504e631228f6cb76e9737d449804d2d35ebda`. Full frozen build and 48 focused tests pass; whole images differ.

HIGHSCOR `8:106F`: recovered candidate, 112 native bytes, 42/42 instruction shapes, F1 1.00 in probe `.scratch/106f-view.pas`, command `uv run --frozen python tools/byte_match.py --target 8:0x106f --source .scratch/106f-view.pas --tag g07-106f-view`. Call/data operands excluded; no raw-byte verdict or new root. Generator SHA-256 `a533cf23e7732a90024d1885b3c09f6de2b754ffdeebeec0e6a7a532789f60d6`. Full frozen build and 48 focused tests pass; whole images differ.

HIGHSCOR `8:10E5`: recovered candidate, 144 native bytes, 61/61 instruction shapes, F1 1.00 in probe `.scratch/10e5.pas`, command `uv run --frozen python tools/byte_match.py --target 8:0x10e5 --source .scratch/10e5.pas --tag g07-10e5`. Call/data operands excluded; no raw-byte verdict or new root. Generator SHA-256 `18e12026457c9be49df3261ee4fb9e4ad7d82efb2b771f8ba6cfe594a3d46390`. Full frozen build and 48 focused tests pass; whole images differ.

HIGHSCOR `8:24A8`: recovered candidate, 98 native bytes, 40/40 instruction shapes, F1 1.00 in probe `.scratch/24a8.pas`, command `uv run --frozen python tools/byte_match.py --target 8:0x24a8 --source .scratch/24a8.pas --tag g07-24a8`. Call/data operands excluded; no raw-byte verdict or new root. Generator SHA-256 `864c5fc347174e2c98164dc1009bcd1aa5d3f63b595a4d94bb46d8b70ea5396a`. Full frozen build and 48 focused tests pass; whole images differ.

HIGHSCOR `8:2517`: recovered candidate, 98 native bytes, 40/40 instruction shapes, F1 1.00 in probe `.scratch/2517.pas`, command `uv run --frozen python tools/byte_match.py --target 8:0x2517 --source .scratch/2517.pas --tag g07-2517`. Call/data operands excluded; no raw-byte verdict or new root. Generator SHA-256 `5958c663c23c57d427b9993238bf28e891135603e44989c0d6b8e19d02383808`. Full frozen build and 48 focused tests pass; whole images differ.

START `11:0CBB` (34 bytes) now hides the startup form, invokes the bound GFX shutdown procedure, and calls stock Application.Terminate. Its native `30:6F58` callee is a 14-byte zero-argument method forwarding zero to the quit-message import, ending retf 4. The existing same-offset stand-in is not used by this new body. Probe `.scratch/0cbb.pas` with byte_match target 11:0x0cbb/tag g07-0cbb measures 13/13 shapes, F1 1.00, 34 bytes, no exact occurrence. Full build and 48 focused tests pass. Call/data operands and emitted linkage remain separate from that shape result.

Mode callback `11:0CDD` (70 bytes) writes existing `DataVal.G008A := 0`, then resets rows 21C5, 20AB through the verified `24:06FE` ABI. `uv run --frozen python tools/byte_match.py --target 11:0x0cdd --source .scratch/0CDD.pas --tag g07-0cdd` measures shape F1 1.00 with native extent 70; call/data operands excluded, no raw byte verdict. Full build and 48 focused tests pass.

Mode callback `11:0D23` (71 bytes) writes existing `DataVal.G008A := 1`, then resets rows 1F91, 20AB through the verified `24:06FE` ABI. `uv run --frozen python tools/byte_match.py --target 11:0x0d23 --source .scratch/0D23.pas --tag g07-0d23` measures shape F1 1.00 with native extent 71; call/data operands excluded, no raw byte verdict. Full build and 48 focused tests pass.

Mode callback `11:0D6A` (71 bytes) writes existing `DataVal.G008A := 2`, then resets rows 21C5, 1F91 through the verified `24:06FE` ABI. `uv run --frozen python tools/byte_match.py --target 11:0x0d6a --source .scratch/0D6A.pas --tag g07-0d6a` measures shape F1 1.00 with native extent 71; call/data operands excluded, no raw byte verdict. Full build and 48 focused tests pass.

HIGHSCOR `8:0FB0`: recovered candidate, 13 native bytes, 7/7 instruction shapes, F1 1.00 in probe `.scratch/0fb0-head.pas`, command `uv run --frozen python tools/byte_match.py --target 8:0x0fb0 --source .scratch/0fb0-head.pas --tag g07-0fb0-head`. Call/data operands excluded; no raw-byte verdict or new root. Generator SHA-256 `f216d2710a107e51d7855773a53436516638be624b34c404c58946a4feb2027d`. Full frozen build and 48 focused tests pass; whole images differ.

HIGHSCOR `8:1175`: recovered candidate, 125 native bytes, 43/43 instruction shapes, F1 1.00 in probe `.scratch/1175-with.pas`, command `uv run --frozen python tools/byte_match.py --target 8:0x1175 --source .scratch/1175-with.pas --tag g07-1175-with`. Call/data operands excluded; no raw-byte verdict or new root. Generator SHA-256 `43213641e801f8ecb8f604844b2360821ee7d8b3cd8d7d7bda2067688ab59cc7`. Full frozen build and 48 focused tests pass; whole images differ.

### Date-menu editor keyboard callback, 8:0x0CD3

The native complete 60-byte body uses a far key pointer at BP+C and ends `retf 14`; the former parameterless published method was therefore wrong. The signature now uses the standard key event arguments. Enter calls the receiver-bound save action in mode 1 or load action in mode 0, then writes key FF. Other keys are untouched. The helpers still have unrecovered bodies; their argument grouping is now one four-byte pointer, evidenced by their own receiver accesses and cleanup. The event-role override changes the signature only and does not invent a form-stream binding.

Probe `uv run --frozen python tools/byte_match.py --target 8:0x0cd3 --source .scratch/0cd3-address.pas --tag g07-0cd3-address` measures 22/22 shapes, 60 bytes and F1 1.00. An address-of-dereference argument preserves native LES/push ES/push DI; the rejected plain Pointer argument emitted two memory pushes and 62 bytes. The committed native test fails against the former built callback, then passes against the fresh whole-program build: all 48 non-operand bytes agree, including key-pointer slot, control flow and complete return cleanup. Exactly twelve bytes are excluded: two far-call operands and two absolute mode displacements. This is not raw byte equality or proof of the still-empty action bodies.

Full regeneration/build/NE comparison succeeded after a transient 300-second Docker timeout under host load exceeding 400. The failed attempt left the old image; its test failure was not treated as a new compiled result. The successful retry passes 49 focused tests.

### Stricter probe control

`.scratch/audit-probes.py` reruns a stronger comparison over the retained isolated executables: it masks call targets and direct global-address operands, plus the explicitly identified indexed global base in 11:0DB1 and MOV DI address literals. It preserves record-field displacements, stack slots, constants, allocation sizes, branch bytes and cleanup; code-segment string contents are compared independently. All 25 reviewed probe bodies, including the editor callback, pass. This supplements shape F1, whose broad address wildcard alone cannot establish those operands. The 8:0FB0 head-pointer assignment now preserves all seven native instructions and the 13-byte extent; it supersedes the earlier 15-byte word-store candidate and its open zeroing question.

Full `make check` before the keyboard addition ran 130 tests with eight failures and one skip: seven native assertions independently reproduced on unchanged af155c0, plus the intentionally stale status receipt. Ruff passed. Metadata, form-source and documentation checks passed when run separately. No skipped test is counted as verified, and STATUS/status.json remain for coordinator regeneration.

HIGHSCOR `8:0180` forwards the native pointer at 6600 to 8:0F27. The shared forwarding control `.scratch/shared-controls/PROBE.DPR` was compiled once with `uv run --frozen rebrew build delphi .scratch/shared-controls/PROBE.DPR --output .scratch/shared-controls/PROBE.EXE --map .scratch/shared-controls/PROBE.MAP --work-dir .scratch/shared-controls/dcc --dcc-args="-$S-"`. Both 18-byte control functions match all 12 bytes outside their far-call target and direct global displacement. Native callee identities are independently established by the call map; the control tests only argument forwarding and cleanup. Main-tree regeneration/build and 48 focused tests pass; no raw-byte verdict or new root. The called action body is still unrecovered.

HIGHSCOR `8:02C8` forwards the native pointer at 6600 to 8:0E03. The shared forwarding control `.scratch/shared-controls/PROBE.DPR` was compiled once with `uv run --frozen rebrew build delphi .scratch/shared-controls/PROBE.DPR --output .scratch/shared-controls/PROBE.EXE --map .scratch/shared-controls/PROBE.MAP --work-dir .scratch/shared-controls/dcc --dcc-args="-$S-"`. Both 18-byte control functions match all 12 bytes outside their far-call target and direct global displacement. Native callee identities are independently established by the call map; the control tests only argument forwarding and cleanup. Main-tree regeneration/build and 48 focused tests pass; no raw-byte verdict or new root. The called action body is still unrecovered.

### Startup object release, 11:0x3B61, 412 bytes

Candidate `START.Proc11_3B61(P: PRecP)` frees F3460 first, then F180 through F1E4 in four-byte steps, exactly the native order. Each call uses inherited TObject.Free; no object allocation or guessed concrete subclass is introduced.

The shared control `.scratch/shared-controls/PROBE.DPR` uses field declarations in address order and call statements in native release order. Its complete 412-byte routine matches all 304 bytes outside the 27 far-call operands. An additional temporary program `.scratch/source-release-guard/PROBE.DPR` imports copies of the actual generated HIGHSCOR/START and their sibling units, and calls the two forwarders plus this release function to retain them. This is a probe root only; HOLIDAY.DPR is unchanged. Command: `uv run --frozen rebrew build delphi .scratch/source-release-guard/PROBE.DPR --output .scratch/source-release-guard/PROBE.EXE --work-dir .scratch/source-release-guard/dcc --dcc-args='-$S-'`.

The actual source guard also matches all 304 non-call bytes and all 27 call edges resolve to a complete 27-byte callee identical to native 33:20C4. This independently checks every field offset in the real TRecP, including F3460, and avoids relying on the broad field-address wildcard in shape F1. Its two forwarders also retain the twelve fixed bytes in their 18-byte bodies. Full main-tree build and 49 focused tests pass. No original linked provider, main-program retention of these private routines, raw byte equality, or complete game behavior is claimed.

### Shared cleanup binding correction, 8:0x310A

The existing candidate forwarded five object pointers to an empty Far20C4 placeholder. Its complete native 82-byte body has 29 instructions and calls the same Free routine for fields C88, 180, 184, 188 and 18C. The body now uses TObject.Free explicitly. This corrects an existing candidate; it is not an additional empty-body recovery.

A temporary root against the actual generated source was built with `uv run --frozen rebrew build delphi .scratch/source-cleanup-guard/PROBE.DPR --output .scratch/source-cleanup-guard/PROBE.EXE --work-dir .scratch/source-cleanup-guard/dcc --dcc-args='-$S-'`. All 62 bytes outside the five far-call operands match, and every call reaches the complete 27-byte body identical to native 33:20C4. Main-tree build and 49 focused tests pass. The obsolete placeholder is left in place because other units may resolve its exported name; no cross-unit removal is attempted. No original provider or linked placement is inferred from this control.

### Packed score table and sort, 8:0x1853, 777 bytes

The allocator at 8:3183 reserves 1252 hex bytes, exactly ten rows times seven entries times 43 hex bytes. Native entry fields are length-prefixed string[20] at 00 and 15, a signed LongInt at 2A, and string[20] at 2E; each packed entry is 67 bytes and each row 469 bytes. No original DATA bytes were used to infer this heap layout. The table view introduces no allocation.

The routine independently sorts seven columns in descending signed-value order with ten passes of nine adjacent comparisons. It swaps the LongInt, then strings at 00, 2E and 15, preserving the native order and each destination's twenty-character cap. A whole-record swap would also move unused string-tail bytes and would not reproduce the native write behavior. Locals preserve the native 10A frame: LongInt temporary, 256-byte string temporary, two Integer counters, and a ShortInt column counter. The unused receiver footprint remains four bytes. The save helper now groups its unused argument as one pointer, with the same cleanup.

The bounded control `.scratch/score-sort/PROBE.DPR` compiled through `rebrew build delphi` reproduces all 280 instruction shapes and all 699 bytes outside call/global operands. A second temporary root imports the actual generated source: `uv run --frozen rebrew build delphi .scratch/source-sort-guard/PROBE.DPR --output .scratch/source-sort-guard/PROBE.EXE --work-dir .scratch/source-sort-guard/dcc --dcc-args='-$S-'`. It independently reproduces the same 699 fixed bytes, including every stack slot, field displacement, loop edge, stride and allocation-related bound. All nine string-copy call edges reach the complete 36-byte body identical to native 33:15E7. Main-tree build and 49 focused tests pass. Data/call operands, private-routine retention in HOLIDAY.EXE, and whole-file agreement remain separate.

### Score insertion, 8:0x1BDF, 200 bytes

Recovered three by-value strings, a LongInt and a four-byte receiver, with the native 300 hex frame and retf 14 hex. The category is copied from the existing DataVal.Pair006E low-byte alias; no new DATA allocation or raw iterated-segment interpretation is used. Row 9 receives the signed score and three clipped string[20] fields, then calls the recovered sorter. The caller audit found no existing nonempty source caller.

The bounded control reproduces all 83 instruction shapes. A temporary root importing the actual generated source (`rebrew build delphi .scratch/source-insert-guard/PROBE.DPR --output .scratch/source-insert-guard/PROBE.EXE --work-dir .scratch/source-insert-guard/dcc --dcc-args='-$S-'`) verifies all 164 bytes outside direct call/global operands, including the three value-copy stack slots, signed column index and row stride. All three string-copy callees have the complete 36 bytes of native 33:15E7. Main-tree build and 49 focused tests pass. Global/call placement and whole-file identity remain unverified; no exact verdict is assigned.

### Pause close sequence, 8:0x3BAC, 72 bytes

Recovered Hide, signed mode flag 1, the existing zero-argument restoration helper, field-180 TObject.Free, main-control SetFocus, the existing refresh helper, and Close, preserving the native order. Read complete native callees 2:2ADE (23 bytes, signed-byte argument, retf 2), 2:29CC (64 bytes, no arguments), 4:24B7 (23 bytes, no arguments), and 30:54BD (242 bytes, receiver only). The stock focus method compiles to the native indirect slot 78; this establishes the called interface, not the concrete object's VMT contents. Existing callers 3BF4/3C05 already forward a pointer and require no change.

The standalone control has 26/26 shapes and 72 bytes. The temporary actual-source root `.scratch/source-pause-guard/PROBE.EXE` checks every one of 46 non-operand bytes, including field 180 and virtual slot 78. Main-tree build and 49 focused tests pass. The existing 2:29CC body remains empty outside this lane; global/call placement, concrete dispatch target and complete game behavior are not established.

### Score form enable/hide, 8:0x1B5C

The native 73-byte routine enables the control at logical 6EEE, clears byte C8C and enables 6EDC when that byte was set, disables 6EE0, then hides its receiver. The record adds a view of C8C immediately after the already evidenced C88 pointer; no storage is allocated. The native SetEnabled callee reads a byte argument, updates field 2A and returns six bytes; Hide takes only the receiver. Existing local callers were empty and are handled next.

The retained candidate is 76 bytes/28 instructions against native 73/27, shape F1 0.98 (`tools/byte_match.py --target 8:0x1b5c --source .scratch/1b5c-typed.pas --tag g07-1b5c-typed`). It reloads the unchanged receiver immediately before clearing C8C; the only control-flow difference is the corresponding three-byte branch adjustment. The with-record alternative added a frame and measured F1 0.95, so it was rejected. The actual-source probe `.scratch/source-score-hide-guard/PROBE.EXE` verifies all 54 fixed bytes after explicitly accounting for that reload and branch adjustment; call/global operands remain excluded. Main-tree build and 49 focused tests pass. This is a behaviorally equivalent source candidate, not a byte match.

### Score close forwarder, 8:0x1BA5

The complete native 29-byte body forwards the global 6EE0 receiver to 8:1B5C, then 8:310A, preserving its unused four-byte argument footprint. Both callees have now been recovered; the hide callee retains its documented extra reload. An actual-source temporary root `.scratch/source-1BA5-guard/PROBE.EXE` agrees in all 17 bytes outside the two calls and two global operands, including register-form pointer pushes and retf 4. Main-tree build and 49 focused tests pass. No linked placement or raw-byte verdict is claimed.

### Score close forwarder, 8:0x1BC2

The complete native 29-byte body forwards the global 6EE0 receiver to 8:1B5C, then 8:310A, preserving its unused four-byte argument footprint. Both callees have now been recovered; the hide callee retains its documented extra reload. An actual-source temporary root `.scratch/source-1BC2-guard/PROBE.EXE` agrees in all 17 bytes outside the two calls and two global operands, including register-form pointer pushes and retf 4. Main-tree build and 49 focused tests pass. No linked placement or raw-byte verdict is claimed.

### Four-line hint loader, 8:0x34AF

Recovered the 140-byte routine: Assign with the existing logical-4E74 prefix view plus code-embedded `WasNun.txt`, Reset, four ReadLn/string assignments into the 400-hex-byte buffer at receiver+282, then Close, with native I/O checking disabled. The allocator at 355F and release at 372C corroborate the four 256-byte strings. Locals reproduce the 302-hex frame: ShortInt loop counter, Text record, string and implicit concatenation temporary. Complete native runtime entries were read: Assign consumes eight bytes, Reset/Close four; ReadString consumes the destination/cap only, leaving the Text pointer for ReadLn. The separate pending pointer explains the two-call ReadLn emission.

`tools/byte_match.py --target 8:0x34af --source .scratch/34af.pas --tag g07-34af` measures 53/53 shapes and 140 bytes. The actual-source root `.scratch/source-hint-guard/PROBE.EXE` verifies all 104 bytes outside call/global/literal-address operands and separately verifies the entire length-prefixed filename. Main-tree build and 49 focused tests pass. The prefix's original value and placement are not inferred from encoded DGROUP bytes; no whole-image or runtime file-I/O verification is claimed.

### Clear one score column, 8:0x1CA7

Recovered ten row updates in the signed selected category: zero LongInt then empty strings at 00, 15 and 2E, save through 2517, then forward to the existing 1D49 renderer. Clearing only each string's length preserves unused tails, matching the native writes. The renderer's own receiver reads and retf 4 were checked; its body remains unrecovered, so this does not establish the complete visible refresh.

The bounded probe `.scratch/1ca7.pas` measures 55/55 shapes and 158 bytes with tools/byte_match.py. The actual-source root `.scratch/source-score-clear-guard/PROBE.EXE` checks all 130 non-operand bytes, including every signed index, stride, field displacement, loop edge and zero-width store. Main-tree build and 49 focused tests pass. Global/call placement and the rendering dependency remain open; no exact verdict is assigned.

### Sixteen highscore text rows, 8:0x284C

Recovered all sixteen explicit ReadLn/string assignments into the 1000-hex-byte heap buffer, preserving native order, temporary strings and the IOResult read before Close. The filename `highscor.txt` comes from code bytes, while the prefix is only a view over existing logical-4E74 storage. Text, string, Integer status and the implicit concatenation temporary reproduce the native 302-hex frame. The receiver is unused and retains four-byte cleanup. The already-read runtime entries establish the pending Text pointer across the ReadString/ReadLn pair.

The bounded control `.scratch/284c.pas` measures 315/315 instruction shapes and 856 bytes. The actual-source root `.scratch/source-score-text-guard/PROBE.EXE` verifies all 604 non-operand bytes and the full length-prefixed filename. Main-tree build and 49 focused tests pass. Original prefix contents, native DATA placement, runtime file I/O and whole-image identity remain unverified.

### Score buffer allocation, 8:0x3183

Recovered GetMem for 1000 and 1252 hex bytes into the existing 6EEA and 6EE4 pointer views, followed by receiver forwarding to the recovered text and binary loaders. Their own bodies establish unused four-byte receiver footprints, so 24A8 now groups its existing two unused words as a pointer. No new storage or new nonempty caller is introduced. The native GetMem entry takes a size word and returns AX:DX; Delphi's intrinsic emits the matching direct stores.

The bounded control `.scratch/3183.pas` measures all 20 shapes and the native 57-byte extent. The actual-source root `.scratch/source-score-alloc-guard/PROBE.EXE` checks all 33 bytes outside direct calls/global operands, including allocation sizes, pointer-store order, receiver pushes and cleanup. Main-tree build and 49 focused tests pass. Original data/call placement and runtime loading remain unverified.

### Startup text resources, 11:0x1ED0, 1968 bytes

Recovered forty sequential ReadLn operations from code-embedded Start.txt and szenario.txt, including two intentionally discarded lines, thirty receiver strings and eight existing global string views in MAP.Pad66CA. The field view is built from native destination displacements; each full 256-byte string and every gap is explicit, with no new allocation. Original prefix/global contents are not inferred from encoded DATA bytes. Text, string and the implicit concatenation temporary reproduce the 300-hex frame. Both files retain native unchecked I/O and Close order. No existing nonempty source caller required adaptation.

`tools/byte_match.py --target 11:0x1ed0 --source .scratch/1ed0.pas --tag g07-1ed0` measures 743/743 instruction shapes and 1968 bytes. The actual-source root `.scratch/source-start-text-guard/PROBE.EXE` independently verifies all 1432 non-operand bytes, including all thirty field destinations, both discarded reads and every stack slot. Both complete length-prefixed filenames are checked separately. Main-tree build and 49 focused tests pass. Call/global placement, file contents, runtime I/O and whole-image identity remain unverified.

### Help bitmap setup, 8:0x3D02

Recovered bitmap creation, Help.bmp loading through the native Pascal-string prefix view, image Top/Left/Width/Height setup, form sizing and Show. The image pointer at 17C and bitmap at 180 are typed views only. The source caller audit found no existing nonempty caller. Native constructor 28:535A consumes the hidden allocation flag and class pointer; the class-literal selector chain resolves to segment 28, offset 083F. That code-resident VMT has its class-name pointer at 827 pointing to the length-prefixed TBitmap name at 887. No DGROUP value was used for that class identity. Native control setters were read completely and confirm Top, Left, Width and Height ordering.

The standalone control measures 67/67 shapes and 175 bytes. The first actual-source guard exposed the existing MAP.G4F98 character-array declaration: it emitted an extra push 4 and selected the array-to-string runtime. Viewing that existing storage as the native Pascal string removes the conversion. The corrected actual-source root `.scratch/source-help-guard/PROBE.EXE` checks all 127 non-address bytes plus the complete code filename. Its stock bitmap constructor also agrees in all 69 of 91 bytes outside calls, globals and class-address operands. Main-tree build and 49 focused tests pass. Address placement and runtime asset loading remain unverified.

### Temporary logical DATA control for startup dispatch

The public data-dispatch command returned no candidates for this target. An ignored, bounded experiment expands the 11641 stored DATA bytes to 19074 logical bytes and walks the existing NE selector fixup records against those logical bytes. It leaves the loader untouched. Constructor 11:37EA uses near VMT 1492 for the embedded 2B9F object. Logical VMT slot 14 resolves to 2:152D (68 bytes, retf 8); slot 18 resolves to 24:011D (100 bytes, retf 12). Both complete callee bodies were read, including the latter's dereference of the bitmap-pointer argument. These establish the image-pointer plus receiver, and image-pointer plus bitmap-address plus receiver contracts. Raw encoded offset 1492 is not used as a VMT.

### Scenario selection 1, 11:0x14A5

Recovered flag 1, five row resets omitting row 2CAE, the selected scenario label, and redraw through virtual slots 18 then 14 of the embedded 2B9F object. The logical-DATA/constructor evidence above resolves those slots to complete native callees 24:011D and 2:152D. Slot5 in the existing object view now has its evidenced two-pointer signature; no existing caller used that method. The earlier Slot2/Slot3 names do not denote these native slots and are not used in this body.

The actual-source temporary root `.scratch/source-14A5-guard/PROBE.EXE` agrees in all 193 of 223 bytes outside direct call/global operands. The virtual slot numbers, every field displacement, frame slot and flag value remain unmasked. Main-tree build and 49 focused tests pass. Original VMT installation and data/call placement in the rebuilt game remain separate; no exact verdict or new game root is added.

### Scenario selection 2, 11:0x1584

Recovered flag 2, five row resets omitting row 2DC8, the selected scenario label, and redraw through virtual slots 18 then 14 of the embedded 2B9F object. The logical-DATA/constructor evidence above resolves those slots to complete native callees 24:011D and 2:152D. Slot5 in the existing object view now has its evidenced two-pointer signature; no existing caller used that method. The earlier Slot2/Slot3 names do not denote these native slots and are not used in this body.

The actual-source temporary root `.scratch/source-1584-guard/PROBE.EXE` agrees in all 193 of 223 bytes outside direct call/global operands. The virtual slot numbers, every field displacement, frame slot and flag value remain unmasked. Main-tree build and 49 focused tests pass. Original VMT installation and data/call placement in the rebuilt game remain separate; no exact verdict or new game root is added.

### Scenario selection 3, 11:0x1663

Recovered flag 3, five row resets omitting row 2EE2, the selected scenario label, and redraw through virtual slots 18 then 14 of the embedded 2B9F object. The logical-DATA/constructor evidence above resolves those slots to complete native callees 24:011D and 2:152D. Slot5 in the existing object view now has its evidenced two-pointer signature; no existing caller used that method. The earlier Slot2/Slot3 names do not denote these native slots and are not used in this body.

The actual-source temporary root `.scratch/source-1663-guard/PROBE.EXE` agrees in all 193 of 223 bytes outside direct call/global operands. The virtual slot numbers, every field displacement, frame slot and flag value remain unmasked. Main-tree build and 49 focused tests pass. Original VMT installation and data/call placement in the rebuilt game remain separate; no exact verdict or new game root is added.

### Scenario selection 4, 11:0x1742

Recovered flag 4, five row resets omitting row 2FFC, the selected scenario label, and redraw through virtual slots 18 then 14 of the embedded 2B9F object. The logical-DATA/constructor evidence above resolves those slots to complete native callees 24:011D and 2:152D. Slot5 in the existing object view now has its evidenced two-pointer signature; no existing caller used that method. The earlier Slot2/Slot3 names do not denote these native slots and are not used in this body.

The actual-source temporary root `.scratch/source-1742-guard/PROBE.EXE` agrees in all 193 of 223 bytes outside direct call/global operands. The virtual slot numbers, every field displacement, frame slot and flag value remain unmasked. Main-tree build and 49 focused tests pass. Original VMT installation and data/call placement in the rebuilt game remain separate; no exact verdict or new game root is added.

### Scenario selection 5, 11:0x1821

Recovered flag 5, five row resets omitting row 3116, the selected scenario label, and redraw through virtual slots 18 then 14 of the embedded 2B9F object. The logical-DATA/constructor evidence above resolves those slots to complete native callees 24:011D and 2:152D. Slot5 in the existing object view now has its evidenced two-pointer signature; no existing caller used that method. The earlier Slot2/Slot3 names do not denote these native slots and are not used in this body.

The actual-source temporary root `.scratch/source-1821-guard/PROBE.EXE` agrees in all 193 of 223 bytes outside direct call/global operands. The virtual slot numbers, every field displacement, frame slot and flag value remain unmasked. Main-tree build and 49 focused tests pass. Original VMT installation and data/call placement in the rebuilt game remain separate; no exact verdict or new game root is added.

### Scenario selection 6, 11:0x1900

Recovered flag 6, five row resets omitting row 3230, the selected scenario label, and redraw through virtual slots 18 then 14 of the embedded 2B9F object. The logical-DATA/constructor evidence above resolves those slots to complete native callees 24:011D and 2:152D. Slot5 in the existing object view now has its evidenced two-pointer signature; no existing caller used that method. The earlier Slot2/Slot3 names do not denote these native slots and are not used in this body.

The actual-source temporary root `.scratch/source-1900-guard/PROBE.EXE` agrees in all 193 of 223 bytes outside direct call/global operands. The virtual slot numbers, every field displacement, frame slot and flag value remain unmasked. Main-tree build and 49 focused tests pass. Original VMT installation and data/call placement in the rebuilt game remain separate; no exact verdict or new game root is added.

### Byte-valued startup selection, 11:0x016F

Recovered a raw byte read at input+2C into logical 1478, its incremented byte at 1479, image/bitmap redraw, IntToStr conversion and text update at EAC, then redraw. The input is a minimum byte view; a TControl.Tag control was rejected because the compiler correctly places Tag at C, not the native 2C. Constructor 11:3318 installs the same logical VMT 1492 at EA1, corroborating both verified virtual-call contracts. Native 32:0764 was read completely: its four-byte cleanup leaves the hidden result pointer for the following string copy, matching the stock IntToStr expression.

The actual-source root `.scratch/source-selection-byte-guard/PROBE.EXE` verifies all 109 of 137 non-operand bytes, including the raw byte width, increment, hidden-result stack flow and virtual slots 18/14. Main-tree build and 49 focused tests pass. Original data/call placement and complete game behavior remain unverified.

### Startup acceptance, 11:0x021A

Recovered copies of receiver string 3475 into the existing logical 0102 and 0A02 views, Hide, the timer-associated LongInt counter at C set to 1000, byte 190 clear, Boolean 191 from the 6ECE flag, timer Interval 1 and Enabled true. Complete native setters 27:125E and 27:123D distinguish the word interval at 1C from the byte enable field at 1A. The P6456 view extends only through the two evidenced flag bytes. No nonempty source caller needed adjustment.

The actual-source root `.scratch/source-start-accept-guard/PROBE.EXE` checks all 108 of 150 non-operand bytes, including both flag widths and the compare-to-Boolean branch sequence. Main-tree build and 49 focused tests pass. The native 255-character copy into 0102 spans the existing DataVal page split between Buf0102 and Data0200; these are raw page views, not evidence of a shorter native string capacity. Original logical DATA layout/contents and runtime timer behavior remain unverified, as does whole-image identity.

### Date menu hide cleanup, 8:0x1525

Recovered the scroll destructor with zero disposal flag, global 6604 TObject.Free, then the existing 2:29CC restoration helper. Native 24:039D was read completely: its receiver is four bytes and cleanup six including the hidden flag, and it releases the 6400-hex row buffer. The existing SEG24 export groups those six bytes as three Words. This lane keeps that export and passes the equivalent flag/segment/offset values. An immediate procedure-type call cast is rejected by Delphi 1, so it is not used. Both external helper bodies remain unrecovered in this checkout.

The retained published method is 39 bytes/15 instructions against native 40/16, shape F1 0.84. Explicit push 0 replaces xor ax/ push ax; the segment push precedes the DI-only 293 offset addition. Those commute without changing any argument. A free-procedure control redundantly reloaded the pointer and was 42 bytes; the actual method's implicit Self enables the compiler's reuse. The actual-source root `.scratch/source-date-hide-guard/PROBE.EXE` checks all 25 non-operand bytes after explicitly modeling only these two known differences. Main-tree build and 49 focused tests pass. This is a behaviorally correct caller candidate with a recorded code-generation gap, not a native byte match or complete runtime cleanup.

### File-list scrolling, 8:0x0244 (2026-11-13)

The complete native predicates 24:03CC and 24:03E7 establish signed Position > 1 and Position <= Count - visible-lines checks, respectively. The callback changes Position only when permitted, then dispatches the redraw through near VMT slot 14. Logical VMT 178A, installed at receiver+293 by the FormShow constructor call, resolves that slot to native 2:1838. Its complete 225-byte body confirms image pointer plus receiver and retf 8.

A with-record view reproduces the native retained DI/ES base and four-byte hidden pointer frame. The explicit local-pointer alternative was six bytes longer and is rejected. The unconstructed object view reserves the earlier virtual slots; its four support bodies have no native identities, no constructor installs their VMT, and the control links none of those bodies. The actual-source root `.scratch/source-0244-guard/PROBE.EXE` verifies all 58 of 66 non-operand bytes, including the signed-position field, predicate branch and virtual slot. Main-tree build and 49 focused tests pass. Original VMT installation/data placement and the external renderer body remain outside this caller measurement.

### File-list scrolling, 8:0x0286 (2026-11-13)

The complete native predicates 24:03CC and 24:03E7 establish signed Position > 1 and Position <= Count - visible-lines checks, respectively. The callback changes Position only when permitted, then dispatches the redraw through near VMT slot 14. Logical VMT 178A, installed at receiver+293 by the FormShow constructor call, resolves that slot to native 2:1838. Its complete 225-byte body confirms image pointer plus receiver and retf 8.

A with-record view reproduces the native retained DI/ES base and four-byte hidden pointer frame. The explicit local-pointer alternative was six bytes longer and is rejected. The unconstructed object view reserves the earlier virtual slots; its four support bodies have no native identities, no constructor installs their VMT, and the control links none of those bodies. The actual-source root `.scratch/source-0286-guard/PROBE.EXE` verifies all 58 of 66 non-operand bytes, including the signed-position field, predicate branch and virtual slot. Main-tree build and 49 focused tests pass. Original VMT installation/data placement and the external renderer body remain outside this caller measurement.

### Loading-form launch, 11:0x0C7D (2026-11-13)

Recovered startup disable, TLadenForm.Create(Application), storage into existing MAP.G6ED0, then the native loading-form initializer. The class literal selector chain resolves to code segment 7, VMT 3598; its name pointer at VMT-24 resolves to the length-prefixed TLadenForm at 3614. This is the existing KOMPASS class, not a newly invented form. Native 30:24BA confirms owner/hidden allocation flag/class receiver and ten-byte cleanup. The complete 692-byte 7:3B46 body confirms receiver accesses and four-byte cleanup; its source body remains empty outside this lane.

The retained candidate is 66 bytes versus native 62, shape F1 0.98. The existing KOMPASS helper declaration groups its receiver as two Words, so the caller passes segment then offset and reloads the same global pointer once. The actual-source root `.scratch/source-load-form-guard/PROBE.EXE` verifies all 36 non-address bytes after explicitly accounting for that reload. Main-tree build and 49 focused tests pass. Original class/data/call placement and runtime form initialization are not verified; this is not a byte match.

### Signed menu rectangle test, 8:0x02DA (2026-11-13)

Recovered the private near Boolean function with two signed coordinates and a ShortInt table index. The four signed word fields at logical 1812/1814/1816/1818 feed the existing 6:1517 inclusive rectangle predicate. Its complete native 53-byte body establishes signed comparisons and twelve-byte cleanup. The table view covers twenty rows observed in native menu callers, including index 19; it allocates no storage and does not claim the complete native allocation extent. Current extracted DATA contains encoded iterated bytes, so neither rectangle values nor a complete extent are inferred from those bytes.

The actual-source temporary root `.scratch/source-bounds-guard/PROBE.EXE` agrees in all 65 of 77 non-operand bytes, preserving the near six-byte return and Boolean result slot. Four indexed table operands must share one common placement delta, so field identities 0/2/4/6 remain checked rather than independently wildcarded. The actual called rectangle predicate agrees in all 53 bytes without masking. Only the ignored copy of HIGHSCOR receives an initialization root to retain this private routine; the game gains no root. Main-tree build and 49 focused tests pass. Native table values, placement and whole-image identity remain separate.

### Menu text offset 2/1, 8:0x0460 (2026-11-13)

Recovered the signed table index, by-value string and four-byte receiver. The string retains the native thirteen-instruction copy into a 100-hex frame. The existing 6:23D3 signature accepts the image pointer, font 9, rectangle fields plus offsets 2/1, field-4 minus field-0 width, flags 1/1 and the copied string. No existing nonempty source caller required adaptation.

The actual-source root `.scratch/source-0460-guard/PROBE.EXE` verifies all 109 of 121 non-operand bytes. Four indexed table fields share a required common placement delta; their relative identities and every arithmetic constant remain checked. Main-tree build and 49 focused tests pass. Native rectangle values, call/data placement and runtime rendering remain unverified; no exact verdict is assigned.

### Menu text offset 3/2, 8:0x03E5 (2026-11-13)

Recovered the signed table index, by-value string and four-byte receiver. The string retains the native thirteen-instruction copy into a 100-hex frame. The existing 6:23D3 signature accepts the image pointer, font 9, rectangle fields plus offsets 3/2, field-4 minus field-0 width, flags 1/1 and the copied string. No existing nonempty source caller required adaptation.

The actual-source root `.scratch/source-03E5-guard/PROBE.EXE` verifies all 111 of 123 non-operand bytes. Four indexed table fields share a required common placement delta; their relative identities and every arithmetic constant remain checked. Main-tree build and 49 focused tests pass. Native rectangle values, call/data placement and runtime rendering remain unverified; no exact verdict is assigned.

### Menu rectangle restore, 8:0x0327 (2026-11-13)

Recovered source bitmap and destination image canvas handles, then BitBlt with the indexed signed rectangle, inclusive width/height increments, matching source origin and raster operation 00CC0020. Native NE import chains bind 8:03DC to GDI ordinal 34; the stock WinProcs.BitBlt call binds the same ordinal in the actual-source control. The import unit is visible only to HIGHSCOR's implementation. The two word locals preserve source/destination handle order and the native four-byte frame. Existing empty callers require no adaptation beyond the recovered byte-index/pointer signature.

The actual-source root `.scratch/source-blit-guard/PROBE.EXE` verifies all 152 of 190 non-operand bytes, including all eight rectangle field uses with one required common placement delta. Both calls to the stock handle getter agree in 41 of its 45 bytes, excluding only its direct helper-call operand; its virtual slot 10, word field 4 and four-byte cleanup are unmasked. Main-tree build and 49 focused tests pass. Rectangle values, linked placement and actual drawing remain unverified; no byte-match status is assigned.

### Bitmap dialog opening, 8:0x38A1 (2026-11-13)

Recovered initializer forwarding, image Canvas.Draw of bitmap 286, embedded widget Show through slot C, empty title update and form Show. Logical VMT 3E4E has instance size 23 and slot C resolves to the already-read 24:00BA body, confirming image pointer plus receiver. The unconstructed dispatch view now types that previously reserved slot accordingly. Initializer 355F retains its four-byte receiver footprint but its body remains unrecovered.

The retained candidate is 116 bytes versus native 110, shape F1 0.95. Two extra receiver reloads occur between field reads with no intervening call or mutation. A stronger typed record and image parameter produced identical code, so that extra type was rejected. The actual-source root `.scratch/source-whatnow-guard/PROBE.EXE` verifies all 94 non-address bytes after explicitly accounting for those reloads, including virtual slot C and the complete empty string literal. Main-tree build and 49 focused tests pass. This is a caller candidate with a code-generation gap; initializer completion, data placement and runtime opening remain unverified.

### Menu captions, 8:0x11F2 (2026-11-13)

Recovered the native caption mapping 8/7, 10/8, 13/9, 15/10, 19/3 and 17/4 (menu index/text row). Text is an existing far pointer at logical 734E, viewed through MAP.Pad734E without allocating storage; 256-byte row stride follows the string arguments to the recovered 0460 body. 11F2 draws every caption plus text row 6 in rectangle row 2; 04D9 restores the rectangle and selects one caption with the native sparse case order.

The actual-source root `.scratch/source-11F2-guard/PROBE.EXE` agrees in all 140 of 190 non-operand bytes. The constant rectangle operands in 11F2 share one required placement delta, preserving their relative field identities. String row offsets, case values, receiver pushes and cleanup remain unmasked. Main-tree build and 49 focused tests pass. The text allocation extent/contents, data/call placement and actual rendering remain unverified.

### Menu captions, 8:0x04D9 (2026-11-13)

Recovered the native caption mapping 8/7, 10/8, 13/9, 15/10, 19/3 and 17/4 (menu index/text row). Text is an existing far pointer at logical 734E, viewed through MAP.Pad734E without allocating storage; 256-byte row stride follows the string arguments to the recovered 0460 body. 11F2 draws every caption plus text row 6 in rectangle row 2; 04D9 restores the rectangle and selects one caption with the native sparse case order.

The actual-source root `.scratch/source-04D9-guard/PROBE.EXE` agrees in all 163 of 203 non-operand bytes. The constant rectangle operands in 11F2 share one required placement delta, preserving their relative field identities. String row offsets, case values, receiver pushes and cleanup remain unmasked. Main-tree build and 49 focused tests pass. The text allocation extent/contents, data/call placement and actual rendering remain unverified.

### Intentional native no-op, 8:0x1564 (2026-11-13)

The complete native body is seven bytes: frame entry/leave and retf 4. The existing empty Pascal body is correct. A temporary root `.scratch/native-noop-control/PROBE.EXE` calls this exact source symbol; its resolved NE call target agrees in all seven bytes without masking. All four tested symbols retain distinct compiled targets. No added behavior or source change is needed. This control establishes body agreement, not original linked placement or a new managed verdict.

### Intentional native no-op, 8:0x156B (2026-11-13)

The complete native body is seven bytes: frame entry/leave and retf 4. The existing empty Pascal body is correct. A temporary root `.scratch/native-noop-control/PROBE.EXE` calls this exact source symbol; its resolved NE call target agrees in all seven bytes without masking. All four tested symbols retain distinct compiled targets. No added behavior or source change is needed. This control establishes body agreement, not original linked placement or a new managed verdict.

### Intentional native no-op, 11:0x02B0 (2026-11-13)

The complete native body is seven bytes: frame entry/leave and retf 4. The existing empty Pascal body is correct. A temporary root `.scratch/native-noop-control/PROBE.EXE` calls this exact source symbol; its resolved NE call target agrees in all seven bytes without masking. All four tested symbols retain distinct compiled targets. No added behavior or source change is needed. This control establishes body agreement, not original linked placement or a new managed verdict.

### Intentional native no-op, 11:0x1A29 (2026-11-13)

The complete native body is seven bytes: frame entry/leave and retf 8. The existing empty Pascal body is correct. A temporary root `.scratch/native-noop-control/PROBE.EXE` calls this exact source symbol; its resolved NE call target agrees in all seven bytes without masking. All four tested symbols retain distinct compiled targets. No added behavior or source change is needed. This control establishes body agreement, not original linked placement or a new managed verdict.

### Map-loading action, 8:0x0F27 (2026-11-13)

Recovered signed selection checks, busy cursor, 2:26EA, prefix plus selected map name plus code-embedded .map, the existing HAUS loader, cursor reset, 2:26FA and unconditional BringToFront. The complete 405-byte 9:2A19 body copies a by-value string and returns four bytes; its current public source declaration instead groups those bytes as two Words. A local far procedure-variable view preserves the verified string ABI without editing HAUS. Delphi 1 rejects the direct procedure-type cast. The initializer uses @@Load, the storage address; the single-@ experiment dereferenced an uninitialized code pointer and was rejected without execution. Generated stores to BP-4/BP-2 and the subsequent indirect call are checked.

The retained candidate is 156 bytes/53 instructions with a 104-hex frame versus native 137 bytes/100-hex frame, native shape F1 0.91. The extra local code pointer and receiver reloads are recorded gaps. The explicit local-string/segment-offset alternative was 169 bytes with a 200-hex frame and was rejected. An actual-source root `.scratch/source-map-load-guard/PROBE.EXE` agrees with the reviewed control in 112 fixed bytes, and independently checks the complete .map literal and safe local initialization. This is control agreement, not 112 native matching bytes. Main-tree build and 49 focused tests pass. Shared loader/restoration implementations, data placement and actual map loading remain unverified.

### File-list selection callback, 8:0x0192 (2026-11-13)

Recovered the fourteen-byte Boolean callback ABI and the 24:0431 hit/selection operation. Its complete native body accepts the two coordinate words, event byte, image word pair and receiver pointer, returning a Boolean. On a hit the callback returns true, copies a valid selected row into text 191, then refreshes the embedded edit control even when the selected row is invalid. Logical VMT 17F6 slots 14/18 resolve to 2:172F (193 bytes, retf 8) and 24:011D (100 bytes, retf 12); their own bodies confirm both dispatch contracts. The new SetImage slot remains an unconstructed view, with no new VMT or native identity.

The actual-source root `.scratch/source-list-click-guard/PROBE.EXE` is 190 bytes against native 178, shape F1 0.97. Four reloads of the unchanged receiver and their branch displacement adjustments account for the gap. All 170 non-address bytes agree after explicitly modeling only those differences, preserving every field offset, signed comparison, Boolean result slot and virtual slot. Main-tree build and 49 focused tests pass. Shared callback implementations, data placement and runtime selection remain outside this caller verification.

### Startup display, 11:0x1A30 (2026-11-13)

Recovered form centering, background draw, all forty embedded widget Show calls through virtual slot C, image refresh and the final Show of the global form at logical 66CA. The dispatch view retains all forty native field offsets and their order; it adds no object initialization or game root. Existing START dispatch slot C already has the required image-pointer contract.

The actual-source root `.scratch/source-start-show-guard/PROBE.EXE` is 1290 bytes versus native 1161, shape F1 0.94. Forty-three redundant receiver reloads account for the size gap. After explicitly inserting those reloads into the reference, all 1260 non-address bytes agree, including every widget offset and virtual slot. Main-tree build and 49 focused tests pass. This is a caller recovery with a measured compiler gap; data placement, widget initialization and runtime display remain unverified.

### File-save action, 8:0x0E03 (2026-11-13)

Recovered edit-mode entry, filename validation, busy cursor, by-value map save, list reset/reload, edit/list bitmap dispatch and unconditional image refresh. The full 452-byte 9:2BAE callee confirms the string copy and retf 4; a local procedure view preserves this ABI despite the existing two-Word export. Its code pointer is initialized through @@Save before use. The 41-byte 26:07BF wrapper confirms the stock MessageDlg string/type/buttons/help-context footprint, including mtError, mbOK and the complete Latin-1 filename-error literal.

The actual-source root `.scratch/source-save-guard/PROBE.EXE` is 309 bytes versus native 287, shape F1 0.95. The local procedure pointer, four receiver reloads, adjusted frame/temporary offset and branch displacements account for the gap. An explicit reference transformation checks all 255 non-address bytes plus both code literals; pointer initialization stores, slot 18/14 calls, fields and cleanup remain checked. Main-tree build, NE comparison and 49 focused tests pass; the images differ. Shared save/widget implementations and runtime saving remain unverified.

### Pause-form setup, 8:0x3A45 (2026-11-13)

Recovered dialog preparation, native object probe, client size 350 by 210, signed centering, image bounds, bitmap creation/loading, full-client BitBlt and Show. The existing TileAnchorB allocation begins at logical 7246 and spans through 7349; its FC view binds the native 7342 pointer without new storage. Read the complete stock client-size setters/getters and the two game preparation callees before selecting their existing exports. The generated string view preserves the native Pascal-prefix path at 4F98.

The actual-source root `.scratch/source-pause-guard/PROBE.EXE` retains native 359 bytes and all 136 instruction shapes, F1 1.00. All 257 non-address bytes agree, with complete Pause1.BMP literal checked. Main-tree build, NE comparison and 49 focused tests pass; the images differ. Callee/data placement and actual pause rendering remain unverified; no raw-exact verdict is assigned.

### Pressed-menu rendering, 8:0x05A4 (2026-11-13)

Recovered destination image DC, the native case selection between bitmap cells 54BC and 54C4, inclusive rectangle BitBlt and six pressed caption mappings through 03E5. The native code defines a source DC only for menu indices 1, 8, 10, 13, 15, 19 and 17; the recovery preserves that caller precondition instead of inventing a fallback. Existing MAP.ShutdownObjects indices 1/3 own the two bitmap pointer cells. No existing nonempty source caller needs adaptation.

The first candidate used six memory-pair pointer pushes and was 414 bytes. Address-of-dereference arguments retain the native LES/ES/DI pushes: the actual-source root `.scratch/source-pressed-guard/PROBE.EXE` now has all 171 instruction shapes, native 408-byte size and F1 1.00. All 328 non-address bytes agree; six rectangle operands must share one placement delta. Main-tree build, NE comparison and 49 focused tests pass; the images differ. Native rectangle values and actual rendering remain unverified; no raw-exact verdict is assigned.

### Highscore row drawing, 8:0x1D49 (2026-11-13)

Recovered background restoration and all ten score rows: ranks 1..9 followed by the native ellipsis, two names, numeric score and final text. The packed 67-byte score entry and seven-column row stride reuse the already-proven heap layout; the selected column remains signed. The unused first word local preserves the native loop slot at BP-4 and the 104-hex frame. Existing pointer callers retain their four-byte footprint.

The actual-source root `.scratch/source-score-rows-guard/PROBE.EXE` has native 495-byte size, all 180 instruction shapes and F1 1.00. All 425 non-address bytes agree, including loop bounds, table/field strides, coordinates, string arguments and the complete ellipsis literal. Main-tree build, NE comparison and 49 focused tests pass; the images differ. Shared rendering, data placement and actual score display remain unverified; no raw-exact verdict is assigned.

### Highscore display caller, 8:0x2579 (2026-11-13)

Recovered initialization forwarding, signed centering, background draw, ten embedded widget Show calls, seven captions, score-row rendering, image refresh, global score-form Show, receiver enabling and flag C8C reset. The initializer retains its verified four-byte receiver while its own body remains blocked on shared near-VMT definitions. The caller uses only an unconstructed view for the ten native offsets and the already-confirmed slot C contract; it allocates no callback table.

The actual-source root `.scratch/source-score-show-guard/PROBE.EXE` is 749 bytes against native 710, shape F1 0.97. Thirteen unchanged receiver reloads account for all 39 extra bytes. After explicitly inserting them into the reference, all 665 non-address bytes agree, including all ten widget offsets, seven caption rows, virtual slots, enabled value and reset flag. Main-tree build, NE comparison and 49 focused tests pass; images differ. Initialization, linked data/callees and runtime opening remain unverified.

### Blocked tooltip display, 8:0x3DC7 (2026-11-13)

High-confidence source-storage blocker after reading the complete 230-byte body and its rectangle/string/minimum/display contracts. The native DS:737A far pointer backs 35 strings[30]: 4:3EA6 allocates 43D bytes and stores AX/DX at 737A/737C; 4:3DC4 reads rows 0..22 at stride 1F with capacity 1E; 4:3F02 frees exactly 43D. Complete allocator, reader and release bytes are retained in `.scratch/hint-allocator.txt`, `.scratch/callee-4-3dc4.txt` and `.scratch/callee-4-3f02.txt`. The display reads this exact cell at 8:3E32; it is not a guessed string type.

The current canonical MAP declaration ends at G7372 (through 7375); SEG24 resumes at Pad73AE. No declaration or existing backing view covers 737A. A native absolute offset or a negative view into Pad73AE would not bind the source allocation and would silently select unrelated linked storage. Resolving this requires the shared MAP/SEG24 storage owner, outside this two-unit lane. The complete display disassembly is `.scratch/3dc7-native.txt`; the empty generated body is retained. Next action: bind the missing 7376..73AD storage band through its canonical owner, then compile the display against that declaration.

Reference SHA-256: dfdfe07f7cc34cc1717c1a1419f2ab773a13d074e8bbcb0d33659c3e6575dd07. Compiler remains Delphi 1.0, -$S-, frozen environment. No replacement body or byte verdict is claimed.

### Blocked bitmap-widget initializer, 8:0x355F (2026-11-13)

High-confidence relocated near-VMT dependency after reading all 461 native bytes and the complete 91-byte 24:0181 constructor. Its retf 16-hex contract takes two bitmap-cell pointers, four coordinates, a near-VMT word and receiver. The shared 33:0468 helper writes that word into receiver+9 and uses DS:[word] as allocation size when allocating; it is an actual DS table address. Native 8:3671 passes 3E4E for the widget at receiver+292. Logical table 3E4E has size 23 and slots C/14/18 resolving to 24:00BA, 24:01DC and 24:011D; those bodies were read completely.

The loader exposes 11641 encoded bytes for iterated segment 34; the bounded ignored expansion yields 19074 logical bytes, cross-checked against constructors and selector relocation chains. Current extracted DATAVAL pages have no typed relocated source owner for logical 3E4E; raw page bytes or the integer 3E4E would not produce the required callback table in the rebuilt DS. Adding a second table with placeholder virtual bodies would violate storage ownership and change behavior. The shared loader/data ownership repair is outside this lane. Commands/receipts: `show_body.py 24:0x0181`, `.scratch/vmt-evidence.py`, `.scratch/callee-24-01dc.txt`, `.scratch/355f-native.txt`. Next action: expose the canonical relocated 3E4E table and constructor source binding, then recover the initializer.

Reference SHA-256: dfdfe07f7cc34cc1717c1a1419f2ab773a13d074e8bbcb0d33659c3e6575dd07. Compiler remains Delphi 1.0, -$S-, frozen environment. No replacement body or byte verdict is claimed.

### Blocked file-menu initialization, 8:0x12BE (2026-11-13)

High-confidence near-VMT/data ownership dependency for the complete 615-byte FormShow body. Read complete callees 24:0316 (135 bytes, retf 18-hex), 24:083B (144 bytes, retf 1C-hex) and 24:1930 (144 bytes, retf 18-hex), plus their 24:0002 base initializer and 33:0468 allocator/VMT installer. This resolves the scroll, button and edit contracts, including by-value strings, bitmap-cell pointers, coordinates and the hidden near-VMT word. The missing fact is a source binding for the callback tables, not their argument count.

Native initialization passes tables 178A, 17D2, 17AE and 17F6 (sizes 21,116,116,113 hex). Expanding iterated DATA and resolving selector chains gives their slot-8 callbacks 8:0180, 8:0286, 8:0244 and 8:02C8; slot C is 24:00BA and slot 18 is 24:011D. Slot 14 resolves to 2:1838, 2:1432, 2:1432 and 2:172F; the complete draw bodies were read. Source DATAVAL currently contains encoded untyped pages, not canonical relocated table definitions usable by these constructors. The shared loader/table owner must expose all four addresses together; raw native offsets or an unconstructed dispatch view cannot initialize them. Receipts: `.scratch/12be-native.txt`, `.scratch/callee-24-0316.txt`, `.scratch/callee-24-083b.txt`, `.scratch/callee-24-1930.txt`, `.scratch/vmt-evidence.py`. Next action: repair the shared table bindings, then recover FormShow without introducing a competing allocation.

Reference SHA-256: dfdfe07f7cc34cc1717c1a1419f2ab773a13d074e8bbcb0d33659c3e6575dd07. Compiler remains Delphi 1.0, -$S-, frozen environment. No replacement body or byte verdict is claimed.

### Blocked highscore initialization, 8:0x2BF0 (2026-11-13)

High-confidence relocated near-VMT source dependency for the complete 1306-byte initializer. Read the complete 24:083B and 24:072C constructors (144/107 bytes), 24:0559 base constructor (125 bytes) and 33:0468 VMT installer. The contracts now distinguish text strings, bitmap-cell pointers, callback arguments, coordinates and the near-VMT word; 24:072C has retf 20-hex, rather than the old Word-only placeholder signature.

The native body passes 23D6/23FA/241E for three 116-hex objects and 2442/2462/2482/24A2/24C2/24E2/2502 for seven 11A-hex objects. Logical selector-chain resolution identifies slot-8 callbacks 8:1BC2, 8:1BA5, 8:1CA7 and 8:1F38, 8:1FFD, 8:20C2, 8:2187, 8:224C, 8:2311, 8:23D6. Slot 14 is 2:1432 for the first group and 2:15EA for the second; both complete draw bodies were read. These are different relocated tables, so substituting one generic object VMT would misroute callbacks. Current shared DATAVAL pages do not supply canonical typed relocated source definitions; raw native addresses cannot be passed as rebuilt DS offsets. Receipts: `.scratch/2bf0-native.txt`, `.scratch/callee-24-072c.txt`, `.scratch/callee-24-0559.txt`, `.scratch/vmt-evidence.py`. Next action: expose these ten tables from the shared data owner and bind the constructors, then complete initialization. The separate display caller can still be recovered against its verified four-byte receiver contract.

Reference SHA-256: dfdfe07f7cc34cc1717c1a1419f2ab773a13d074e8bbcb0d33659c3e6575dd07. Compiler remains Delphi 1.0, -$S-, frozen environment. No replacement body or byte verdict is claimed.

### Tooltip storage dependency resolved, 8:0x3DC7 (2026-11-13)

The coordinator authorized one four-byte MAP declaration at native DGROUP 737A..737D. G737A now owns this far pointer; a CLI-managed data row records size four and allocator/read/free evidence. The heap view is exactly 35 strings[30], 43D bytes. No negative/absolute view or adjacent padding was added. Recovered bitmap/text drawing, signed bounded placement, disabled 16-pixel form, BringToFront and the unconditional DS:009C timer reset. The native early-skip path still resets that timer; a first Exit spelling was rejected by the strict branch-byte control.

The actual-source root `.scratch/source-tooltip-guard/PROBE.EXE` measures 239 bytes versus native 230, F1 0.98. Three redundant receiver reloads and their branch displacements explain the gap; all 191 non-address bytes agree after modeling those additions. Main build and 57 focused tests pass with the logical-segment/call-chain fixes. Global placement and rendering remain unverified; the earlier missing-storage blocker is resolved. Both authorized cherry-picks had append-only findings conflicts; incoming G04 records were retained first and existing lane receipts preserved.

### Bitmap-widget table dependency resolved, 8:0x355F (2026-11-13)

Recovered allocation, four-line text loading, three bitmaps and exact filenames, widget construction, text/value reset, image dimensions and centering. Following the reviewed G04 ownership pattern, the caller now owns a narrow typed DS VMT record: size 17-hex, negative size, nil parent and five symbolic far code pointers. Its constructor binding uses a typed variant record initialized with the existing source export, avoiding a raw selector or an uninitialized procedure variable. The shared constructor receives Ofs of this actual record, not native integer 3E4E.

Actual-source `.scratch/source-widget-init-guard/PROBE.EXE` measures 475 bytes versus native 461, F1 0.97. Five receiver reloads, the DI form of the near-VMT push and a four-byte indirect constructor call account for the gap; all 367 non-address bytes and three filenames agree after those explicit transformations. A separately referenced provider pool resolves all five table slots through NE far-pointer fixups and checks the header, the actual constructor call target and its passed DS offset; swapping distinct expected slot targets is rejected. Main build and 57 focused tests pass. The former missing-table blocker is resolved; shared Proc24_0181 and slot-provider bodies remain dependent on G04 integration, with runtime behavior and native placement unverified.

### File-menu table dependencies resolved, 8:0x12BE (2026-11-13)

Recovered FormShow preparation, native rectangle sizing, bitmap loading/blit, captions, four widget constructions, list refresh, four Show calls, flag update and image refresh. Four narrowly owned typed VMT records replace the unresolved native DS integers: scroll 178A, buttons 17D2/17AE and edit 17F6. Their headers preserve instance sizes 21/116/116/113 hex, negative sizes and nil parents; symbolic code pointers preserve all seven/seven/seven/five slots. Typed constructor bindings retain the 24:0316, 24:083B and 24:1930 contracts without changing shared units.

Actual-source `.scratch/source-filemenu-init-guard/PROBE.EXE` measures 611 bytes against native 615, F1 0.95. Four near-VMT DI pushes replace AX pushes and four typed indirect constructor calls are each one byte shorter. All 451 non-address bytes agree after those transformations, including four literal uses and four rectangle operands constrained to one placement delta. Independent provider-pool NE fixups verify all 26 slot identities, actual constructor targets and every passed table offset. Main build and 57 focused tests pass. The former table blocker is resolved; shared constructor/dispatch implementations and native linked placement remain unverified, pending the corresponding G04 providers.

### Highscore table dependencies resolved, 8:0x2BF0 (2026-11-13)

Recovered sorting, five bitmap loads, ten widget constructions, form/image bounds, centering and initial category notification. Three owned seven-slot button VMT records and seven owned six-slot toggle records preserve every header and callback. Typed source-bound constructor pointers retain all ten original immediate argument tuples. The native CS table establishes mode 0 -> category 6 and modes 1..6 -> categories 0..5. An initial rotated source mapping had identical procedure-body structure but was rejected by independently decoding all seven table destinations; the corrected mapping passes.

Actual-source `.scratch/source-score-init-guard/PROBE.EXE` measures 1324 bytes versus native 1306, F1 0.93. Ten shorter indirect constructor calls, ten DI near-VMT pushes, nine receiver reloads and one short-to-near branch promotion explain the gap. The candidate search window was enlarged and its final return asserted, avoiding a truncated preliminary 1304-byte window. All 1116 non-address bytes and six literals agree after explicit transformations. Every case-table flag/widget/virtual-slot mapping agrees. Independent NE fixups verify all 63 VMT slots, all constructor targets and all ten passed DS table offsets. Main build and 57 focused tests pass. The former table blocker is resolved; original linked placement and runtime behavior remain unverified.

Integration dependency by name: this branch binds existing Proc24_0181, Proc24_0316, Proc24_083B, Proc24_1930 and Proc24_072C exports and their Proc24_00B3/00BA/00E4/01DC/011D dispatch providers. G04's owning-method migration removes several legacy names; integration must retain forwarding aliases or bind these symbolic constants to the corresponding TControl24/TPercent24/TList24/TButton24/TText24/TExtendedToggle24 methods. Those provider commits were not taken. DATWIN Proc4_3EA6/3DC4/3F02 still supply the tooltip table's allocation/load/free behavior. These are shared-provider dependencies, not unresolved operands or new lane blockers.

### Corrected chain-resolver snapshot and final lane checks (2026-11-13)

The authorized direct-head tail fix changes reference-chain classification from 773 covered / 40 strict pairs / 203 unknown siblings to 969 / 20 / 23; total chains remain 1973. The old test_emit_chains fixture failed after the fix. Its expected native counts and description now reflect complete type-2 walks; all per-word addend, successor, split-membership and untouched-terminal assertions remain. This also agrees with G04's independently maintained fixture. All eleven emitter/internal-call/logical-segment tests pass; no emitter behavior was changed.

Final `make check`: lint passes; 135 tests, eight failures and one skip. Exact failure-case comparison reproduces the seven native cases from the unchanged-source baseline; the sole additional case is expected generated-status freshness. Metadata, 23 form layouts and documentation checks pass separately. All 75 original lane stubs are accounted for: 71 recovered bodies and four byte-verified native no-ops, with no remaining lane blocker. The 15 reconstructed VMTs have 94 checked symbolic relocations. Shared-provider implementations and naming remain integration work, including DATEN Proc2_14C1/14F7/169D/1919 in addition to the SEG24/DATWIN providers listed above. Runtime game execution and whole-image byte identity remain unverified. Receipts are `.scratch/final-resolved-check2.log`, `.scratch/resolved-chain-tests.log` and `.scratch/resolved-lane-audit.json`.
