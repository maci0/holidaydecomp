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

## Baufen four-mode forwarder, 2026-11-12

**Reproduced (shape):** native `3:0x2265`, complete 19-byte extent, forwards
mode 4 and the far address at `[bp+6]` to `3:0x11ce`, then `retf 4`.
Reference SHA-256: `dfdfe07f7cc34cc1717c1a1419f2ab773a13d074e8bbcb0d33659c3e6575dd07`.
The generator now declares `Proc3_2265(var A0)` and calls
`Proc3_11CE(4, @A0)`. No generated callers required changes.

`uv run --frozen python tools/byte_match.py --target 3:0x2265 --source
.scratch/FWD.PAS --tag g02-2265-var --call 'Proc3_2265(Ptr(0,0)^);'`
measured 9/9 instruction shapes, F1 1.00, 11/19 common prefix under Delphi 1
`-$S-`. The four far-call operand bytes differ; this is neither raw equality
nor proof of final linked placement. A by-value Pointer control emitted two
memory pushes instead of `les/push es/push di` (F1 0.94 best search result).
Scratch receipts: `.scratch/2265-var-match.log`, `.scratch/2265-build2.log`.
The full build succeeds; ne-compare reports 198,465/672,992 content-overlap
bytes and 9,125 same-offset bytes, file equality false. Source/form/caller
checks pass (6/16/5 tests). Baseline full suite: 130 tests, eight failures
(seven native subtest failures and status freshness), one skip; these predate
this change. Next: resolve the rebuilt call operand to the actual provider.

## NE input unsupported by Kuna, 2026-11-12

`kuna disassemble original/holiday.exe 0x338f6 --count 4 --json` exits 1:
"not in recognized object file format: Unknown MS-DOS file". No second-view
result was obtained. Continue using the project's NE-aware disassembler;
raw-image experiments would need independently established segment mapping.

## Baufen six-mode forwarder, 2026-11-12

**Reproduced (shape):** native `3:0x236c`, complete 19 bytes, same reference
hash and toolchain as the four-mode forwarder above. `Proc3_236C(var A0)`
forwards `6, @A0` to `Proc3_11CE`; no generated callers required changes.
`uv run --frozen python tools/byte_match.py --target 3:0x236c --source
.scratch/FWD6.PAS --tag g02-236c --call 'Proc3_236C(Ptr(0,0)^);'` gives
9/9 shapes, F1 1.00, prefix 11/19, zero exact occurrences (`-$S-`).
The far-call operands differ; final provider and linked placement remain to
be checked. Full build/compare: file equality false, overlap unchanged at
198,465/672,992. Receipt: `.scratch/236c-match.log`, `.scratch/236c-build.log`.
Source tests pass. Next: verify the call's relocation target in the full link.

## Overview vertical range setter, 2026-11-12

**Candidate:** native `23:0x1e4a`, complete 41 bytes, uses words at
`[bp+0xe]`, `[bp+0xc]`, `[bp+0xa]` and receiver `[bp+6]`. It stores
`F1C2`, `F1C0`, `F1C4` in that order and calls `23:200e`, then `retf 10`.
Reference hash and compiler match the four-mode receipt above.
`Proc23_1E4A` now implements those stores through the existing TOver23 view.
Its declaration and three existing callers remain compatible.

`uv run --frozen python tools/byte_match.py --target 23:0x1e4a --source
.scratch/RANGE.PAS --tag g02-1e4a --call 'Proc23_1E4A(0,0,0,nil);'`
reports zero exact occurrences, F1 0.90 and prefix 17/41 (`-$S-`). The probe
emits three extra `les` receiver loads, giving a 50-byte body. The native
reuses ES:DI; no masks were broadened. This is a behavioral translation,
not a byte verdict or a proven final callee binding. Full build succeeds;
file equality false, overlap unchanged at 198,465/672,992. Source/form tests
pass. Receipts: `.scratch/1e4a-match.log`, `.scratch/1e4a-build.log`.
Next: test a receiver view preserving ES:DI across all three stores.

## Overview whole-region dispatch, 2026-11-12

**Candidate:** complete native `23:0x1a49` (37 bytes) forwards set mask `$3f`,
zero origin, the receiver's signed words at `+19b/+19d`, two zero flags and
its far address to `23:1765`. The source uses the existing TSet7/TOver23 and
retains its Pointer ABI and existing callers. Reference hash matches the
four-mode receipt above.

`uv run --frozen python tools/byte_match.py --target 23:0x1a49 --source
.scratch/DISPATCH.PAS --tag g02-1a49 --call 'Proc23_1A49(nil);'` measures
zero exact occurrences and prefix 17/37. The candidate reloads the receiver
before the second field and the var argument; native ES:DI reuse remains a
codegen gap. Full build succeeds; comparison reports 198,486/672,992 content
overlap and 9,116 same-offset bytes, file equality false. Source/form tests
pass. Receipts: `.scratch/1a49-match.log`, `.scratch/1a49-compare.log`.
Next: preserve one receiver view through both field pushes and the var push.

## Object nearest-coordinate selector, 2026-11-12

**Reproduced (rebased body):** native `19:0x00ef`, complete 209 bytes, reads
four signed coordinate pairs at DS:`3ce4..3cf3`, computes their Manhattan
distances, and selects the first strict minimum below 5000. It returns the
selected packed pair in DX:AX. The declaration is now a LongInt function;
no generated callers exist. If every distance is at least 5000, native Best
is undefined; the source preserves that behavior rather than inventing a
fallback. Reference hash matches the four-mode receipt above.

`uv run --frozen python -m unittest discover -s tools -p
'test_objekt_selector.py'` compiles the actual generated body with Delphi 1
`-$S-`, finds its complete 209-byte extent, and checks every byte after
rebasing exactly ten two-byte coordinate displacements by one common delta.
All branches, frame slots, widths, result stores and cleanup bytes agree.
This is equality with data addresses rebased, not raw equality or linked
placement. No function verdict was assigned. Receipt: `.scratch/00ef-test2.log`.

The first isolated spelling (`.scratch/00ef-match.log`) gave 73/81 shapes and
F1 0.90: Delphi evaluates the right summand first, so its parameter operands
were reversed. Reversing source summand order is the successful control;
the new complete-body regression test rejects the first spelling. No masks
were added for stack operands. Full build succeeds; overlap remains
198,486/672,992, same-offset 9,116, file equality false. Next: prove the
coordinate globals' placement and initialization in the final link.

## Overview vertical value setter, 2026-11-12

**Candidate:** complete native `23:0x1e73` (35 bytes) calls `23:20a5`, stores
the word at `[bp+0xa]` into the receiver's `+1c4`, then calls `23:200e`.
Both callees' complete native bodies were read: 20a5 restores the vertical
thumb by dispatching to 31f8; 200e draws it and refreshes the image. The
signature is corrected from three Words to `(Value: Word; var Obj: TOver23)`;
no generated callers existed. The stack cleanup remains six bytes.
Reference hash matches the four-mode receipt above.

The initial probe's untyped Ptr dereference did not satisfy the typed var
parameter, so it failed compilation; the full project built successfully.
The corrected command is `uv run --frozen python tools/byte_match.py --target
23:0x1e73 --source .scratch/VALUE.PAS --tag g02-1e73-fixed --call
'Proc23_1E73(0,ProbeObj);'`. Its result is retained in
`.scratch/1e73-fixed-match.log`; raw call operands and final placement remain
unverified. Source tests pass. Next: preserve receiver reuse at the final call.

## Overview scroll-position refresh, 2026-11-12

**Candidate:** native `23:0x1e25`, complete 37 bytes, forwards `F1B2` to
`23:1e73` and `F1B0` to `23:25a8`, each with the original receiver. Both
setter callees were read completely; 25a8 is the horizontal restore/store/
redraw twin. The existing Pointer ABI and all generated callers are retained.
Reference hash matches the four-mode receipt above.

`uv run --frozen python tools/byte_match.py --target 23:0x1e25 --source
.scratch/POSITION.PAS --tag g02-1e25 --call 'Proc23_1E25(nil);'` reports zero
exact occurrences, F1 0.93, prefix 11/37, with a 43-byte candidate (`-$S-`).
The two extra receiver loads are the remaining codegen gap. Full build and
source checks pass; no raw-byte verdict is claimed. Receipts:
`.scratch/1e25-match.log`, `.scratch/1e25-build.log`. Next: preserve the
receiver across each field push and var-argument push.

The corrected vertical value-setter probe above measured all 14/14 shapes,
F1 1.00, prefix 9/35 and zero exact occurrences; only the far-call operands
differ. Its final provider and placement remain unverified.

## Overview vertical forward interpolation, 2026-11-12

**Reproduced (complete body outside calls):** native `23:0x1e96`, complete
188 bytes, sign-extends the range/current words at `+1c2/+1c0/+1c4` into
LongInts. It maps the current range position to the image-height interval
`16..Height-16-19`. Division by zero retains the native runtime behavior.
The source uses the existing horizontal mapper's expression with these
native vertical fields. The corrected result is LongInt; its receiver is
`var Obj: TOver23`, preserving the native far-pointer argument at `[bp+6]`.
No generated callers existed. Reference hash matches the four-mode receipt.

The Pointer control emitted three extra receiver loads (197 bytes). The
var-receiver probe measured 66/66 shapes, F1 1.00, prefix 108/188 and zero
raw occurrences: `uv run --frozen python tools/byte_match.py --target
23:0x1e96 --source .scratch/VAR96.PAS --tag g02-1e96-var --call
'Proc23_1E96(ProbeObj);'`. A complete comparison verifies all 176 bytes
outside exactly three four-byte runtime call operands. The regression
`test_overview_interpolation.py` compiles the generated body with the actual
TOver23 record and repeats this check. It passes, as does the full build.
Receipts: `.scratch/1e96-var-match.log`, `.scratch/1e96-test.log`,
`.scratch/1e96-var-build.log`. This does not prove the runtime providers or
raw linked placement. Next: verify the multiply/divide relocation bindings.

## Overview vertical inverse interpolation, 2026-11-12

**Reproduced (complete body outside calls):** native `23:0x1f52`, complete
188 bytes, inverts the vertical mapper using the same `16..Height-16-19`
interval. The LongInt position is the first argument and the var receiver
is last: the native reads the position at `[bp+0xa/+0xc]` and receiver at
`[bp+6]`. No generated callers existed. Reference hash matches the four-mode
receipt above. Division by zero is preserved, as in native.

The Pointer control emitted two extra receiver loads (194 bytes). The typed
var version measures 66/66 shapes, F1 1.00, prefix 108/188 and zero exact
occurrences under `-$S-`: `uv run --frozen python tools/byte_match.py
--target 23:0x1f52 --source .scratch/VAR52.PAS --tag g02-1f52-var --call
'Proc23_1F52(0,ProbeObj);'`. `test_overview_interpolation.py` checks both
actual generated mapper bodies and actual TOver23 layout. Both complete
188-byte comparisons pass outside the three runtime call operands (176
bytes each). Full build succeeds. Receipts: `.scratch/1f52-var-match.log`,
`.scratch/1f52-test.log`, `.scratch/1f52-var-build.log`. No raw placement or
runtime-provider verdict is claimed. Next: verify the runtime call bindings.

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

## Overview vertical thumb renderer, 2026-11-12

**Reproduced (complete body outside bindings):** native `23:0x200e`, complete
151 bytes, draws the vertical thumb with two 16x19 BitBlt calls using ROPs
`$008800c6/$00660046`, source y=16 and x=0/16. It obtains the destination
from F184's canvas, uses 1e96 for y, and refreshes F184. The source reuses
the existing bitmap-pointer view at `MAP.Pad5FE4[$32]` (code operand DS:6016)
and the horizontal renderer's real VCL/GDI APIs; no storage is introduced.
Reference hash matches the four-mode receipt above. No raw DGROUP contents
were used to infer the bitmap object.

`uv run --frozen python tools/byte_match.py --target 23:0x200e --source
.scratch/RENDER.PAS --tag g02-200e --call 'Proc23_200E(ProbeObj);'` gives
59/59 shapes, F1 1.00, prefix 6/151 and zero exact occurrences (`-$S-`).
A complete assert-based comparison checks all 113 bytes outside exactly nine
far-call operands and the one DS:6016 displacement. It passes; full build
and source tests pass. Receipts: `.scratch/200e-match.log`,
`.scratch/200e-assert.txt`, `.scratch/200e-build.log`. Excluded bindings and
final placement still require raw-link proof. Next: verify bitmap ownership
and all nine call targets against the linked image.

## Vertical range receiver control, 2026-11-12

The typed-var control resolves the 1e4a reload gap recorded above. The complete
41-byte candidate now has 14/14 shapes, F1 1.00 and prefix 33/41; only the
four-byte call operand differs. Command: `uv run --frozen python
tools/byte_match.py --target 23:0x1e4a --source .scratch/RANGEVAR.PAS --tag
g02-1e4a-var --call 'Proc23_1E4A(0,0,0,ProbeObj);'`. The generator uses
`var Obj: TOver23`, and both local POver23 callers now pass `A0^`. The ABI
remains ten argument bytes. Full build/source checks pass; no raw linked
verdict is assigned. Receipts: `.scratch/1e4a-var-match.log`,
`.scratch/1e4a-var-build.log`. Reference hash is unchanged. Next: prove the
actual 200e callee binding in the final link.

## Scroll-position receiver control, 2026-11-12

The typed-var control resolves the 1e25 reload gap. Its complete 37-byte
probe now measures 14/14 shapes, F1 1.00, prefix 14/37 and zero raw matches.
Command: `uv run --frozen python tools/byte_match.py --target 23:0x1e25
--source .scratch/POSVAR.PAS --tag g02-1e25-var --call
'Proc23_1E25(ProbeObj);'`. All four local callers pass their existing record
view instead of its Pointer value; no other unit calls this routine. The
four-byte receiver ABI is retained. Full build and source checks pass;
individual caller bodies and final linked call bindings remain unverified.
Receipts: `.scratch/1e25-var-match.log`, `.scratch/1e25-var-build.log`.
Reference hash is unchanged. Next: prove both setter targets in the raw link.

## Whole-region receiver control, 2026-11-12

The typed-var control resolves the 1a49 reload gap. Its complete 37-byte
probe measures 15/15 shapes, F1 1.00, prefix 29/37 and zero raw occurrences.
Command: `uv run --frozen python tools/byte_match.py --target 23:0x1a49
--source .scratch/DISPVAR.PAS --tag g02-1a49-var --call
'Proc23_1A49(ProbeObj);'`. Both local POver23 callers now pass the existing
record view. Full build/source checks pass. Receipts:
`.scratch/1a49-var-match.log`, `.scratch/1a49-var-build.log`.

Complete assert-based checks also verified every byte outside the explicit
call operands for these controls: 1e4a 37/37 non-call bytes, 1e25 29/29 and
1a49 33/33. Receipts: `.scratch/1e4a-var-assert.txt`,
`.scratch/1e25-var-assert.txt`, `.scratch/1a49-var-assert.txt`. No numeric,
field, stack or branch operands were excluded. These controls keep the same
reference hash. Raw linked provider/placement remains unverified. Next:
verify the 1765 target in the final linked image.

## Overview vertical timer start, 2026-11-12

**Reproduced (complete body outside bindings):** native `23:0x21c7`, complete
51 bytes, sign-extends the mode at `[bp+0xa]` into the NSScrolltimer Tag,
enables that timer, and clears G0056. The receiver comes from global G723A;
the passed Pointer is unused but retained for six-byte cleanup. The source
uses the existing TUebersichtsmap2 fields and real TTimer.Tag/Enabled APIs.
Reference hash matches the four-mode receipt above.

`uv run --frozen python tools/byte_match.py --target 23:0x21c7 --source
.scratch/TIMER.PAS --tag g02-21c7 --call 'Proc23_21C7(1,nil);'` gives 17/17
shapes, F1 1.00 and prefix 9/51 (`-$S-`). A full comparison checks all 41
bytes outside the one call operand and three named global displacements;
the repeated G723A binding has one consistent rebase. The actual compiled
Enabled call was traced through the relocation map to its 33-byte setter:
all 29 non-call bytes agree with native `27:123d`, including the Boolean
field at +1a and conditional update. Thus Enabled identity is based on its
own body, not only its offset. Its nested UpdateTimer target remains open.
Receipts: `.scratch/21c7-match.log`, `.scratch/21c7-assert.txt`,
`.scratch/timer-callee-proof.txt`, `.scratch/21c7-build.log`. Full build and
source checks pass; no raw linked equality is claimed. Next: verify G723A
and G0056 placement against the expanded DGROUP model and raw link.

## Overview vertical timer stop, 2026-11-12

**Reproduced (complete body outside bindings):** native `23:0x21fa`, complete
49 bytes, clears NSScrolltimer.Tag, disables the timer and sets G0056 to 1.
Its unused Pointer parameter and four-byte cleanup are retained. The real
Enabled setter was independently checked in the preceding receipt.
`uv run --frozen python tools/byte_match.py --target 23:0x21fa --source
.scratch/TIMERSTOP.PAS --tag g02-21fa --call 'Proc23_21FA(nil);'` measures
16/16 shapes, F1 1.00, prefix 5/49 and zero raw matches (`-$S-`). All 39
bytes outside the call operand and three named global displacements agree;
repeated G723A rebases consistently. Full build/source checks pass. Receipts:
`.scratch/21fa-match.log`, `.scratch/21fa-assert.txt`, `.scratch/21fa-build.log`.
Reference hash is unchanged. Next: verify the two global bindings in the
expanded data model/raw link; no final-placement claim is made.

## Overview horizontal timer start, 2026-11-12

**Reproduced (complete body outside bindings):** native `23:0x293e`, complete
51 bytes, is the vertical start routine's twin at the existing WOScrolltimer
field (+194). It sign-extends the mode into Tag, enables the timer and clears
G0056. The existing `(Integer, Pointer)` signature is retained, including the
unused Pointer and six-byte cleanup. `uv run --frozen python
tools/byte_match.py --target 23:0x293e --source .scratch/WTIMER.PAS --tag
g02-293e --call 'Proc23_293E(1,nil);'` gives 17/17 shapes, F1 1.00, prefix
9/51 and zero raw matches (`-$S-`). All 41 bytes outside one call operand
and three global displacements agree; the repeated G723A binding is
consistent. The Enabled setter proof above applies. Full build/source
checks pass. Receipts: `.scratch/293e-match.log`, `.scratch/293e-assert.txt`,
`.scratch/293e-build.log`. Reference hash is unchanged. Next: raw-link
verification of the two named globals and the Enabled provider.

## Object direction table and iterated data, 2026-11-12

**Observation:** native near helpers `19:0217` (172 bytes) and `19:02c3`
(148 bytes) both take a signed direction at `[bp+6]` and slot index at
`[bp+4]`, return a Boolean through local byte -1/AL, and clean up four bytes.
For directions 0..7, they add the two words from DS:`3660/3662 + 4*direction`
to the slot's first two coordinates. Invalid directions invoke 17:2df2 and
return False. The first helper additionally consults 0:3d54.

All immediate callees were read completely: 0:3e0d, 0:3e8d and 0:3dc9 are
68-byte bounded byte-grid readers; 0:3d54 is the 74-byte indexed grid reader;
17:2df2 is the 657-byte slot-removal procedure with a two-byte argument.
Their signatures are resolved. Receipts: `.scratch/19-0217.asm`,
`.scratch/19-02C3.asm`, `.scratch/0-3E0D-callee.asm`,
`.scratch/0-3E8D-callee.asm`, `.scratch/0-3DC9-callee.asm`,
`.scratch/0-3D54-callee.asm`, `.scratch/17-2DF2-callee.asm`.

The outstanding integration dependency is the table's initialized storage:
the current loader exposes only 11,641 encoded bytes for segment 34, below
the table's logical end 13,952. Neither the generated Pascal nor
`rebrew data list --json` has a Data3600/3660 backing declaration. The
coordinator reported that segment 34 is iterated data and assigned its
expansion fix to G04. No direction values or VMT identities were inferred
from the unexpanded bytes; no replacement storage or copied data was added.
Reference SHA-256 remains the four-mode receipt's value. Next: after that
fix is integrated, generate the local logical data model, bind the complete
32-byte table view, then compile the two near Boolean helpers. This is an
external data-model dependency, not an unresolved callee-signature claim.

## Overview horizontal timer stop, 2026-11-12

**Reproduced (complete body outside bindings):** native `23:0x2971`, complete
49 bytes, clears WOScrolltimer.Tag, disables that timer and sets G0056 to 1.
Its unused Pointer parameter and four-byte cleanup are retained. Command:
`uv run --frozen python tools/byte_match.py --target 23:0x2971 --source
.scratch/WTIMSTOP.PAS --tag g02-2971 --call 'Proc23_2971(nil);'`.
It measures 16/16 shapes, F1 1.00, prefix 5/49 and zero raw occurrences
(`-$S-`). All 39 bytes outside the call operand and three named global
displacements agree, with a consistent repeated G723A binding.

`test_overview_timers.py` compiles all four actual generated bodies with the
actual form's timer-field declarations. It checks every non-binding byte,
consistent global rebasing, and traces each Enabled call to the actual
33-byte setter, comparing its 29 non-call bytes with native 27:123d. All
four subtests pass. Full build and source checks pass. Receipts:
`.scratch/2971-match.log`, `.scratch/2971-assert.txt`,
`.scratch/2971-build.log`, `.scratch/timer-tests.log`. Reference hash is
unchanged. Final global placement, nested UpdateTimer binding and raw-link
equality remain open. Next: verify these bindings after expanded DGROUP
integration. Isolated probes establish no application linkage by themselves.

## Baufen state-address forwarder, 2026-11-12

**Reproduced (complete body outside bindings):** native `3:0x39b3`, complete
15 bytes, passes DS:605a by far address to `3:3d8d`, then returns far without
arguments. The generator now calls the existing `Proc3_3D8D(MAP.W605A)`;
no allocation or replacement global was added. The complete 32-byte callee
was read: its caller parameter is a far address at `[bp+6]` and cleanup is
four bytes, matching the existing untyped-var declaration. No extra extent
or semantic meaning is claimed for the backing global.

`uv run --frozen python tools/byte_match.py --target 3:0x39b3 --source
.scratch/WRAPB3.PAS --tag g02-39b3 --call 'Proc3_39B3;'` gives 8/8 shapes,
F1 1.00, prefix 4/15 and zero raw occurrences (`-$S-`). A complete assert
checks all nine bytes outside the two-byte named global displacement and
four-byte call operand. Full project build and source checks pass. Receipts:
`.scratch/39b3-match.log`, `.scratch/39b3-assert.txt`, `.scratch/39b3-build.log`.
Reference hash is unchanged. Application linkage/provider and the global's
full storage relationship still require independent verification.

## Object randomized destination search, 2026-11-12

**Reproduced (complete body outside bindings):** native `19:0x03b3`, complete
228 bytes, makes attempts 0 through the signed last-attempt value inclusive.
Each attempt adds `Random(Word(range)) - (range-1) div 2` to the slot's two
signed coordinates, checks 19:01c0, and stores a successful pair at +1e/+20.
Success ends the loop by assigning its final counter; failure on the last
attempt calls 17:2df2. A negative attempt limit makes no calls. The source
retains the native signed/unsigned arithmetic and six-byte far cleanup.
No generated callers exist; application linkage remains unverified.

All immediate callees were read: 19:01c0 (87-byte Boolean gate), 17:2df2
(657-byte removal procedure), and the complete 29-byte frameless unsigned
Word random-range entry at 33:1d8c. The actual compiled System.Random(Word)
call was traced through NE relocations and its 27 non-near-call bytes agree
with that native entry; the nested seed-helper binding remains open.

The existing slot record's second coordinate is W1 at byte +2. An initial
compiled spelling used W2 at +4; the strict field comparison rejected it.
The corrected single-build receipt `.scratch/03b3-final-proof.log` verifies
all 204 bytes outside exactly four far-call operands and four consistently
rebased Slots displacements. No field, branch, arithmetic, local or cleanup
operand was excluded. `test_objekt_selector.py` compiles both actual object
helper bodies with the actual slot/coordinate declarations in one harness;
both complete-body subtests pass (72.736s). Full build and source checks
pass. Receipts: `.scratch/03b3-generated-test.log`, `.scratch/03b3-build.log`.
Reference hash is unchanged. Next: verify Slots and all call providers in
the final link, including the random generator's nested helper.

## Overview vertical drag callback, 2026-11-12

**Reproduced (complete body outside calls):** bound native callback
`TUebersichtsmap2.NSScrollbildMouseMove`, `23:0x2421`, complete 128 bytes.
It requires the left-button Shift bit and nonzero F1A5, subtracts the signed
F1BE drag offset from Y, and clamps the temporary to 0..NSScrollbild.Height-14
with the native branch order. It converts that position through 1f52,
subtracts signed F1B2, and forwards the low-word delta to 20f2. The native
2-byte local and 14-byte callback cleanup are retained. Both direct callees
were read completely; 20f2 is the 114-byte clamp/restore/redraw/map-scroll
procedure, and the inverse mapper's body is covered above.

The first isolated fixture omitted Classes (where TShiftState is declared)
and failed compilation; the production unit already imports Classes.
The corrected fixture `.scratch/check_drag.py` verifies all 120 bytes outside
exactly two far-call operands. No fields, guards, signed extensions, branch
operands or cleanup bytes were excluded. Receipt:
`.scratch/2421-classes-proof.log`. The generated-body regression now compiles
both actual mappers and the actual callback with the actual form/record
declarations in one harness; all three complete-body subtests pass (3.755s).
Full build and source checks pass. Receipts: `.scratch/2421-generated-test.log`,
`.scratch/2421-build.log`. Reference hash is unchanged. Final call-provider
bindings and raw application placement remain open.

## Build-menu rectangle hit gate, 2026-11-12

**Reproduced (complete body outside its call):** native `3:0x015f`, 169
bytes, selects a signed rectangle from the far table at receiver +1fa.
The unsigned row byte at +1ec and signed column byte produce the native
256-byte row and eight-byte cell addressing. It forwards all four signed
bounds to GFX 6:1517. All 165 bytes outside the one far-call operand agree;
the actual compiled graphics predicate agrees on all 53 native bytes.
No fields, indexing arithmetic or cleanup bytes were excluded.

The complete initializer 3:2fa2 calls 33:0182 at 3:2ffc with 512 bytes,
stores the pointer at +1fa and initializes the row to two. The complete
destructor 3:3203 calls 33:019c at 3:327d with that pointer and 512 bytes.
Both heap wrappers were read and compared with actual compiled GetMem and
FreeMem calls outside their nested relative operands. This establishes the
512-byte table extent; the receiver declaration is only a prefix view and
does not establish the original form allocation extent. No storage was added.

The public type-binding dry run rejects Pascal THitTable3 because it has no
parseable C struct definition. No type record was written or bypassed.
The generated-body regression checks the actual table/receiver declarations,
complete gate, actual predicate and both 512-byte heap calls; it passes
(1.235s). Full build passes. Receipts: `.scratch/015f-final-proof.log`,
`.scratch/015f-generated-test.log`, `.scratch/015f-build.log`. Reference hash
is unchanged. Final application linkage and table provider remain open.

## Build-menu flag reset, 2026-11-12

**Reproduced (complete body outside globals):** native `3:0x399a`, 25
bytes, clears existing MAP.B6054 and retains empty checks of bit three in
MAP.Pad7044[8] and W6056 equal to 16. A local absolute set view preserves
the native TEST instruction without allocating storage. An empty case
preserves the native AX load; an empty if produces a shorter direct-memory
comparison. All 19 bytes outside the three two-byte global displacements
agree. The byte and word bindings preserve their native two-byte separation.
There are no callees. No initializer contents were inferred from DGROUP.

The first scratch assertion incorrectly masked the immediate after a memory
operand; correcting it to use Capstone's displacement offsets verifies the
25-byte body. Receipts: `.scratch/399a-case-proof-corrected.log`,
`.scratch/399a-generated-test.log`, `.scratch/399a-build.log`. The regression
compiles the actual generated body with canonical declarations from MAP and
also retains the hit-gate/heap comparisons. Final application placement and
global addresses remain unverified.

## Build-menu update and image refresh, 2026-11-12

**Reproduced (complete body outside calls):** native `3:0x29f7`, 32 bytes,
forwards its receiver to 3:16c8 and calls Refresh on Baumenuebild at +17c.
The complete 591-byte first callee reads its far receiver at bp+6 and pops
four bytes; its declaration now uses untyped var rather than two unrelated
words. No other generated callers use that declaration. The second callee,
29:22c6, is the 19-byte virtual Refresh dispatcher (VMT slot +48).

The regression compiles the actual generated wrapper and actual form field
layout: all 24 bytes outside its two far-call operands agree, and its actual
Refresh callee agrees on all 19 bytes. The first callee remains an existing
unrecovered body; its provider is not claimed by this probe. Full build and
combined hit/reset/refresh regression pass (1.504s). Receipts:
`.scratch/29f7-generated-test.log`, `.scratch/29f7-recovered-build.log`.
Reference hash is unchanged. Final application placement and the first
callee's implementation remain open.

The complete suite after the preceding hit/reset commits ran 134 tests in
27.111s: eight failures and one skip, exactly the previously captured seven
native-recovery assertions plus generated status freshness. Ruff, metadata,
forms and documentation checks pass separately. Receipt:
`.scratch/check-after-399a.log`; this is not a clean-suite result.

## Cursor-to-map forwarding, 2026-11-12

**Reproduced (complete body outside calls):** native `3:0x3d8d`, 32 bytes,
uses a four-byte TPoint local, calls GetCursorPos, then passes Y, X and the
far destination address to the private near helper 3:39c2. The complete
971-byte helper was read: bp+8 is X, bp+a is Y, bp+4 is the output pair,
and its near return pops eight bytes. The prior two-word destination
wrapper declaration was already var; the helper's four-word placeholder
is now two signed coordinates and var destination, preserving eight bytes.

The helper is private, so changing its inventory header alone did not change
its generated declaration; the first full build caught the missing argument
list. Its implementation declaration now carries the complete signature.
The helper body remains unrecovered. Both native cursor-wrapper calls resolve
through the NE import chain to USER ordinal 17; the generated regression
verifies that same import on the actual compiled wrapper.

All 26 bytes outside exactly one far-call operand and one near-call relative
operand agree, including local layout, coordinate push order, and far cleanup.
The initial fixture exported the private helper and forced a far call; its
strict comparison failed. Keeping that helper private matches the production
unit and restores the native near call. The corrected combined BAUFEN
regression passes (1.790s), and the full build passes. Receipts:
`.scratch/3d8d-private-test.log`, `.scratch/3d8d-final-build.log`.
Reference hash is unchanged. The near helper body, final application placement
and actual output semantics beyond this forwarding remain open.

## Offset cursor-to-map forwarding, 2026-11-12

**Reproduced (complete body outside calls):** native `3:0x3dad`, 41 bytes,
uses GetCursorPos, subtracts signed 16 from the local Y word, then forwards
Y, X and the far output address to the same private near helper 3:39c2.
All 35 bytes outside its far-call operand and near relative operand agree;
no local, subtraction, coordinate-order or cleanup bytes were excluded.
The compiled import is USER ordinal 17, matching the native import chain.
Both immediate callees and the output helper's eight-byte near ABI were
resolved in the preceding entry. Its body is still unrecovered.

The combined actual generated-body regression passes (1.653s), including
both cursor wrappers, hit gate, reset, refresh and the predicate/heap checks.
Full build passes. Receipts: `.scratch/3dad-generated-test.log`,
`.scratch/3dad-build.log`. Reference hash is unchanged. Final placement,
provider identities and the shared near helper implementation remain open.

## Native empty build-menu callback 38f6, 2026-11-12

**Reproduced (complete isolated raw body):** native `3:0x38f6` is exactly
`55 89 e5 c9 ca 04 00`, seven bytes with no work, callees or fixups. Its
existing two-word far signature preserves the native four-byte cleanup;
argument meanings remain unknown. The generator now identifies this as an
intentional native empty body. No behavior was invented and no stored exact
verdict was assigned. The isolated compiler receipt `.scratch/empty-proof.txt`
checks the complete bytes without exclusions. Full build and combined BAUFEN
checks pass; receipts `.scratch/38f6-build.log`, `.scratch/38f6-check.log`.
This does not establish its placement or retention in the application link.

## Native empty build-menu callback 38fd, 2026-11-12

**Reproduced (complete isolated raw body):** native `3:0x38fd` has the same
seven bytes `55 89 e5 c9 ca 04 00`, without work, calls or fixups. The
generator identifies the native empty body while retaining the existing
two-word far signature and four-byte cleanup. Argument meanings remain
unknown. The complete isolated comparison excludes no bytes; receipt
`.scratch/empty-proof.txt`. Full build and combined BAUFEN checks pass;
receipts `.scratch/38fd-build.log`, `.scratch/38fd-check.log`. No stored
exact verdict or application placement/retention claim was assigned.

## Build-menu state reset, 2026-11-12

**Reproduced (complete body outside globals):** native `3:0x37de`, 54 bytes,
sets seven bytes at 6ef2..6ef8 to one, clears the word at 6efa and writes
LongInt 12345 at 6efc. It retains the empty gate on byte 005b. A local packed
26-byte view aliases existing MAP.Pad1751, the span following G6EE8 and
preceding G6F04: flags at +9, reset word at +11, long at +13. This is an
interior view without another storage owner. The gate uses the existing
DataVal.Pair005A[1]; no initialized data bytes were inferred from the NE
loader. The full backing span and canonical declarations remain unchanged.

All 44 bytes outside five two-byte global displacements agree, including
the loop, local slot, two-word LongInt stores and empty conditional branch.
All four references to the same backing span must share one rebase delta
in the regression. The actual generated body and canonical backing/gate
declarations pass (1.414s); the full build passes. Receipts:
`.scratch/37de-proof.log`, `.scratch/37de-generated-test.log`,
`.scratch/37de-build.log`. Reference hash is unchanged. Final global placement
and application retention remain unverified.

## Build-menu mode30 text forwarding, 2026-11-12

**Reproduced (complete body outside calls):** native `3:0x1d23`, 45 bytes,
initializes mode 30 through 3:11ce, then passes mode 30, the string at
receiver.F1F1+900 and that same receiver to 3:15e1. The complete 207-byte
text callee copies a short string through bp+a into its 256-byte local,
sign-extends the mode byte at bp+e and uses the far receiver at bp+6,
returning with ten-byte far cleanup. Its declaration now expresses that
signed-byte/string/var ABI; its body remains unrecovered. No other generated
callers used the old five-word placeholder. The initialization callee's
receiver ABI was established for the earlier mode forwarders.

Saved initializer/destructor disassembly establishes F1F1 allocation and
free at 2,560 bytes (calls at 3:2fd2 and 3:3253). Twenty string[127] elements
therefore cover the full table; element 18 is +900. The existing receiver
prefix view now names F1F1 without changing F1FA or allocating any storage.
The regression compiles actual declarations, verifies the 2,560-byte heap
calls as well as the existing 512-byte table, and checks all 37 wrapper bytes
outside its two far-call operands. It passes (2.358s); the full build passes.
Receipts: `.scratch/1d23-generated-test.log`,
`.scratch/1d23-recovered-build.log`. Reference hash is unchanged. Final
application placement and the two callee bodies/providers remain open.

## Build-menu mode28 text forwarding, 2026-11-12

**Reproduced (complete body outside calls):** native `3:0x1d50`, 45 bytes,
uses mode 28 and string element 16 (+800) from the same evidenced 2,560-byte
F1F1 table, then forwards its receiver to 3:15e1. Its typed-var declaration
preserves the four-byte native receiver ABI. Both callee signatures and the
full table extent were established in the mode30 entry above.

The actual generated-body regression checks both wrappers in the same fresh
compiler invocation. All 37 bytes outside exactly two far-call operands
agree, including the table field and +800 element address. It passes
(2.608s); full build passes. Receipts: `.scratch/1d50-generated-test.log`,
`.scratch/1d50-build.log`. Reference hash is unchanged. Final application
placement and unrecovered callee bodies/providers remain open.

## Gated background music shutdown, 2026-11-12

**Reproduced (complete body outside bindings):** native `3:0x38c5`, 49
bytes, gates on existing Pair005A[1], calls Stop then Close on the player
at P6456+188, then clears that byte. THintergrund's existing component
layout places MusikMediaPlayer at +188; its following fields also agree
with the existing P6456 receiver view. The source reuses that declaration
and the single existing pointer/gate owners, without new storage.

The native offset inventory has unique entries 25:1ee2 (208 bytes) and
25:1b18 (248 bytes). Both complete bodies were read; their MCI commands are
808 and 804. Actual compiled TMediaPlayer.Stop/Close calls are traced from
the new wrapper and agree on all 196/236 bytes outside their three nested
far calls each. The wrapper agrees on all 33 bytes outside two call operands
and four global displacements, with each repeated global binding consistent.
No player-field, gate, branch or cleanup bytes were excluded.

The actual generated-body regression passes (2.249s); full build passes.
Receipts: `.scratch/38c5-generated-test.log`, `.scratch/38c5-build.log`.
Reference hash is unchanged. Native caller fixups do not independently settle
these two provider edges in the current resolver; complete callee comparison
supports the API identification, without final linked-provider/placement or
nested-runtime-call claims.

## Gated background media eject, 2026-11-12

**Reproduced (complete body outside bindings):** native `3:0x3814`, 60
bytes, gates on Pair005A[1], calls Stop, Eject and Close on P6456+188,
and leaves the gate unchanged. It reuses THintergrund.MusikMediaPlayer.
The full Eject candidate at unique native entry 25:28b5 (246 bytes) was
read alongside Stop/Close; its command is 80d with flag 100 and a +1a2
capability check. The actual compiled Eject callee agrees on all 234 bytes
outside three nested far-call operands. Stop/Close retain the preceding
196/236-byte callee comparisons.

All 40 wrapper bytes outside three call operands and four global
displacements agree, with repeated global references consistent. No player
field, capability, gate, branch or cleanup bytes were excluded. The combined
actual generated-body regression passes (2.271s); full build passes.
Receipts: `.scratch/3814-generated-test.log`, `.scratch/3814-build.log`.
Reference hash is unchanged. Native caller-provider fixups, nested runtime
providers and final application placement remain independently unverified.

## Range selector data integration dependency, 2026-11-12

Native 3:3904 (74 bytes) and 3:394e (76 bytes) scan exactly 23 signed
four-byte lower/upper pairs at logical DS12c0..131b, compare signed DS7044,
and choose the first inclusive match (23 if none). Their counters are signed
bytes and success assigns counter 22. Neither body has callees. The first
writes B5FBE; the second returns a byte with the native two-byte result/local
frame. These types and bounds come from the complete instruction bodies.

The old Data1200 name is not present: the current generated source contains
split padding and set objects. gen_data.py also documents source shifts and
the early block's CE relocation class; the encoded segment data shown in
those pieces is not an independent logical-table witness. The scratch probe
stopped before compilation when the nonexistent Data1200 lookup failed;
no production body or new storage was written. Recovering a contiguous
backing view by assuming that old chunk name would cross unrelated current
owners and rely on the known unexpanded iterated-data model. This is a data
integration dependency on the separately owned loader/data repair, not an
unresolved callee signature or a claim that the signed table type is unknown.
No table constants or conclusions were inferred from encoded DGROUP offsets.
Receipt: `.scratch/3904-proof.log`; resume with a verified logical table owner.

## Build-menu five-field save, 2026-11-12

**Reproduced (complete body outside bindings):** native `3:0x3dd6`, 112
file-backed bytes, writes two bytes each at DS7044/46/48/4a and one byte at
DS704c through the same untyped file. Existing MAP.Pad7044 owns all nine
bytes. All five native call edges resolve to System 33:0cbe. The complete
shared block-I/O implementation was read: file pointer bp+10, buffer bp+c,
count bp+a, optional result pointer bp+6, far cleanup 14; no fake parameters
or replacement runtime were introduced.

Default I/O checking emits five extra IOTest calls and grows the initial
probe to 137 bytes. Scoped I- removes those calls, then I+ restores the
unit's prior checking mode. This preserves the native unchecked behavior.
The corrected complete body agrees on all 82 bytes outside five runtime-call
operands and five consistently rebased buffer addresses. Its actual compiled
BlockWrite entry/common body agrees on all 91 of 97 bytes outside the one
nested near call and two IOResult displacements. The combined actual-body
regression passes (2.218s), and the full build passes. Receipts:
`.scratch/3dd6-io-proof.log`, `.scratch/3dd6-generated-test.log`,
`.scratch/3dd6-build.log`. Reference hash is unchanged. Final file/global
placement and nested runtime providers remain unverified.

The sibling 3:3e46 boundary is not an inventory error: its segment has 16,053
file bytes and minimum allocation 16,054. Its 111 file-backed bytes end with
CA04; the final return-immediate byte is supplied by one-byte loader zero
fill. The public extent-repair preview rejected a 112-byte file-backed claim;
no inventory or managed extent was changed. Receipt:
`.scratch/3e46-extent-check.txt`. A future comparison must distinguish loaded
instruction agreement from raw file-backed bytes.

The complete suite after media recovery ran 134 tests in 39.709s, retaining
exactly eight baseline failures and one skip. Receipt:
`.scratch/check-after-3814.log`; new helper comparisons pass separately.

## Build-menu five-field load, 2026-11-12

**Reproduced (file-backed bytes plus required loader zero):** native
`3:0x3e46` reads the same four words and one byte into existing MAP.Pad7044
through an untyped file. All five native edges resolve to System 33:0cb7.
Its complete read-entry/shared implementation was read with the write entry;
it uses DOS function 3f and the same 14-byte runtime cleanup. Scoped I-
retains the native lack of IOTest calls; I+ restores the prior mode.

The native extent is 111 file-backed bytes and one loader-zero byte, not
112 raw file bytes. The regression asserts that exact segment allocation
relationship before appending the single required zero. All 81 file-backed
non-binding bytes and that zero agree with the compiled complete 112-byte
body. Five buffer addresses must have one common rebase delta; all five
runtime calls must resolve to the same actual read entry. The actual compiled
104-byte read entry/common body agrees on 98 bytes outside one nested near
call and two IOResult displacements. The write regression distinguishes the
otherwise identical caller bodies by their actual read/write callee prefixes.

The combined actual-body regression passes (1.476s); full build passes.
Receipts: `.scratch/3e46-generated-test.log`, `.scratch/3e46-build.log`,
`.scratch/3e46-extent-check.txt`. No native inventory extent was changed.
Reference hash is unchanged. Final file/global placement and nested runtime
providers remain unverified; loaded instruction agreement is not raw file
identity.

## Shared build-menu rectangle text forwarding, 2026-11-12

**Reproduced (complete body outside its call):** native `3:0x15e1`, 207
bytes, copies its by-value short string into the native 256-byte frame and
forwards the image at +17c, font nine, rectangle W0, W2+1, width W4-W0,
flags zero/one and the copied string to GFX 6:23d3. Mode is signed byte;
rectangle row is unsigned byte with the same 256-byte row layout as 015f.
The existing typed receiver/table views preserve every field and bound.
Both previously recovered text wrappers now call this recovered body.

The native call fixup resolves to 6:23d3 through the existing segment-word
chain walker: source3 head1fc, target7, later patch16aa for call16a7. The
current map API omits later links when the head is already a call; this
manual chain receipt is `.scratch/gfx-chain-proof.txt`, not an API-map claim.
That complete 1,413-byte callee
was decoded; its parameter reads establish string bp+6, word bp+a, byte
bp+c, signed words bp+e/+10/+12, font bp+14 and image pointer bp+16,
with twenty-byte far cleanup, agreeing with the existing canonical GFX
prototype. This is ABI evidence, not a new byte verdict for that callee.
The isolated fixture supplies only its evidenced call signature.

All 203 bytes outside the one far-call operand agree, including the implicit
string copy, frame size, image field, rectangle addressing, signed extension,
width subtraction and cleanup. The actual generated-body regression passes
(1.460s), and the full build passes. Receipts: `.scratch/15e1-proof.log`,
`.scratch/15e1-generated-test.log`, `.scratch/15e1-build.log`.
Reference hash is unchanged. Final application placement and the existing
GFX callee's byte/provider result remain open.

## Call-headed internal relocation chains, 2026-11-12

**Verified resolver correction:** internal_call_address_targets recorded a
resolved type2 call head, then skipped that record's remaining loader chain.
A native example is source3 patch1fc, target7: its existing chain walker
reaches patch16aa for call16a7, whose stored offset is 23d3. The primary
record therefore binds that call to GFX segment6; the former map returned
no edge. The same omission hid the media Stop/Eject/Close caller bindings.

The correction walks type2 chains even when their first patch is a call,
while preserving direct-record precedence and the existing type3 handling.
A focused regression first fails in four subcases, then passes with terminal
FFFF/cyclic tails, an intervening non-call word, distinct stored callee
offsets and explicit direct-record precedence. Native assertions independently
confirm text call3:16a7->6:23d3, Stop3:38da->25:1ee2,
Close3:38ea->25:1b18 and Eject3:3839->25:28b5. Receipts:
`.scratch/call-head-red.log`, `.scratch/call-head-native-proof.txt`,
`.scratch/gfx-chain-proof.txt`. This upgrades the earlier entries' unresolved
native caller-provider edges; nested runtime providers and linked placement
remain separate.

The emitter's native-chain snapshot changes from 773 to 969 covered chains
(out of the same 1,973), with 20 strict split pairs and 23 uncovered sibling
chains rather than 40/203. Its unchanged operand rules are checked against
native record addends and chain successors; all three emitter tests pass
(10.815s). Updated those stale coverage expectations and current tool docs.
The full suite then runs 135 tests in 30.971s with only the same eight baseline
failures and one skip. All new body/map comparisons pass. Full build, lint,
metadata, forms and docs checks pass separately. Receipts:
`.scratch/call-head-emit-test.log`, `.scratch/check-call-head-updated.log`,
`.scratch/call-head-build.log`. The NE loader was not modified.

## Overview heading drag callback, 2026-11-12

**Reproduced (complete body outside bindings):** bound callback
`TUebersichtsmap2.UeberschriftbildMouseMove`, native `23:0x3c9b`, 144 bytes.
It requires ssLeft and F19A=1, obtains the cursor point at +1b8 and clamps
cursor-minus-stored-offset coordinates through the native signed LongInt
max/min calls before assigning Left and Top. The upper limits are the
signed screen words minus the current form dimensions; a negative upper
limit is retained. A local packed receiver view names the two existing
four-byte point regions without allocating storage or changing shared fields.

All 112 bytes outside seven call operands and two consistently rebased screen
word displacements agree. Actual compiled max/min callees agree on all 58
bytes each; Left/Top dispatchers agree on all 34 bytes each. The compiled
cursor call binds to USER ordinal 17. No receiver, point, subtraction,
signed-extension, branch, virtual-slot or callback-cleanup bytes were excluded.

The first full build caught WinTypes.TBitmap hiding Graphics.TBitmap in older
bodies. Moving WinTypes to the interface before Graphics fixes lookup in this
unit; the new callback and existing bitmap code now build together. The final
actual generated-body regression passes (2.386s), including both interpolation
bodies and vertical drag. Full build passes. Receipts:
`.scratch/heading-drag-proof.log`, `.scratch/heading-drag-final-test.log`,
`.scratch/heading-drag-final-build.log`. Reference hash is unchanged. Final
application placement, global placement and dynamic SetBounds providers remain
unverified.

## Horizontal inverse mapper dependency, 2026-11-12

**Reproduced (complete body outside runtime calls):** native `23:0x26a8`,
221 bytes, takes a LongInt at bp+a/+c and the far receiver at bp+6. The old
source declared the receiver first and LongInt last; no generated callers
used that declaration. The new signature puts the value first and typed-var
receiver last before recovering its horizontal-drag caller.

The native geometry rows have stride b0, with signed bounds at +68/+6c.
The old TRec176 actually occupied only 110 bytes. This mapper now reuses the
existing canonical TGrid8 cell layout (22 eight-byte cells per row), with
signed Integer casts on cell 13's W0/W2. It preserves the signed byte row,
16-bit width subtraction/increment before sign extension, six LongInt locals,
formula order, eight-byte cleanup and native zero-division behavior. The
forward mapper's remaining old view is being resolved separately.

All 209 bytes outside exactly three runtime-call operands agree. Native
fixups identify two System multiplications at 33:14a4 and signed division
at 33:14e1. Complete actual compiled entries agree on 59/61 and 162/166
bytes, excluding only the common CPU-byte displacement and the division
error-handler jump; all CPU references must share one rebase delta. The
actual generated-body regression passes (2.397s), and full build passes.
Receipts: `.scratch/26a8-proof.log`, `.scratch/26a8-generated-test.log`,
`.scratch/26a8-build.log`, `.scratch/native-math-runtime.asm`.
Reference hash is unchanged. Final placement, geometry allocation extent and
the nested division-error provider remain unverified.

## Horizontal forward mapper and obsolete view, 2026-11-12

**Reproduced (complete body outside runtime calls):** native `23:0x25cb`,
221 bytes, maps signed F1CA between F1C8/F1C6 into the same rectangle-width
interval used by the inverse. It now takes a typed-var receiver and uses
canonical TGrid8 cell 13, signed W0/W2, preserving the native b0 row stride,
16-bit width arithmetic, six LongInt locals, formula order and far cleanup.
All five local calls were changed from pointer expressions to receiver views.
No other generated units call this function.

Both horizontal mappers now use the existing correct grid type, so the unused
TRec176/TArr176/PArr176 view (actually 110 bytes per row) was removed. No
allocation, data contents or object layout changed. The original grid's full
allocation bound remains separate from the observed row stride.

All 209 bytes outside three runtime-call operands agree. The actual runtime
multiplication/division comparisons described in the preceding entry now run
for both horizontal directions, including common CPU-cell rebasing. The
combined actual-body regression passes (2.285s); full build and caller/source
checks pass. Receipts: `.scratch/25cb-generated-test.log`,
`.scratch/25cb-build.log`, `.scratch/25cb-native-direct.asm`.
Reference hash is unchanged. Final placement and the nested error provider
remain unverified; no raw linked equality is claimed.

## Overview horizontal drag callback, 2026-11-12

**Reproduced (complete body outside calls):** bound callback
`TUebersichtsmap2.MenubildMouseMove`, native `23:0x2e01`, 152 bytes. It
requires ssLeft and F19A=0d, subtracts signed F1BC from X, and clamps the
word temporary to zero or the active geometry row's signed W6C minus 14.
It preserves the native branch order when that upper limit is negative.
The signed row and b0 stride use the existing canonical grid type.

The callback forwards a signed LongInt position to the corrected inverse
mapper, truncates its result into the native word local, subtracts signed
F1B0 and calls 2869. Its six-byte frame includes the unused third word slot;
the source retains that slot without inventing behavior. Native fixups
confirm both direct targets. Both complete immediate callees were read:
26a8 (221 bytes) and the 2869 clamp/restore/redraw/scroll body (114 bytes).

All 144 bytes outside exactly two far-call operands agree, including guards,
row/field offsets, signed arithmetic, locals and fourteen-byte cleanup.
The compiled call targets agree on all 209/102 bytes outside their own three
calls. The fixture uses the actual generated mapper and 2869 bodies with
canonical record declarations; the latter's nested helper signatures remain
explicit fixture stubs. The combined eight-body regression passes (3.331s),
and full build passes. Receipts: `.scratch/menu-drag-generated-test.log`,
`.scratch/menu-drag-build.log`. Reference hash is unchanged. Final placement,
geometry allocation bounds and nested repaint/scroll providers remain open.

## Build-menu discrete selector, 2026-11-13

**Reproduced (complete body outside calls):** native `3:0x237f`, 121 bytes,
divides its signed word argument by 15, adds the current mode's base word,
and accepts only a nonnegative result no greater than that mode's limit
minus one. It stores the selected word, then forwards the receiver to 1a43
and 16c8. Both native call targets are verified through relocation chains.
Their complete bodies were read: 283/591 bytes, far receiver at bp+6 and
four-byte cleanup. The formerly two-word 1a43 declaration now uses untyped
var; its body remains unrecovered. No other generated caller used it.

The saved initializer/destructor establish F1ED allocation/free of 24 bytes
(calls 3:3017 and 3:3215), with an initializer loop over modes 9..20. The
existing receiver prefix now names the byte mode and both twelve-word field
arrays at physical 1ae/1c6, plus the heap base table pointer at 1ed. Array
lower bound nine reproduces the native 19c/1b4 indexed displacements and
minus-12 pointer bias. The prefix extent and existing F1EC/F1F1/F1FA offsets
remain unchanged; no production storage was added.

All 113 bytes outside exactly two far-call operands agree, including signed
division, parameter-slot updates, both range guards, word stores and cleanup.
The actual generated-body regression passes (2.284s), retaining the hit/text
checks and verifying both compiled 24-byte heap calls. Heap-call inspection
now uses instruction predecessors, covering short immediate pushes as well
as the existing 512/2,560-byte cases. Full build passes. Receipts:
`.scratch/237f-generated-test.log`, `.scratch/237f-build.log`.
Reference hash is unchanged. Final placement and the unrecovered redraw/update
callee bodies remain open.

## Build-menu window drag callback, 2026-11-13

**Reproduced (complete body outside bindings):** bound callback
`TBaumenue.BaumenuebildMouseMove`, native `3:0x0461`, 134 bytes. It checks
F1EB=2 before ssLeft, obtains the cursor position and clamps cursor-minus-
offset coordinates through signed LongInt max/min before assigning Left/Top.
The original negative-upper-limit behavior and fourteen-byte cleanup remain.
The receiver prefix now names only the previously opaque F1EB byte.

Local TPoint absolute views reuse MAP.P6042 and MAP.P6046, each an existing
four-byte owner. No storage was added. The cursor call's address must equal
the X read address, X/Y stay two bytes apart, and both point owners preserve
their common rebase relationship. The screen-word pair has its own consistent
rebase. All 92 bytes outside seven call operands and seven address/displacement
words agree; no guard, point field, signed extension, form field or branch
bytes were excluded.

Actual compiled max/min bodies agree on all 58 bytes each and Left/Top
setters on all 34 each. The cursor import is USER ordinal 17. The actual
class component and private-state declarations are retained in the fixture.
The combined generated-body regression passes (4.753s); full build passes.
Receipts: `.scratch/baufen-drag-generated-test.log`,
`.scratch/baufen-drag-build.log`. Reference hash is unchanged. Final placement,
dynamic SetBounds providers and the unrecovered mouse-down setup remain open.

## Build-menu buffer release and hide, 2026-11-13

**Reproduced (complete body outside calls):** native `3:0x3203`, 141 bytes,
releases F1ED/F180/F184/F1F1/F1F5/F1FA with sizes 24, 12, 1920, 2560,
3072 and 512, then calls Hide. Native relocation chains bind the first six
calls to System33:019c and the final call to Forms30:56ce. The final Hide
call is part of the body, rather than another heap operation. The sole
native direct caller is GFX6:3997; no generated caller currently uses the
old two-word declaration. The new typed-var receiver retains four-byte cleanup.

The receiver view names F180 as the initializer-owned twelve-byte mode table,
and F184/F1F5 as opaque pointer owners with the complete observed extents.
The remaining private regions stay opaque. This preserves all prior fields
and the prefix extent without allocating storage or guessing buffer contents.

All 113 bytes outside seven far-call operands agree. All compiled free calls
share the same actual System entry, whose 28/32 non-relative bytes agree.
The actual 19-byte Hide body agrees outside its one call, and its nested
57-byte visibility setter agrees on all 53 bytes outside its delegate call.
That setter's loading/visibility flag operations distinguish the API from
unrelated Boolean wrappers. The 12-byte mode extent is also verified through
compiled allocation/free calls, alongside 24/512/2560-byte typed views.

The combined actual-body regression passes (36.145s); full build passes.
Receipts: `.scratch/3203-generated-test.log`, `.scratch/3203-build.log`,
`.scratch/form-hide-native.asm`, `.scratch/hide-set-visible-native.asm`.
Reference hash is unchanged. Final placement and the heap/visibility setters'
nested providers remain independently unverified.

## Build-menu destroy callback, 2026-11-13

**Reproduced (complete body outside calls):** bound `TBaumenue.FormDestroy`,
native `3:0x3175`, 142 bytes, releases nine object references at 188..1a8.
The receiver prefix now names that existing 36-byte region as nine TObject
references. Concrete bitmap classes are not inferred from encoded VMT data;
the native calls all bind to the generic System33:20c4 object-free routine.
The callback retains nine explicit calls, no loop/local frame, no pointer
clearing and the native eight-byte event cleanup.

All 106 bytes outside nine far-call operands agree. All actual compiled
calls share one target whose complete 27 bytes agree without exclusions,
including the nil check and virtual destructor slot minus four. Dynamic
destructor providers remain separate from this code agreement.

The initial fixture copied the shorthand implementation header and omitted
its inherited Sender parameter. Copying the actual class declarations fixes
the fixture; production already inherited that correct event signature.
The final combined generated-body regression passes (5.191s), and full build
passes. Receipts: `.scratch/baufen-destroy-final-test.log`,
`.scratch/baufen-destroy-build.log`, `.scratch/object-free-native.asm`.
Reference hash is unchanged. Original instance allocation extent, resource
construction and final linked placement remain unverified.

## Overview menu caption forwarding, 2026-11-13

**Reproduced (complete body outside bindings):** native `23:0x3eee`, 145
bytes, forwards the menu image, font nine, cell 21's X, signed Y+8 and
signed width W2-W0, flags zero/one and the string at bank pointer+0d00 to
GFX6:23d3. The canonical grid preserves the native signed row and b0 stride.
The receiver is now typed var; all three local pointer-valued calls were
updated to receiver views. No other unit's callers changed.

The pointer occupies the first four bytes of existing MAP.Pad734E (20 bytes).
A local packed prefix keeps the preceding 0d00 bytes opaque and names only
the observed short string. This is an allocation-free view through the
referenced text, not a claim that the complete bank extent or earlier fields
are known. No text or initialized data was inferred from encoded DGROUP.

All 139 bytes outside the single far-call operand and bank-pointer
displacement agree. Native fixups confirm the renderer identity, whose
complete parameter ABI was established in the shared BAUFEN text entry.
The fixture uses that signature without claiming a new renderer byte verdict.
The combined nine-body overview regression passes (2.070s); full build passes.
Receipts: `.scratch/3eee-generated-test.log`, `.scratch/3eee-build.log`.
Reference hash is unchanged. Complete bank extent, initialization and final
linked placement remain unverified.

The full suite after the preceding destroy callback ran 135 tests in
243.668s with exactly eight baseline failures and one skip. Receipt:
`.scratch/check-after-destroy.log`. Specific new body comparisons pass.

## Reset-view alignment correction, 2026-11-13

**Corrected operand binding:** the earlier 37de view assumed Pad1751 began
one byte after G6EE8. A compiler probe of the canonical declarations shows
word alignment: Pad1751 begins two bytes after G6EE8 and ends at G6F04,
28 bytes after G6EE8. The old view consequently wrote each reset field one
byte too high, despite agreeing outside masked global displacements.

The regression now copies that complete declaration block, captures actual
addresses through an untyped-var probe, and asserts both boundaries and every
reset field against the native G6EE8-relative offset. It first fails with
3361 versus 3360. The corrected packed view remains entirely within the
existing 26-byte Pad1751 owner: flags at +8, word at +16, LongInt at +18.
No MAP declaration or production storage changed. Its last four bytes remain
opaque and untouched. The same complete 54-byte body still agrees on all
44 non-binding bytes, now with independent field-binding assertions.

The combined regression passes (2.080s), and full build passes. Cached the
immutable compiled function inventory once per fixture. Receipts:
`.scratch/map-tail-layout-final.log`, `.scratch/reset-layout-red.log`,
`.scratch/reset-aligned-green.log`, `.scratch/reset-aligned-build.log`.
This supersedes the earlier Pad1751 offset interpretation; its old masked
comparison alone did not establish correct storage identity. Final linked
placement and the separate early-data gate binding remain unverified.

## MIDI volume scaling, 2026-11-13

**Reproduced (complete body outside bindings):** native `3:0x35f0`, 142
bytes, stores its LongInt input at 6330, evaluates the three native multiply
operations for `value*655 + (value*655)*65536`, stores the result at 6f00,
and calls MIDI output volume for the player's DeviceID and DeviceID+1.
Both status results go to the native unused word local. Input is not clamped;
32-bit wrapping, evaluation order and four-byte cleanup are preserved.
The existing OPTION caller and LongInt ABI remain unchanged.

Local views reuse the four-byte P6330 owner and the complete 26-byte
Pad1751 owner. The scaled value occupies its final four bytes (+22), ending
exactly at G6F04, as independently checked by the boundary probe. All repeated
low/high/global references must retain consistent bindings. No storage or MAP
declaration changed.

An initial waveOut spelling matched masked instruction bytes but imported
MMSYSTEM ordinal 416. The native chains specify ordinal 212; midiOutSetVolume
produces the required two imports. The persistent regression checks both
native and compiled import chains. All 94 bytes outside five call operands
and fourteen global displacements agree. All three compiled multiply targets
share one entry matching 59/61 bytes outside its CPU-cell displacement.

The actual generated-body regression passes (3.430s), and full build passes.
Receipts: `.scratch/35f0-midi-proof.log`, `.scratch/35f0-generated-test.log`,
`.scratch/35f0-build.log`. Reference hash is unchanged. Final placement, player
setup and actual audio-device behavior remain unverified.

## Vertical scroll release, 2026-11-13

**Reproduced (complete bodies outside call operands):** bound
`TUebersichtsmap2.NSScrollBildMouseUp`, native `23:0x24a1`, 222 bytes,
restores pressed regions 8 then 6 when their flags are set, selects bitmap
slot 206 or 20a using signed row byte 213, clears each flag, refreshes the
image, clears drag byte 1a5, and stops the vertical timer. Preserved the
unused four-byte frame and sixteen-byte event cleanup. The duplicate free
candidate is not the native method binding and remains unchanged.

Read the restore callee's complete 363-byte body at 31f8 and its Image
Canvas, Bitmap Canvas and Canvas Handle SDK bodies. Its existing untyped
var parameters correctly pass addresses of pointer slots: the native loads
the slot pointer and then the component pointer. No ABI change was needed.
The persistent comparison now includes this actual generated restore body;
all 343 bytes outside its five calls agree. All 194 non-call bytes of the
new callback agree; all seven native call identities are asserted, four
compiled restore targets are compared, and both compiled Refresh targets
match the complete native 19-byte SDK body. The timer body has its separate
existing complete-body regression.

The expanded overview regression passes (4.488s), and the full build passes.
Receipts: `.scratch/24a1-native.asm`, `.scratch/31f8-callee.asm`,
`.scratch/24a1-test.log`, `.scratch/24a1-build.log`. These are instruction
comparisons with explicit call bindings, not raw linked equality. Resource
allocation bounds, stock renderer internals and interactive UI behavior
remain unverified.

## Music filename-bank dependency, 2026-11-13

**Blocked by separately owned logical data:** native `3:0x3850` (117
bytes) and `3:0x367e` (352 bytes) index a filename table at DGROUP 31d6
with a thirteen-byte stride. The cycling body wraps the signed index at 6
and consults seven flag bytes 6ef2..6ef8, establishing seven short strings
of maximum length twelve, spanning 31d6..3230. The string runtime bodies
15cd, 164c and 15e7 establish copy, concatenate and bounded assignment;
the latter installs the result in player field 1cb with maximum 255.
Read the complete native media Open (776 bytes), Play (394 bytes) and
Position (95 bytes) bodies, as well as the already inspected Stop, Eject
and Close bodies. Their signatures and state roles are resolved.

Current generated DataVal ends at encoded offset 2d78, so there is no source
owner or even a complete backing span for logical 31d6..3230. Accessing a
made-up Data3000, wrapping the offset into encoded data, or introducing a
second initialized copy would violate ownership. The coordinator assigned
iterated-data expansion and regeneration to G04; no loader or data-generator
change is made here. Once its logical bank owner is integrated, use the
seven string[12] entries, a view of the existing path owner at logical 4f06,
and the already boundary-checked Pad1751 fields (+16 index, +18 position).
The two bodies remain empty pending that concrete integration dependency.
Receipts: `.scratch/3850-native.asm`, `.scratch/music-start-context.asm`,
`.scratch/music-string-runtime.asm`. No conclusion depends on unexpanded
segment-34 data contents.

## Build-menu rectangle restore, 2026-11-13

**Reproduced (complete body outside calls):** native `3:0x1468`, 154
bytes, selects bitmap 190 or 194 from byte 1ec, obtains the image 17c
canvas, and restores an inclusive rectangle with SRCCOPY. The new header
names four signed coordinates and an untyped-storage-free receiver view;
there are no generated callers to change. The source handle remains
uninitialized for mode values other than 1 or 2, as in the native body.
Named image field 17c replaces four bytes of the existing opaque prefix;
all following offsets and allocation ownership remain unchanged.

All 126 bytes outside seven call operands agree. The regression asserts
native SDK callee identities and compares each compiled 45-byte Handle
getter on all 41 non-call bytes, retaining its indirect virtual-call bytes.
It also requires GDI ordinal 34 for the native and compiled BitBlt calls.
Explicit Graphics.TBitmap avoids the implementation WinTypes bitmap-record
name collision. Full build passes and the expanded actual-body regression
passes (4.108s). Receipts: `.scratch/next-native.asm`,
`.scratch/1468-build.log`, `.scratch/1468-test.log`. Final placement and
interactive drawing behavior remain unverified.

## Nested overview keyboard pan, 2026-11-13

**Reproduced (complete body outside calls):** native `23:0x4c59`, 60
bytes, is a near procedure nested in the FormKeyDown method. Its two signed
coordinate words are followed by a parent-frame word; SS:[parent+6] yields
Self. Read the complete parent body and both game callees before changing
the declaration. The helper pans the map, updates both scroll positions,
and refreshes MapBild. It now lives in the method's local declarations,
with one canonical source body and no standalone duplicate or interface
export. The address anchor and managed identity still name Proc23_4C59.

All 48 non-call bytes agree, including parent-frame loads and near ret 6;
the three native callee identities are asserted and compiled Refresh matches
all 19 native bytes. The expanded fixture also compares the existing pan
body at 1a6e (518 bytes, all 454 non-call bytes) and paired scroll update at
1e25 (37 bytes, all 29 non-call bytes). No implementation change was needed
for those dependencies.

Delphi removes the nested helper while its production parent is still
empty. The fixture copies the actual parent declaration and nested body,
then adds a synthetic call in the empty parent solely to retain it. This
proves its compilation in the required stack context, not its presence in
the current full image. The next parent recovery will supply native calls.
Full build passes; the expanded regression passes (3.050s). Receipts:
`.scratch/4c59-native.asm`, `.scratch/4c59-context.asm`,
`.scratch/4c59-build.log`, `.scratch/4c59-test.log`. Final linked placement
and UI behavior remain unverified.

## Overview mode-painter bindings, 2026-11-13

**Reproduced (complete body outside explicit bindings):** dependency
`23:0x303e`, 442 bytes, toggles modes 16..20, restores region 15, draws the
selected 32x32 symbol, refreshes the menu and redraws the map. Replaced
empty local Canvas/Handle/BitBlt/Refresh wrappers with the corresponding
stock APIs. The original pointer receiver declaration added thirty bytes
of repeated base loads; an ABI-equivalent var record preserves the native
alias. Updated all five calls in this unit; no caller exists in another
unit. No storage or field layout changed.

All 400 bytes outside ten call operands and one two-byte CS dispatch-table
address agree. The persistent regression also checks all five table entries
relative to the body, all resolved native call identities, and both complete
19-byte compiled Refresh targets. The existing canonical row stride,
signed mode fields and lower-bound-16 symbol view are reused. A separate
chain assertion verifies GDI ordinal 34 in both images. Actual-body
regression passes (4.984s). Receipts: `.scratch/overview-key-callees.asm`,
`.scratch/303e-test.log`, `.scratch/303e-import-proof.txt`,
`.scratch/303e-build.log`. This establishes the caller dependency for the
keyboard callback; it does not establish final placement or symbol-bank
allocation bounds.

## Overview keyboard callback, 2026-11-13

**Reproduced (complete body outside explicit bindings):** bound
`TUebersichtsmap2.FormKeyDown`, native `23:0x4c95`, 415 bytes. Empty or
Shift-only modifiers select five modes, pan by twenty units through the
eight native cursor/keypad pairs, close on Enter/Escape, raise the main
window on Space, and forward other keys with Sender, the key reference,
Shift and the native main-window receiver. Alt+F4 writes FF before closing;
other modifier combinations do nothing. The source case order preserves
the sparse compare chain and fourteen-byte event cleanup.

All 359 bytes outside nine far-call operands, eight near displacements and
two global references agree. The persistent regression verifies all eight
near edges to the measured 60-byte nested helper, both main-window global
references, all native far identities, and compiled calls to the measured
mode/close bodies. The existing close body also agrees on all 26 of its
44 bytes outside four calls and one global. DATWIN's complete 1035-byte
native body was read to establish its actual four-argument contract; the
fixture uses its canonical declaration without claiming its empty test
provider is a native implementation.

Removed the helper fixture's temporary synthetic root: the actual parent
now keeps it alive. Full build and actual-body regression pass (5.327s).
An independent check of bin/main/HOLIDAY.EXE finds the parent at zero-based
segment 2:32fa, all 359 non-binding bytes, its preceding helper's 48
non-call bytes and all eight near edges. Receipts:
`.scratch/4c95-build.log`, `.scratch/4c95-test.log`,
`.scratch/check-key-full-image.py`, `.scratch/4c95-full-image-proof.txt`.
Final layout/raw equality and interactive keyboard behavior remain unverified.

## Overview toggle mouse-down, 2026-11-13

**Reproduced (complete body outside calls):** bound
`TUebersichtsmap2.UmschaltbildMouseDown`, native `23:0x1c74`, 173 bytes,
handles only the left button. Flag 19f selects bitmap slot 1f6 or 1f2;
the callback records pressed mode 4, copies the 16x16 region to image 180,
refreshes it and requests sound 8. Native four-byte locals and sixteen-byte
cleanup are preserved. Existing fields and storage are reused.

All 137 bytes outside nine call operands agree. The persistent regression
asserts the native bitmap/image Canvas and Handle targets, Refresh and sound
identities, and compares the compiled Refresh body to all 19 native bytes.
Read sound 20:30b6's complete 143-byte body, establishing its word argument
and retf 2. Its canonical declaration is used by the test provider without
claiming an audio implementation match. Full build passes and the expanded
actual-body check passes (8.358s). Receipts: `.scratch/1c74-native.asm`,
`.scratch/toggle-sound-callee.asm`, `.scratch/1c74-build.log`,
`.scratch/1c74-test.log`, `.scratch/1c74-necompare.log`. The earlier overall
comparison was interrupted after the successful build and is rerun separately.
Final layout, raw equality and interactive drawing/audio remain unverified.

## Build-menu mode rectangle, 2026-11-13

**Reproduced (complete body outside calls):** native `3:0x11ce`, 422
bytes, selects bitmap 190/194 using row byte 1ec and restores the signed
mode's inclusive hit-table rectangle to image 17c. Reuses the full measured
512-byte hit table and existing bitmap owners. Both native word locals and
the undefined source handle for rows other than 1/2 are preserved.
The signed-byte argument is established by its own repeated byte loads and
sign extensions, and by the variable-mode caller at 1502. A var record
receiver preserves native base reuse. Updated all five local callers;
there are no callers in other units.

All 394 bytes outside seven calls agree. The expanded regression also
checks all 15 non-call bytes of each 19-byte forwarder at 1cff, 2265 and
236c, their native identities and their compiled destinations at the full
measured helper. Existing text-forwarder checks continue to pass. Native
SDK targets are asserted against the already read Canvas/Handle bodies.
Full build and actual-body regression pass (6.027s). Receipts:
`.scratch/3-11CE.asm`, `.scratch/1502-native.asm`,
`.scratch/11ce-build.log`, `.scratch/11ce-test.log`. Final placement and
runtime rendering behavior remain unverified.

## Build-menu text row, 2026-11-13

**Reproduced (complete body outside calls):** native `3:0x1502`, 223
bytes, takes a signed mode, flag and font words, a by-value short string
and a var receiver. Its implicit string copy creates the native 256-byte
frame. It restores the mode rectangle, then passes image 17c, the supplied
font, W0, W2-1, width W4-W0, zero style, the supplied flag and the string
to the existing GFX text renderer. Fourteen-byte cleanup and native
signed/unsigned index extensions are retained. There are no generated
callers whose declaration needs updating.

All 215 bytes outside two calls agree. The expanded regression checks the
native 11ce/6:23d3 identities and requires the first compiled call to reach
the complete measured 422-byte restore helper. The text-renderer ABI and
its complete native body were already read for the shared 15e1 recovery;
the fixture uses its canonical declaration without claiming the test stub
implements that renderer. Full build and actual-body regression pass
(9.076s). Receipts: `.scratch/1502-native.asm`,
`.scratch/1502-build.log`, `.scratch/1502-test.log`. Final placement and
interactive rendering remain unverified.

## Build-menu list row, 2026-11-13

**Reproduced (complete body outside calls):** native `3:0x1917`, 276
bytes, takes a signed row, byte selection flag, by-value short string and
var receiver. The native 258-byte frame holds the string copy and one
signed Y word. Y is hit-cell-8 top plus two plus row times fifteen, with
native sixteen-bit wrapping. The rectangle restore spans Y+1 through Y+15;
text starts at left+2, Y with width 200. Any nonzero selection byte chooses
font 10; zero chooses font 9. No row clamp is introduced.

All 264 bytes outside three calls agree. The regression asserts native
1468/23d3/23d3 identities and requires the first compiled call to reach
the complete measured rectangle helper. Both renderer calls use the
canonical twenty-byte ABI. There are no generated callers to update.
Full build and actual-body regression pass (12.029s). Receipts:
`.scratch/3-1917.asm`, `.scratch/1917-build.log`,
`.scratch/1917-test.log`. A fresh full suite completed: 135 tests in
193.275s, exactly the same eight baseline failures and one skip. Failure
identities match `.scratch/check-after-destroy.log`; the current receipt is
`.scratch/check-after-listrow.log`. Final placement and interactive rendering
remain unverified.

## List population row-limit backing, 2026-11-13

### Claim and confidence

**Blocked by incorrect initialized backing:** native `3:0x1a43`
(`0x00031a43`, complete 283-byte body) reads two signed row limits at
DGROUP 14ca/14cc. Logical values are 7/11; the encoded views would give
27749/25975. Introducing those encoded views would let the loop overrun
its measured row table. This is a data integration dependency, not an
unknown signature or receiver layout.

### Inputs

- Reference SHA-256: `dfdfe07f7cc34cc1717c1a1419f2ab773a13d074e8bbcb0d33659c3e6575dd07`.
- Source: `src/main/BAUFEN.PAS`, `Proc3_1A43`, empty at revision `28362d5`.
- Delphi 1 Win16 Docker profile; probe switch `-$S-`; no new build or byte verdict for this empty body.
- Complete callee `3:1917`, 276 bytes, is now recovered with all 264 non-call bytes checked.

### Evidence

Reused `.scratch/3-1A43.asm` and read its complete callee at
`.scratch/3-1917.asm`. The native access is `[mode*2+14c8]`, with modes
1/2 established by the initializer at `3:2a17`. Its twelve-entry CS table
at 1a2b sends mode 16 directly to exit and the other eleven cases to the
loop. The receiver's count bytes, selected-index words and 160-byte rows
of eight-byte cells are bounded by the existing allocation/free evidence.

`uv run --frozen python .scratch/check-iterated-limits.py` expands the
257 bounded NE records in scratch only: 11641 encoded bytes become 19074
logical bytes, matching the coordinator's independently reported extent.
The four row-limit bytes give encoded words 27749/25975 versus logical
7/11. Receipt: `.scratch/iterated-limits-proof.txt`. This is a rejecting
control against aliasing Data1400[CA] in the current encoded DataVal.
No loader, data generator or initialized storage was modified.

### Interpretation

The procedure's two locals, loop, receiver fields and string-row callee are
resolved. Current DataVal contains encoded data, so it cannot supply this
four-byte logical initialized object correctly. A new literal array would
create a second storage owner and conceal the separately assigned loader
repair. No conclusion uses raw segment-34 offsets as logical addresses.

### Next action

After G04's logical-data regeneration is integrated, bind the canonical
four-byte owner at 14ca and recover the loop with its mode-16 bypass and
7/11 row limits. Keep the current body empty until that backing is correct.

## Shared build-menu bitmap region, 2026-11-13

**Reproduced (complete body outside bindings):** native `3:0x1d7d`, 240
bytes, obtains the shared bitmap at 54bc, then copies source (0,0) into
image 17c's inclusive hit-cell-1 rectangle for the current unsigned row.
Reuses MAP.ShutdownObjects[1], the second slot in the existing nine-reference
owner, with no additional storage or inferred native array declaration.
The array grouping remains the documented reconstruction choice. Two word
locals and four-byte cleanup are retained; there are no generated callers
to update.

All 218 bytes outside five call operands and one global displacement agree.
The regression copies the canonical MAP declaration block and independently
captures its addresses: the 1064-byte preceding span ends at the reference
array, slot 1 is four bytes after slot 0, and the nine slots end at +36.
The compiled bitmap operand must equal the captured slot-1 address, rather
than merely agreeing after masking. Native Canvas/Handle identities are
also asserted. Full build and actual-body regression pass (9.179s).
Receipts: `.scratch/3-1D7D.asm`, `.scratch/1d7d-build.log`,
`.scratch/1d7d-test.log`. The preceding full-suite result is 135 tests,
the same eight baseline failures and one skip; this new helper has its
separate targeted check. Final placement and runtime drawing remain
unverified.

## Private build-menu bitmap region, 2026-11-13

**Reproduced (complete body outside calls):** native `3:0x1374`, 244
bytes, copies bitmap field 19c (existing F188[5]) to image 17c's inclusive
hit-cell-10 rectangle, with source (0,0) and SRCCOPY. Reuses the measured
nine-reference receiver prefix and full hit table; no allocation changes.
Both word locals and four-byte cleanup are preserved. The one current
caller at 1d12 now passes the receiver through a typed var view.

All 224 bytes outside five calls agree. The regression asserts native
Canvas/Handle targets and verifies the complete 17-byte wrapper on all
13 non-call bytes, including its destination at the measured helper.
Full build and actual-body regression pass (6.449s). Receipts:
`.scratch/3-1374.asm`, `.scratch/1374-build.log`,
`.scratch/1374-test.log`. Final placement and interactive drawing remain
unverified.

## Second private bitmap variant, 2026-11-13

**Reproduced (complete body outside calls):** native `3:0x1e6d`, 244
bytes, copies existing bitmap field 1a0 (F188[6]) to image 17c's inclusive
hit-cell-10 rectangle. A complete disassembly diff against 1374 changes
only the bitmap field and call bindings; the rectangle remains cell 10.
The source retains two word locals, source (0,0), SRCCOPY and four-byte
cleanup. There are no current generated callers to update and no storage
changes.

All 224 bytes outside five calls agree. The persistent regression asserts
native Bitmap Canvas, Image Canvas and Handle identities; every field and
coordinate operand remains unmasked. Full build and actual-body regression
pass (3.281s). Receipts: `.scratch/3-1E6D.asm`,
`.scratch/1e6d-build.log`, `.scratch/1e6d-test.log`. Final placement and
interactive drawing remain unverified.

## Build-menu region four, 2026-11-13

**Reproduced (complete body outside calls):** native `3:0x2171`, 244
bytes, copies bitmap field 1a4 (existing F188[7]) into image 17c's inclusive
hit-cell-4 rectangle. The complete native diff establishes both the source
slot and all six changed coordinate displacements. Retains two word locals,
source (0,0), SRCCOPY and four-byte cleanup. No generated callers or storage
owners need changing.

All 224 bytes outside five calls agree. The regression retains all field
and coordinate bytes and asserts the native Canvas/Handle identities.
Full build and actual-body regression pass (8.793s). Receipts:
`.scratch/3-2171.asm`, `.scratch/2171-build.log`,
`.scratch/2171-test.log`. Final placement and runtime drawing remain
unverified.

## Build-menu region six, 2026-11-13

**Reproduced (complete body outside calls):** native `3:0x2278`, 244
bytes, copies bitmap field 1a8 (existing F188[8]) into image 17c's inclusive
hit-cell-6 rectangle. The complete native diff establishes the source slot
and all six coordinate displacements. Two word locals, source (0,0),
SRCCOPY and four-byte cleanup are unchanged. No existing generated callers
or storage declarations need changing.

All 224 bytes outside five calls agree. The regression keeps every field
and coordinate operand unmasked and asserts native Canvas/Handle targets,
including the terminal relocation-chain Image Canvas call. Full build and
actual-body regression pass (6.193s). Receipts:
`.scratch/3-2278.asm`, `.scratch/2278-build.log`,
`.scratch/2278-test.log`. Final placement and runtime drawing remain
unverified.

## Overview toggle release, 2026-11-13

**Reproduced (complete body outside calls):** bound
`TUebersichtsmap2.UmschaltbildMouseUp`, native `23:0x1d21`, 260 bytes,
handles only the left button. Pressed tag 4 and the original 0..16 hit test
control the toggle and map redraw. Flag value 1 becomes 0; every other
value becomes 1. The normal bitmap comes from slot 1ee or 1ea, followed
by image refresh, sound 10 and tag clearing inside the left-button branch.
Both word locals and sixteen-byte event cleanup are preserved. The duplicate
free candidate remains outside the native method binding.

All 212 bytes outside twelve call operands agree. The persistent regression
asserts native internal targets, compares the complete 53-byte hit predicate
without exclusions, and compares both complete 19-byte Refresh targets.
A separate native/compiled chain check requires GDI ordinal 34 for BitBlt.
The existing redraw and sound declarations retain their reviewed contracts;
no fixture-stub implementation verdict is implied.

Full build and actual-body regression pass (73.881s). Receipts:
`.scratch/1d21-native.asm`, `.scratch/1d21-build.log`,
`.scratch/1d21-test.log`, `.scratch/check-toggle-up-import.py`,
`.scratch/1d21-import-proof.txt`. Final layout/raw equality and interactive
mouse behavior remain unverified.

## Build-menu bitmap and caption, 2026-11-13

**Reproduced (complete body outside calls):** native `3:0x1f61`, 264
bytes, copies bitmap field 198 (existing F188[4]) into image 17c's inclusive
hit-cell-30 rectangle, then draws text row 31 with F1F1 entry 18 at offset
900. The full measured 20-string table and hit table supply both views.
Source (0,0), SRCCOPY, two word locals and four-byte cleanup are retained.
There are no generated callers to update or new storage declarations.

All 240 bytes outside six calls agree. The regression asserts native
Canvas/Handle identities and the final 15e1 identity; the compiled final
call must target the full measured 207-byte text helper. The mode constant,
string displacement, bitmap field and every coordinate operand remain
unmasked. Full build and actual-body regression pass (83.285s). Receipts:
`.scratch/3-1F61.asm`, `.scratch/1f61-build.log`,
`.scratch/1f61-test.log`. Final placement and runtime drawing remain
unverified.

## Second bitmap caption, 2026-11-13

**Reproduced (complete body outside calls):** native `3:0x2069`, 264
bytes, copies existing bitmap field 198 into image 17c's inclusive
hit-cell-28 rectangle, then draws text row 29 with F1F1 entry 16 at offset
800. A complete native diff against 1f61 establishes precisely the changed
rectangle coordinates, text mode, string displacement and call bindings.
Two word locals, source (0,0), SRCCOPY and four-byte cleanup are retained.
No generated callers or storage definitions need changing.

All 240 bytes outside six calls agree. The regression asserts native
Canvas/Handle targets and binds the final call to the actual measured
207-byte 15e1 helper. All field, text and geometry operands remain
unmasked. Full build and actual-body regression pass (3.378s). Receipts:
`.scratch/3-2069.asm`, `.scratch/2069-build.log`,
`.scratch/2069-test.log`. A fresh full suite completes 135 tests in
94.866s, with exactly the same eight baseline failure identities and one
skip as the previous full suite; receipt `.scratch/check-after-captions.log`.
Final placement and runtime drawing remain unverified.

## Map-drag geometry backing, 2026-11-13

### Claim and confidence

**Blocked by incomplete initialized backing:** bound
`TUebersichtsmap2.MapBildMouseMove`, native `23:0x39b1`
(`0x001739b1`, 250 bytes), indexes an initialized four-record geometry
object at logical DGROUP 3d80..3dcf. Each record has ten signed words,
stride twenty. The existing zeroed words and absolute views do not supply
this complete eighty-byte object or its initial contents.

### Inputs

- Reference SHA-256: `dfdfe07f7cc34cc1717c1a1419f2ab773a13d074e8bbcb0d33659c3e6575dd07`.
- Source: `src/main/UEBERMAP.PAS`, bound method empty at revision `cac2ee8`; the duplicate free candidate reads views rooted at W3D90.
- Delphi 1 Win16 Docker profile; no new build or byte verdict for this empty callback.
- Reviewed complete direct game callees: 23:1485 (127 bytes), 23:1349 (316), 4:05a7 (213), 4:04b0 (12), plus the previously verified 19-byte stock Refresh target.

### Evidence

Receipts `.scratch/39b1-native.asm` and `.scratch/39b1-callees.asm`
establish the two signed coordinates, byte Shift gate, unused Sender,
four-byte receiver arguments and fourteen-byte event cleanup. The eight-byte
frame has no local accesses. The callback uses the original inclusive
component bounds and requires Shift byte 8. Callee 05a7 handles view values
0..3 explicitly; the geometry users multiply that view by twenty and read
word offsets through eighteen, establishing the full eighty-byte extent.

`uv run --frozen python .scratch/check-map-logical-words.py` independently
expands the same bounded iterated records to 19074 logical bytes. For view
zero, cursor offsets at 3d90/3d92 are 20/12, and dimensions at 3d80/3d82
are 40/40. Pred7c is zero in both encoded and logical views, a control
showing that the geometry discrepancy is separate from that gate. The
four geometry records include a negative signed offset. Receipts:
`.scratch/map-logical-words.txt`, `.scratch/map-geometry-records.txt`.
Extracted bytes remain in ignored scratch only.

### Interpretation

The current ten zeroed word declarations span only the first record, and
views beginning at individual word variables read beyond those owners for
later views. DataVal still ends at encoded 2d78 and has no correct logical
3d80 backing. The scratch expansion supersedes earlier zero-fill and
placement-only assumptions. Receiver and callee signatures are resolved;
adding another initialized literal copy would conflict with G04's assigned
logical-data owner repair.

### Next action

After logical-data regeneration is integrated, bind one eighty-byte owner
and its interior geometry fields, update the existing 1349/1485 views, then
recover the bound callback. Do not initialize replacement globals at unit
startup or retain an out-of-owner array view.

## Overview image bounds, 2026-11-13

**Reproduced (complete body outside calls):** native `23:0x3363`, 263
bytes, takes a TImage value, signed-byte cell index and var receiver. It
sets inclusive width, inclusive height, left and top in that exact order
from the selected 176-byte grid row. No locals or additional guards are
introduced; ten-byte cleanup is preserved. Native call sites in 3553 pass
the five known image slots 18c, 17c, 184, 180 and 188 by value, establishing
the image contract instead of a pointer-slot reference.

Read both complete new Width/Height setters and reused the previously
reviewed Left/Top bodies. All 247 bytes outside four call operands agree;
the regression asserts their native identities and compares every byte of
each 34-byte compiled setter, including the indirect SetBounds slot.
There are no current generated callers to update. Full build and actual-body
regression pass (2.380s). Receipts: `.scratch/3363-native.asm`,
`.scratch/3363-target-slots.asm`, `.scratch/overview-storage-proof.asm`,
`.scratch/3363-build.log`, `.scratch/3363-test.log`. Final placement and
runtime layout behavior remain unverified.

## Overview resource release and table extents, 2026-11-13

**Reproduced (complete body outside calls):** native `23:0x4b29`, 304
bytes, hides the form first, frees fifteen bitmap references in field order
1d2..20a, then frees buffers at 1a8, 20e and 1ac with sizes 48, 352 and
256. It introduces no loop, field clearing or locals and retains four-byte
cleanup. There are no generated callers to update.

Read the allocator contexts in native 4538: GetMem uses those same three
sizes and stores results in the corresponding fields. This proves complete
bounds for the existing table views: TTab8 has six eight-byte cells at
indices 16..21, and TGrid8 has two rows of twenty-two eight-byte cells.
Replaced their oversized upper bounds without changing field storage or
row stride. The third buffer remains an opaque pointer with native size
256. All previously measured overview bodies still pass under these bounds.

All 228 bytes outside nineteen calls agree. The regression asserts every
native destination, compares each of the fifteen compiled Free targets to
all 27 native bytes, checks FreeMem on 28/32 bytes outside its near call
and tail jump, and verifies Hide on 15/19 bytes plus its real Visible setter
on 53/57 bytes. The fixture uses TObject for the inherited Free contract;
no concrete bitmap subclass or VMT claim is made.

Full build and expanded actual-body regression pass (2.295s). Independent
`byte_match.py` reports a 304-byte candidate, 98/98 instruction shapes,
shape F1 1.00 and zero raw occurrences. Its shape result is separate from
the stronger operand/body checks. Receipts: `.scratch/4b29-native.asm`,
`.scratch/overview-storage-proof.asm`, `.scratch/4b29-build.log`,
`.scratch/4b29-test.log`, `.scratch/4b29-byte-match.log`. Final placement,
raw equality and runtime resource teardown remain unverified.

## Record-selected build-menu bitmap, 2026-11-13

**Reproduced (complete body outside bindings):** native `3:0x10a9`,
293 bytes, multiplies the signed index at 6058 by twenty, reads the word
at record offset 0e through pointer 7372, and selects existing bitmap 18c
for zero or 188 otherwise. It copies the inclusive hit-cell-9 rectangle
to image 17c with source (0,0) and SRCCOPY. Two word locals and four-byte
cleanup are preserved. No generated callers currently need updating.

The index is an Integer view of the existing two-byte MAP.Pad6058 owner;
the bank is a typed view of the existing four-byte MAP.G7372 owner. The
record view has the observed twenty-byte stride and leaves other fields
opaque. Its zero-based single-element array is explicitly an unchecked
stride view, not a bank-count or allocation claim. The loader's runtime
count remains unverified; this procedure reads one selected record and
does not scan the bank. No initialized values or storage were added.

All 261 bytes outside seven call operands and two global displacements
agree. The regression asserts native Canvas/Handle identities, captures
both named owner addresses independently, and requires the compiled global
operands to match those owners. The index owner must also begin exactly
two bytes after the separately checked W6056 address. Every stride, field,
branch and geometry byte remains unmasked.

Full build and expanded actual-body regression pass (1.988s). Receipts:
`.scratch/3-10A9.asm`, `.scratch/10a9-build.log`,
`.scratch/10a9-test.log`. Full bank extent, final placement and runtime
rendering remain unverified.

## Build-menu static labels, 2026-11-13

**Reproduced (complete body outside bindings):** native `3:0x1b5e`,
417 bytes, takes one var receiver, has no local stack storage, and draws
mode text, fixed labels and both bitmap captions before refreshing the list.
The mode 9/10 branch and every text offset are preserved.

The F1F5 view is twelve string[255] entries indexed 9..20: native 2fa2
allocates 3072 bytes, 3203 frees that extent, and 080f assigns strings with
maximum length 255 at `(mode-9)*256`. Existing F1F1 remains twenty
string[127] entries. The title pointer is a four-byte interior view at
MAP.Pad734E+4, within its existing twenty-byte owner. No storage or
initializers were added. No generated callers required updating.

The actual-body regression preserves all 359 bytes outside fourteen call
operands and the single title displacement. All eleven text-row calls and
both caption calls bind their independently measured bodies. The final
list call uses its canonical var-receiver contract; its implementation
still has the separately recorded logical row-limit ownership blocker.
An independent declaration probe checks the title field address and +4
relationship. Full build and targeted regression pass (2.668s).
Receipts: `.scratch/3-1B5E.asm`, `.scratch/3-2FA2.asm`,
`.scratch/3-080F.asm`, `.scratch/1b5e-build.log`,
`.scratch/1b5e-test.log`. Whole-image equality and runtime rendering are
unverified.
Independent `byte_match.py` reports 168/168 agreeing instruction shapes,
shape F1 1.00 and zero raw occurrences (`.scratch/1b5e-byte-match.log`).

## Overview origin copy providers, 2026-11-13

**Reproduced (complete body outside calls):** native `23:0x346a`,
233 bytes, dereferences var image and bitmap slots, obtains their stock
Canvas handles, and copies the inclusive grid-cell extent from (0,0) to
(0,0). Replaced empty SDK wrappers and retyped the receiver and slot aliases
without changing their fourteen stack bytes. Updated the sole generated
initialization root; no other generated callers exist yet.

The actual-body regression preserves all 213 non-call bytes and checks
all four native Canvas/Handle destinations. Both native and compiled final
imports resolve to GDI ordinal 34. The shared grid views retain the
allocator-proven bounds. Full build and targeted regression pass (1.795s).
Receipts: `.scratch/346a-native.asm`, `.scratch/346a-build.log`,
`.scratch/346a-test.log`. Whole-image equality and runtime drawing remain
unverified.
Independent `byte_match.py` reports 88/88 agreeing instruction shapes,
shape F1 1.00 and zero raw occurrences (`.scratch/346a-byte-match.log`).

## Build-menu mode reset, 2026-11-13

**Reproduced (complete body outside bindings):** native `3:0x2a17`,
234 bytes, reads the low byte of existing W6056 and the byte view of
W5FBE, selects hit row 2 for modes 10/18/14 or row 1 otherwise, clears
1eb, sizes image 17c inclusively, resets its origin, draws the background
and both label sets, and refreshes it. Retained the native case ordering,
zero local frame and four-byte receiver cleanup. No generated callers
needed updating.

The actual-body regression preserves all 198 non-binding bytes. It
independently captures both existing global owners, checks the byte alias,
compares all four complete 34-byte VCL setter bodies and the 19-byte
Refresh body, and requires the background/static-label calls to bind their
measured definitions. The dynamic-label callee retains its canonical
var-receiver declaration; this does not claim its empty implementation is
recovered. Full build and targeted regression pass (2.103s). Receipts:
`.scratch/2a17-native.asm`, `.scratch/2a17-build.log`,
`.scratch/2a17-test.log`. Whole-image equality and runtime mode changes
remain unverified.
Independent `byte_match.py` reports 80/80 agreeing instruction shapes,
shape F1 1.00 and zero raw occurrences (`.scratch/2a17-byte-match.log`).

## Build-menu display geometry, 2026-11-13

**Reproduced (complete body outside bindings):** native `3:0x2b01`,
368 bytes, performs the mode reset and drawing sequence, sets form width
and height from the inclusive hit-cell-zero extent, brings it forward,
sets byte 1fe, clamps form Left with the signed minimum of its old value
and screen width minus form width minus one, then plays sound 13.
Retained the zero local frame and var-receiver cleanup. Extended the
existing packed prefix view by the evidenced byte at 1fe; no allocation
or initialized data was added. No generated callers needed updating.

The actual-body regression preserves all 306 non-binding bytes. It
checks all fourteen native destinations, the measured drawing callees,
every complete 34-byte setter and 19-byte Refresh body, all 58 bytes of
the signed minimum helper, and 18/22 bytes of BringToFront outside its
single call. An independent declaration probe binds the three global
operands to their existing owners. The dynamic-label and sound fixture
stubs check their canonical contracts only, not their implementations.
Full build and targeted regression pass (1.704s). Receipts:
`.scratch/3-2B01.asm`, `.scratch/build-menu-front-proof.txt`,
`.scratch/2b01-build.log`, `.scratch/2b01-test.log`.
Raw linked equality and runtime UI/audio behavior remain unverified.
Independent `byte_match.py` reports 130/130 agreeing instruction shapes,
shape F1 1.00 and zero raw occurrences (`.scratch/2b01-byte-match.log`).

## Build-menu state writer, 2026-11-13

**Reproduced (complete body outside calls):** native `3:0x3350`,
336 bytes, writes thirteen blocks from the existing receiver and heap
buffers with sizes 12/1920/1/1/24/24/12/1/1/1/24/1/1. The file and receiver
are var parameters with eight-byte cleanup and no local frame. Preserved
native unchecked I/O with the same scoped compiler directives as the
existing state-file helpers. No serialization layout or buffer storage
was changed, and no generated callers required updating.

The actual-body regression preserves all 284 non-call bytes, including
every block size and address calculation. All thirteen native destinations
resolve to System BlockWrite at 33:0cbe; every compiled call must bind the
same stock provider already measured by the existing state-file check.
That provider check compares its full extent outside its near call and
I/O-status displacement. Full build and targeted regression pass (2.560s).
Receipts: `.scratch/3-3350.asm`, `.scratch/3350-build.log`,
`.scratch/3350-test.log`. Whole-image equality and runtime file round trips
remain unverified.
Independent `byte_match.py` reports 160/160 agreeing instruction shapes,
shape F1 1.00 and zero raw occurrences (`.scratch/3350-byte-match.log`).

## Build-menu state reader, 2026-11-13

**Reproduced (complete body outside calls):** native `3:0x34a0`,
336 bytes, reads the same thirteen blocks and sizes as 3350 into their
existing buffers and state fields. Both native bodies have identical
284-byte non-call portions; only the BlockRead destinations differ.
Preserved scoped unchecked I/O, var file/receiver arguments, eight-byte
cleanup and the absence of locals. No generated callers needed updating.

The shared actual-body regression preserves every non-call byte and
requires all thirteen native destinations to resolve to System BlockRead
at 33:0cb7. Every compiled call must reach the stock reader already
measured by the existing file-state regression, separately from the
writer. Full build and targeted regression pass (1.813s). Receipts:
`.scratch/3-34A0.asm`, `.scratch/34a0-native-proof.txt`,
`.scratch/34a0-build.log`, `.scratch/34a0-test.log`.
Raw linked equality and runtime file round trips remain unverified.
Independent `byte_match.py` reports 160/160 agreeing instruction shapes,
shape F1 1.00 and zero raw occurrences (`.scratch/34a0-byte-match.log`).

## Horizontal range setter argument order, 2026-11-13

**Corrected from complete native evidence:** existing `23:0x257f`,
41 bytes, stored its first and third Pascal arguments in reverse fields.
The first declared argument is at bp+0e and belongs in 1c8; the middle
argument at bp+0c belongs in 1c6; the last at bp+0a belongs in 1ca.
Corrected the assignments and the old evidence note, which mislabeled
Pascal argument positions despite listing the native stores correctly.
Existing callers already supply (minimum, maximum, current position), so
their declarations and argument values are unchanged.

The actual-body regression preserves all 37 non-call bytes and verifies
the single native destination 2785. Full build and targeted regression
pass (1.663s). Independent `byte_match.py` reports 14/14 agreeing shapes,
shape F1 1.00 and zero raw occurrences. Receipts:
`.scratch/257f-build.log`, `.scratch/257f-test.log`,
`.scratch/257f-byte-match.log`. Raw linked equality and runtime scrolling
remain unverified.

## Overview layout refresh, 2026-11-13

**Reproduced (complete body outside calls):** native `23:0x3553`,
674 bytes, resizes five images, stores the inclusive map extent, clamps
both offsets with signed minimum helpers, installs both ranges, restores
eight state-dependent bitmap alternatives, updates the caption and draws
the existing 256-byte buffer string. It has no local stack frame and one
var receiver. Named image 17c within the existing packed prefix by
shortening its opaque padding; every later offset and total extent is
unchanged. Corrected all four generated calls in 3e73/3fab/4538 to the
var-receiver declaration.

The actual-body regression preserves all 598 non-call bytes and checks
all nineteen native destinations. Every image-bounds, bitmap-copy,
caption and range-setter call must bind its independently measured body;
both signed minimum providers agree on all 58 bytes. Added the complete
41-byte vertical range setter to the regression, preserving all 37 bytes
outside its one call. The final graphics text call uses the existing
canonical declaration; its implementation is not asserted by that fixture.
Full build and targeted regression pass (2.125s). Receipts:
`.scratch/3553-native.asm`, `.scratch/3553-build.log`,
`.scratch/3553-test.log`. Raw linked equality and interactive layout changes
remain unverified.
Independent `byte_match.py` reports 248/248 agreeing instruction shapes,
shape F1 1.00 and zero raw occurrences (`.scratch/3553-byte-match.log`).
Completed the full 135-test suite after the layout changes (28.686s):
exactly the same eight baseline failure identities and one skip remain,
including intentionally restored generated-status freshness. Receipt:
`.scratch/check-after-layout.log`. No new failures were introduced.

## Dynamic labels require the GFX string-return contract, 2026-11-13

**Blocked by an out-of-lane export after resolving its native signature:**
`3:0x16c8` (591 bytes) has a 256-byte temporary string frame and one var
receiver. Its fifteen direct destinations are fully resolved: seven calls
to the recovered text row 1502, three to GFX 6:11a0, two to SysUtils
32:0764, and one each to the recovered bitmap 10a9, preview 0e4d and
bitmap 1374. Their own native bodies have been read. The indexed 1920-byte
buffer is twelve mode rows of twenty eight-byte entries; selected words,
mode flags and the existing bank-pointer owners can be viewed without
adding storage.

The complete 570-byte body at 6:11a0 takes a LongInt at bp+6/+8, writes a
short string through the hidden result pointer at bp+0a, and returns with
four-byte cleanup. Its required declaration is a function returning
string, with one LongInt value parameter. The current GFX export is
`procedure Proc6_11A0(A0, A1: Word)` with an empty body, so a correctly
expressed caller cannot compile against that export. This is a concrete
interface integration dependency in the separately owned GFX unit, not
an unknown signature. Its currency multiplier at logical 7346/+2,
negative prefix and rounding/splitting behavior preclude substituting the
stock integer formatter. The complete 49-byte 32:0764 body separately
establishes the stock IntToStr(LongInt):string contract used by the other
two calls. No shim, copied formatter or false callee binding was added.

Resume 16c8 when the GFX owner exports the native string-return signature;
then implement its temporary string expressions and bind the real preview
receiver. Receipts: `.scratch/3-16C8.asm`,
`.scratch/detail-format-callees.asm`, `.scratch/preview-call-bindings.txt`,
`.scratch/3-0E4D.asm`. The empty body remains explicit and no byte verdict
is claimed.

## Overview hit gate receiver and provider, 2026-11-13

**Reproduced (complete body outside its call):** native `23:0x02e9`,
164 bytes, sign-extends its column and row bytes, accesses the existing
176-byte grid row, and returns the rectangle predicate as a byte using
the native two-byte result frame. Replaced the empty Far1517 wrapper
with the actual GFX predicate. Kept the byte result and coordinate stack
widths; updated the receiver to a var record and all thirteen generated
calls across the free release helper and two callbacks.

Independent receiver probes establish why the contract matters: a typed
pointer retains twelve extra reload bytes (176 total); a var receiver
reproduces the complete 164-byte body outside its single call operand.
The actual-body regression preserves all 160 non-call bytes and compares
the real compiled predicate against all 53 native bytes. Full build and
targeted regression pass (1.909s). Independent `byte_match.py` reports
56/56 agreeing shapes, shape F1 1.00 and zero raw occurrences. Receipts:
`.scratch/02e9-native.asm`, `.scratch/02e9-receiver-probes.log`,
`.scratch/02e9-build.log`, `.scratch/02e9-test.log`,
`.scratch/02e9-byte-match.log`. Raw linked equality and runtime hit testing
remain unverified.

## Bound overview menu release, 2026-11-13

**Reproduced (complete body outside calls):** native `23:0x2e99`,
411 bytes, dispatches on state 12/14/16..20/21, restores the corresponding
menu backgrounds, tests hits for mode selection or close, resets the
state byte and stops the horizontal timer. Sender, Button and Shift are
unused; no new left-button gate was added. Preserved the four-byte unused
frame, sixteen-byte event cleanup and exact unsigned case range.

The bound callback uses stock Refresh and the measured hit, mode, copy,
caption and close bodies. Its final receiver address expression preserves
the native cached ES/DI push into the existing timer helper; passing Self
as a value would add four bytes. The actual-body regression preserves all
347 non-call bytes and checks all sixteen native destinations, three
complete 19-byte Refresh bodies and every measured game helper binding.
The timer helper's own existing full-body/Enabled-provider regression
also passes. The callback fixture checks its canonical contract, while
the separate timer test checks the actual implementation.

Full build, callback regression (1.752s) and timer regression (1.741s)
pass. Independent `byte_match.py` reports 161/161 agreeing shapes, shape
F1 1.00 and zero raw occurrences. Receipts: `.scratch/23-2E99.asm`,
`.scratch/2e99-build.log`, `.scratch/2e99-test.log`,
`.scratch/2e99-timers-test.log`, `.scratch/2e99-byte-match.log`.
Raw linked equality and runtime menu behavior remain unverified.

## Overview map mouse-down shares the geometry owner blocker, 2026-11-13

**Blocked by the same initialized-owner integration as 39b1:** bound
`23:0x37f5` (444 bytes) tests Shift exactly for left-only (8) or right-only
(16); Button is unused. The left path erases the old overlay, subtracts
the per-view pair at logical 3d90/3d92 with twenty-byte stride, writes the
main form's signed map center, restores coordinates, redraws and notifies
DATWIN. The right path stores screen-center words at 1cc/1ce, reads a
TPoint, pans with 1a6e, updates scroll positions and refreshes. Its frame
is eight bytes and event cleanup sixteen.

Every direct callee has been resolved and its own body read: overview
1485/1349, 1a6e/1e25, stock Refresh, DATWIN 05a7/04b0, and the cursor
import. The import's native relocation chain independently resolves to
USER ordinal 17, also used by the heading drag callback. No signature or
DS-cell type remains unknown here. The concrete missing piece is the
complete initialized eighty-byte logical geometry owner already documented
for 39b1: the current ten zeroed Words and split views cannot represent
all four twenty-byte records or their nonzero offsets. Its separately
assigned loader/data integration must land before these table operands
can use a correct source backing. No duplicate constants, startup patch
or partial right-only callback was added.

Receipts: `.scratch/23-37F5.asm`, `.scratch/39b1-callees.asm`,
`.scratch/heading-cursor-evidence.txt`, `.scratch/map-geometry-records.txt`.
The bound callback remains empty with no byte verdict.

## Bound heading press and drag preparation, 2026-11-13

**Reproduced (complete body outside bindings):** native `23:0x3ac3`,
472 bytes, tests signed X against the existing grid's two heading-button
edges. The button branches require ssLeft in Shift, select the existing
bitmap owners, draw sixteen-pixel icons, refresh and play sound 8. The
central branch starts dragging, captures a TPoint in the existing 1b4
state bytes, subtracts the global form origin, sets ClientHeight to 16,
and records ssDouble (bit 64) in byte 212. The double-click store belongs
only to that central branch, as the two native button paths jump over it.
Sender, Button and event Y are unused. Preserved the two Word locals and
sixteen-byte event cleanup.

The actual-body regression preserves all 392 non-binding bytes and checks
all eighteen call destinations, both exact 19-byte Refresh providers,
both GDI ordinal-34 imports and USER ordinal 17. The ClientHeight setter
matches 36/40 bytes outside its call, and its real base setter matches
26/38 bytes outside three calls. Independent canonical declaration probes
bind the shared bitmap at TileAnchorA+1068 and the existing global form
pointer; no storage was added. Full build and targeted regression pass
(1.652s). Independent `byte_match.py` reports 159/159 agreeing shapes,
shape F1 1.00 and zero raw occurrences. Receipts:
`.scratch/23-3AC3.asm`, `.scratch/heading-cursor-evidence.txt`,
`.scratch/3ac3-build.log`, `.scratch/3ac3-test.log`,
`.scratch/3ac3-byte-match.log`. Raw linked equality and runtime dragging
remain unverified.

## Bound vertical scrollbar press, 2026-11-13

**Reproduced (complete body outside bindings):** native `23:0x222b`,
502 bytes, draws the pressed arrows and steps by five, pages by thirty,
or records the thumb drag offset. It selects timer tags 1/4/2/3, plays
sound 9 and preserves both arrow flags and the drag flag. Sender, Button,
Shift and X are unused; no extra button gate was introduced. Preserved
the two Word handle locals, signed comparisons against the LongInt thumb
position, low-word drag-offset store and sixteen-byte event cleanup.

The bitmap pointers at 6022/6026 are views at offsets 62/66 inside the
existing seventy-byte MAP.Pad5FE4 owner. Independent declaration probes
check both offsets and that the second pointer ends exactly at byte 70.
No storage or initialization was added. The actual-body regression
preserves all 386 non-binding bytes and checks all twenty-eight call
identities, including both native/compiled GDI ordinal-34 imports and
both exact 19-byte Refresh providers. Calls reach the real measured
thumb mapper and delta updater; timer/sound fixture stubs assert their
canonical contracts. The timer family's own regression passes separately.

Expanded the same regression with the existing 151-byte thumb painter
(113 non-binding bytes), 77-byte background restore (69 non-call bytes)
and 114-byte signed delta updater (102 non-call bytes). Their complete
bodies and actual helper bindings pass; both painter blits also resolve
to GDI ordinal 34. No source bodies for those dependencies were changed.
Full build, callback regression (2.184s) and timer regression (1.323s)
pass. Independent `byte_match.py` reports 189/189 agreeing shapes, shape
F1 1.00 and zero raw occurrences. Receipts: `.scratch/23-222B.asm`,
`.scratch/20f2-native.asm`, `.scratch/222b-build.log`,
`.scratch/222b-test.log`, `.scratch/222b-timers-test.log`,
`.scratch/222b-byte-match.log`. Raw linked equality and runtime scrolling
remain unverified.
Completed the full 135-test suite after the press callbacks (27.062s):
the same eight baseline failure identities and one skip remain. Receipt:
`.scratch/check-after-scrollpress.log`. No new failures were introduced.

## Build-menu buffer initialization and complete string capacity, 2026-11-13

**Reproduced (complete body outside bindings):** native `3:0x2fa2`,
467 bytes, allocates 12/1920/2560/3072/512 bytes, calls its native loader,
allocates the final 24-byte mode array, initializes modes 9..20, collapses
and shows the form, sets image bounds, draws the background, clears the
open flag and positions it using signed screen arithmetic. Preserved the
byte loop variable's two-byte frame, all six allocation sizes and order,
and four-byte receiver cleanup. Retyped the in-lane loader's declaration
to its established single var-receiver contract; its body remains empty.
No generated callers of the initializer or loader needed changing.

The complete loader evidence corrects an earlier capacity inference:
F1F1 holds ten string[255] entries, not twenty string[127] entries. Native
080f loops 0..9, indexes by 256 and assigns with maximum length 255; its
allocation/free extent is 2560. Updated the current type, notes and all
fifteen constant references by halving indices, leaving every address
unchanged. Earlier findings describing twenty 128-byte strings are
superseded by this complete-capacity evidence. Split the existing thirteen
state bytes into the twelve mode-flag bytes at 1de and the byte at 1ea,
without changing storage. Both state serializers retain their exact
284-byte non-call portions and native twelve-byte/one-byte block split.

The actual-body regression preserves all 399 non-binding bytes and checks
all sixteen destinations. Each allocator agrees on 22/26 bytes outside
its near edges; every complete 34-byte setter agrees; Show agrees on
21/29 bytes, with its real Visible and BringToFront providers checked on
53/57 and 18/22 bytes respectively. Independent declaration probes bind
both screen words. All prior build-menu body checks still pass after the
view corrections. Full build and targeted regression pass (2.310s).
Independent `byte_match.py` reports 151/151 agreeing shapes, shape F1 1.00
and zero raw occurrences. Receipts: `.scratch/3-2FA2.asm`,
`.scratch/3-080F.asm`, `.scratch/2fa2-build.log`,
`.scratch/2fa2-test.log`, `.scratch/2fa2-byte-match.log`.
Raw linked equality, loader execution and runtime window behavior remain
unverified.

## Bound build-menu press and title dragging, 2026-11-13

**Reproduced (complete body outside bindings):** native `3:0x0208`,
601 bytes, runs the icon/list action chain for mbLeft, then independently
tests title-drag region 2 for every button. It preserves action codes,
the byte-1ea guard, list selection relative to hit-cell-8 Y, double-click
close behavior and the existing caption helpers. The drag branch captures
a TPoint in the existing four-byte P6046 owner, subtracts the global
P6516 form origin, sets that form's ClientHeight to 16 and records the
double-click bit at 1f9. Its absolute point view allocates no stack slots;
the native zero frame and sixteen-byte event cleanup remain intact.

The actual-body regression preserves all 455 non-binding bytes and
checks all thirty-two destinations. Every game helper binds its measured
body; all seven Refresh providers agree on all 19 bytes. Independent
canonical declaration probes bind the global build/main forms and both
point words inside the existing four-byte owner. Native and compiled
cursor calls resolve to USER ordinal 17, and ClientHeight agrees on
36/40 bytes outside its call.

The called existing private M2C71 helper is also checked against all 46
native bytes outside its three calls and one global displacement (32
non-binding bytes), including its P6532 binding. This establishes the
actual private callee used here without falsely rebinding the separately
documented empty free-procedure metadata row. List refresh retains its
separately recorded logical-limit ownership dependency.

Full build and targeted regression pass (1.787s). Independent
`byte_match.py` reports 211/211 agreeing shapes, shape F1 1.00 and zero
raw occurrences. Receipts: `.scratch/3-0208.asm`,
`.scratch/0208-build.log`, `.scratch/0208-test.log`,
`.scratch/0208-byte-match.log`. Raw linked equality and runtime UI behavior
remain unverified.

## Nested preview clipping and observed handle prefix, 2026-11-13

**Reproduced (complete body outside bindings):** native `3:0x0b9a`,
691 bytes, is nested in 0e4d. Its four explicit Word-sized parameters
are tile, bank, X and Y; the hidden static link accounts for the fifth
word in its near ten-byte cleanup. Preserved its six Integer locals and
the captured destination at parent bp-2, clipping extents at bp-8/-0a
and var receiver at parent bp+6. The helper clips against the existing
hit-cell-9 destination, preserves the special width-62 four-blit path,
and otherwise draws positive clipped dimensions with AND/XOR blits.
The special path retains its native source offsets and height behavior.

The enclosing source still has an empty body and only the required type
and local declarations. A fixture-only call retains the nested helper
for comparison; no synthetic call was added to the game. The generator
emits the canonical helper body only inside its parent with the proper
near directive and address anchor. No enclosing-body or final-placement
claim is made by this commit.

Native allocator 6:2d80 and release 6:2e94 establish 16152 bytes for
673 twenty-four-byte tile records and 2032 bytes for 127 sixteen-byte
object definitions. They also establish 2540 bytes for the earlier
7372 bank, so its selected-record view now has the complete 127-record
bound; its prior 261-byte non-binding body check still passes. The ten
HDC assignments in complete 6:1418 establish an observed sixteen-slot
prefix through index 15. Its read-only alias introduces no storage and
retains the existing individual declarations and padding. A compiled
probe checks their relative offsets 0/2/4/14/16/34, proving the observed
32-byte prefix fits the existing span. The complete native bank extent
remains unknown and no new bounds check was added.

The new regression preserves all 611 non-binding bytes, binds both
global operands to independent declaration probes, compares the real
clamp against all 50 native bytes and verifies all six native/compiled
GDI ordinal-34 imports. Full build, nested regression (2.361s) and prior
build-menu regression (1.990s) pass. Independent `byte_match.py` reports
229/229 agreeing shapes, shape F1 1.00 and zero raw occurrences. Receipts:
`.scratch/3-0B9A.asm`, `.scratch/preview-hdc-bank-native.asm`,
`.scratch/preview-allocation-proof.txt`, `.scratch/preview-clip-native.asm`,
`.scratch/0b9a-build.log`, `.scratch/0b9a-test.log`,
`.scratch/0b9a-byte-match.log`. Raw linked equality and runtime sprite
rendering remain unverified.

## Isometric preview parent and real nested call, 2026-11-13

**Reproduced (complete body outside unresolved bindings):** native
`3:0x0e4d`, 604 bytes, initializes the HDC sources, gets the image handle,
normalizes a local byte copy of selection 6058 and reads the existing
sixteen-byte object definition. It preserves inclusive clipping extents,
both otherwise-unused center assignments, the other unused slots, signed
31/16 isometric geometry, unsigned tile multiplication and both nested
loops. The real body now invokes 0b9a; the native forty-two-byte frame
includes the two compiler loop limits and matches in full.

The regression uses the actual enclosing body with no synthetic call.
It preserves all 568 bytes outside four far-call operands and ten global
displacements. The two-byte relative call is unmasked and agrees exactly:
the measured 691-byte child immediately precedes its 604-byte parent,
and both call targets are checked. All earlier 611 child bytes outside
bindings continue to agree. Independent declaration probes bind the
selection byte and both table pointers. The real Canvas handle provider
agrees on 41/45 bytes outside its one direct call, retaining its indirect
call bytes. Bootstrap and normalizer fixture stubs check the established
zero-argument and pointer/byte contracts only; their implementations are
outside this lane. The normalizer's own native body accesses the pointed
byte, so the local byte prefix view does not require a larger allocation.

Full build, combined preview regression (2.507s) and prior build-menu
regression (2.230s) pass. Independent `byte_match.py` reports 209/209
agreeing shapes, shape F1 1.00 and zero raw occurrences. A separate scan
did not locate either body in the current whole-image link; the existing
16c8 caller is still empty and supplies no reference. No whole-image body
match is claimed. Receipts: `.scratch/3-0E4D.asm`,
`.scratch/0e4d-build.log`, `.scratch/0e4d-test.log`,
`.scratch/0e4d-byte-match.log`, `.scratch/preview-full-image.txt`.
Raw linked equality and runtime preview rendering remain unverified.
Completed the full 136-test suite after both preview bodies (34.973s):
the same eight baseline failure identities and one skip remain. Receipt:
`.scratch/check-after-preview.log`. No new failures were introduced.

## Build-menu bitmap initialization and stock loader gap, 2026-11-13

**Reproduced (complete body outside unresolved bindings):** bound
`TBaumenue.FormCreate`, native `3:0x2d12`, 656 bytes, creates all nine
bitmaps before loading the nine code-owned filenames. The existing
4f98 prefix and following layout padding provide a read-only
`string[144]` view; Master string assignments establish capacity 144,
and independent compiled declaration probes establish 248 bytes before
the next named object. No allocation or shared MAP declaration changed.
The same probes establish the 146-byte spacing of the earlier path
prefixes. These native paths have capacity 144, correcting the earlier
unproven string[255] interpretation; the 4f06 view fits inside Pad4E8C
at offset 122 for 145 bytes. The separate MIDI filename initializer
integration gap remains.

The isolated regression preserves all 476 bytes outside 180 binding
bytes: 27 direct-call operands, nine VMT offsets, nine selector words,
nine path operands and nine filename operands. All nine indirect virtual
calls stay unmasked. It checks every filename against its native code
literal, resolves the TBitmap VMT to GRAPHICS code (not encoded DGROUP),
checks its name and 22-byte instance size, and resolves virtual slot 30.
The stock constructor preserves 69/91 bytes outside 22 binding bytes.
The 92-byte file loader preserves 69/70 non-binding bytes: at relative
10 native `push $40` becomes stock SDK `push 0`, a file-sharing mode
change. This is a real provider difference, not a relocation; no library
patch or extra mask conceals it.

Full build and isolated regression pass. Independent byte_match reports
246/246 agreeing shapes, shape F1 1.00 and zero raw occurrences. Receipts:
`.scratch/3-2D12.asm`, `.scratch/2d12-build.log`,
`.scratch/2d12-test.log`, `.scratch/2d12-byte-match.log`.
Raw linked equality and runtime resource loading remain unverified.

## Overview state reader and zero-filled return byte, 2026-11-13

**Reproduced (complete body outside call operands):** native `23:0x50de`
reads the 27 ordered buffers mirrored by 4e34, including field 213 ninth,
the four-byte read spanning 1b0/1b2 and the pad-backed fields. Both
arguments are var parameters (untyped file and TOver23); no locals or
I/O-result checks are present. The catalog has 681 stored bytes; the
final zero byte of `retf 8` comes from the segment zero-filled tail,
independently checked against NE minimum allocation. The complete loaded
body is 682 bytes. The regression preserves all 574 bytes outside the
27 direct-call operands (573 stored bytes plus that loaded zero), checks
every native edge to System 33:0cb7, and checks every compiled edge to
the real reader. Its 104-byte runtime body preserves 98 bytes outside
two relative calls and the I/O-state displacement.

Full build and native regression pass. Independent byte_match shape
measurement is recorded in `.scratch/50de-byte-match.log`; it is not a
raw byte-match verdict. Other receipts: `.scratch/23-50DE.asm`,
`.scratch/50de-build.log`, `.scratch/50de-test.log`.
Raw linked equality and runtime save restoration remain unverified.

## Overview text and rectangle file loader, 2026-11-13

**Reproduced (complete body outside bindings):** native `23:0x41ad`,
715 bytes, loads one caption from Uebermap.txt, six tab rectangles and
two rows of 22 hit rectangles from Uebermap.dat. Each rectangle consumes
four signed five-character columns through StrToInt(Copy(...)) and
Delete. Signed byte loop slots, header/separator reads, explicit EOF
Halt(0), I/O-check state, Text storage and the shared temporary preserve
the entire 304h frame. Capacity-144 path views reuse existing 4e74 and
4de2 prefix/padding storage. Their independent compiler probe verifies
relative addresses 0/2/146/169/170/438 and both 145-byte views fit. The
caption view fits the native 100h allocation; tab and grid extents match
the already-proven 48/352-byte allocations. The sole 4538 caller passes
its existing receiver by var; no synthetic game caller was introduced.

The regression preserves all 543 bytes outside 41 call operands and
four path/literal operands, checks all thirteen native runtime identities
map consistently to thirteen distinct compiled providers, verifies both
code-owned filenames and binds the path operands independently. The real
81-byte StrToInt provider preserves 71 bytes outside its three call
operands. Native Assign, Reset, Close, Eof, ReadLn and Halt entry bodies
were read directly; the latter stores the exit status and reaches DOS
termination. No guessed EOF fallback or replacement parser is used.

Full build, isolated file-loader regression (1.529s) and prior overview
regression pass. Independent byte_match measurement is recorded in
`.scratch/41ad-byte-match.log`, separately from the stronger complete-body
regression. Receipts: `.scratch/23-41AD.asm`,
`.scratch/overview-file-runtime.asm`, `.scratch/runtime-0795.asm`,
`.scratch/41ad-build.log`, `.scratch/41ad-test.log`,
`.scratch/41ad-prior-test.log`. Raw linked equality and runtime file
loading remain unverified.

## Build-menu captions, choices and hit-file loader, 2026-11-13

**Reproduced (complete body outside bindings):** native `3:0x080f`,
907 bytes, reads twelve mode captions and ten labels from Baumenu.txt,
then twelve sets of twenty four-word choices and two rows of thirty-two
hit rectangles from Baumenu.dat. The actual columns use Read(Integer)
for choices and four StrToInt(Copy(...,1,5))/Delete operations for each
hit. It clears and increments the twelve counts only when the choice first
word differs from -1. It preserves header/separator reads,
explicit EOF Halt(0), I/O-check state, unsigned mode versus signed byte
caption/hit/field indices, word loop variables and the entire 30ah frame.
All typed views fit previously measured 12/1920/2560/3072/512 allocations.
The two path views retain the earlier capacity-144 storage proof.

The shared file-loader regression preserves all 715 bytes outside
46 direct-call operands and four path/literal operands. It checks all
fifteen provider identities consistently across repeated calls, both
native/compiled filenames and independently bound path operands. The
real Read(Integer) entry preserves 50/58 bytes outside eight binding
bytes; its paired cleanup preserves 28/32 outside four binding bytes.
The integer reader returns AX/DX without popping its file argument,
which the cleanup consumes. This native contract was read directly,
not replaced with a wrapper. The existing StrToInt comparison still
preserves 71/81 bytes outside its calls.

Full build and both dedicated file-loader regressions pass (3.905s).
Independent byte_match reports 329/329 agreeing shapes, shape F1 1.00,
zero raw occurrences. Receipts: `.scratch/3-080F.asm`,
`.scratch/build-file-integer-runtime.asm`, `.scratch/080f-build.log`,
`.scratch/080f-test.log`, `.scratch/080f-byte-match.log`.
Raw linked equality and runtime data-file loading remain unverified.

A separate check of the recurring keyboard baseline failure found
only global-placement operands outside that test masks:
native 6532 and 5fbe in the handler, and native 6532 in its real close
helper. The direct call still resolves to that helper. This finding
changes neither the test nor its historical failure accounting.
Receipt: `.scratch/keyboard-baseline-diagnosis.txt`.

## Build-menu choice insertion needs the logical mode-map owner, 2026-11-13

**Blocked by separately owned initialized backing:** native `3:0x23f8`,
705 bytes, has no callees. Its first native loads establish a byte object
ID, a 20-byte record from the 127-record 7372 bank, its word field +0a,
and a signed word lookup at logical DGROUP ea. That twelve-word map is
9,10,11,12,13,14,15,-1,17,18,19,20 (logical ea..101); the same encoded
segment offsets contain string/record bytes. Current DataVal generation
therefore supplies no correct logical owner for this view. This is an
initializer-integration dependency, not an unknown parameter signature.

The complete body establishes `(ID: Byte; var Obj: TBuildHit3)`, a
single Integer local and far retf6. It appends only below twenty choices,
stores the ID in column zero, gives IDs 113/117/88/92/96/100/104 three
consecutive variants, otherwise uses definition +2 from the allocated
127-by-16 bank as alternate/ID/alternate when different from the ID,
or three -1 values when identical. It increments F180[Mode] and
F1C6[Mode]. All choice addresses use the proven twelve-by-twenty-by-four
word allocation. No helper signature remains to discover (zero calls).

Resume after the separately owned DataVal generator consumes expanded
NE data and owns logical ea..101; do not duplicate the table or alias
unrelated encoded bytes. No candidate body or match verdict was added.
Receipts: `.scratch/3-23F8.asm`, `.scratch/remaining-binding-audit.txt`.

## Build-menu choice removal shares the logical mode-map owner, 2026-11-13

**Blocked by separately owned initialized backing:** complete native
`3:0x26b9`, 830 bytes, has zero callees and uses exactly the same logical
ea..101 twelve-word map as 23f8. Its byte ID and var receiver have far
retf6. Four Integer slots fill the eight-byte frame: mode, found index
(initially 255), loop index and hidden loop bound. It searches all four
columns for the ID; on a hit it assigns the loop index to count minus
one to terminate the native for loop. If found, it shifts all four
columns of subsequent rows, clears all four columns of the final row
to -1, decrements the byte count and F1C6[Mode], then zeros F1AE[Mode].
It does not collapse these stores into a bulk move or add validation.

The 7372 record and 1920-byte choice allocation are already established;
no missing callee or uncertain pointer signature is cited. The blocker
is the absent correct initialized logical map owner in current DataVal,
confirmed against the disassembly and scratch logical expansion. Resume
with that owner after the separate loader change. No body or byte-match
verdict was added. Receipts: `.scratch/3-26B9.asm`,
`.scratch/remaining-binding-audit.txt`.

## Build-menu release callback needs the logical row-limit owner, 2026-11-13

**Blocked by separately owned initialized backing:** bound
`TBaumenue.BaumenuebildMouseUp`, native `3:0x04e7`, 784 bytes, reads
signed row limits at logical 14c8 + 2*row (rows one/two: 14ca=7,
14cc=11). The corresponding encoded words are text bytes, so the
current DataVal view cannot supply this initializer. This is the same
proved owner dependency as 1a43, not an unexplored call signature.

Native calls were resolved to the recovered pressed-state restorers,
hit predicate, refresh dispatcher, sound, min/max helpers and real
private close method. The other callee, DATEN 2:2bc4, was read directly:
29 bytes, byte argument at bp6, retf2, sets mode 6056 to 22 and forwards
to 2ade/2ac7. Its existing Byte declaration is correct. The final
30:2e58 is the forty-byte ClientHeight setter (retf6), not a getter;
its own bytes and 29:1919 base setter were already checked by the drag
regressions. The callback has no locals and retf16.

Within the left-button branch, actions 1/29 restore and refresh before
mode dispatch/closing; action 31 closes; action 10 cycles F1DE[Mode]
modulo four; actions 5/7 page with native min/max and the signed row
limit. Independently of the button, action 2 without the drag flag
sets the global build form ClientHeight to hit-cell one bottom plus
one. It always clears F1EB. Resume with the logical limit owner and
existing helper contracts; no fabricated limit or partial body was
introduced. Receipts: `.scratch/3-04E7.asm`,
`.scratch/mouseup-callee-2bc4.asm`, `.scratch/heading-cursor-evidence.txt`,
`.scratch/remaining-binding-audit.txt`.

## Near map picker requires the foreign height query and logical table, 2026-11-13

**Blocked by foreign API and initialized-owner integration:** native
`3:0x39c2`, 971 bytes, is an ordinary near procedure, `(Y,X: Integer;
var result pair)`, ret8, with a 1ch local frame. It translates coordinates
relative to global 6532 and its image +184, clamps both with the real
GFX min/max helpers, initializes HDCs, and walks isometric rows while
sampling a bitmap. The sole import resolves independently to GDI
ordinal 83 (GetPixel), consuming HDC and two Integer coordinates and
returning a LongInt tested as AX or DX.

Every direct callee body is now known: GFX 0f19/0f53 are the already
measured LongInt clamps; 6:1418 is the already-read HDC bootstrap;
DARSTELL `10:0x075e` was read in full (179 bytes). That query returns
AL through a byte local and retf4, choosing a byte from the 251-stride
5500 map according to signed byte rotation 7c, with the native edge
fallbacks. Current DARSTELL still exports it as a void procedure with
two Words. A caller cannot consume its actual Byte result through that
API without changing the separately owned unit; no fake local function
or far shim was added.

The picker also reads signed lookup words at logical ac indexed by
the terrain byte, adding nine times the queried height. The logical
values (9,-9,-9,9,9,0,-9,0,18,...) differ from encoded ac, so its backing
must come from the separate expanded-DataVal integration. It uses
existing pointer banks 6692/6696/669a/669e and 668a/668e, plus the 667e
terrain map; their record arithmetic is explicit in the native body.
Resume with the proper foreign Byte-return API and logical ac owner.
No candidate or match claim was added. Receipts: `.scratch/3-39C2.asm`,
`.scratch/near-picker-callee-075e.asm`, `.scratch/near-picker-import.txt`,
`.scratch/remaining-binding-audit.txt`.

## Object dispatcher requires expanded initialized table owners, 2026-11-13

**Blocked by separately owned initialized backing:** native
`19:0x109f`, catalog 10556 stored bytes, uses a 79-entry CS jump table
for states 2..80 on byte +17 of a forty-byte slot. Its three Integer
locals occupy six bytes; the slot index is one Word, far retf2. Like
the overview reader, its final return zero byte comes from the NE tail
(stored segment 14811, minimum allocation 14812), so the complete loaded
body is 10557 bytes. The CS table itself is code-owned at 1001..109e;
no table was invented from the decoded switch.

All fifteen direct callee bodies were inspected: main 3d54/3e0d/3e8d
are bounded grid queries (three Words/two Words/two Words, AX results);
ANIM 000c returns Byte from two Words; 2df2 consumes one slot Word and
clears associated occupancy/state; 6cba/6ee7/75de consume one Word and
update slot drawing fields. Existing OBJEKT 03b3 consumes three words
and uses bounded random candidate coordinates; 0745/0a14/0ce3/0e6d each
consume one Word and update offsets. SOUND 30b6 consumes one Word.
System 1d8c is the real random-range intrinsic (one Word, retf2, AX
result). No missing callee signature remains as a claimed blocker.
Receipts retain the complete native bodies and all fifteen callees.

The concrete missing owners include logical DGROUP 3bb2 (word
animation lookup: the first ten words are 0..9), 3660 (eight signed
direction pairs, also needed by the four smaller object stubs), byte
routing at 3792, signed timing at 3c64 and rotation records at 33c0.
Native sites independently show word indexing at +00ab/+0152/+04da,
signed direction-pair strides, byte route reads and signed extension
of timing values. Logical 3bb2 is beyond the current encoded DataVal
extent 11641, and other named offsets expose encoded records rather
than the logical table. Scratch expansion has 19074 bytes and confirms
the disassembly-driven identities. Reusing raw offsets or allocating
fresh copies would give wrong backing or duplicate the data owner.

Resume after the separately owned expanded-DataVal change supplies
these initialized owners; the live slot/map pointers and callee
contracts have already been identified. No partial state machine or
byte-match verdict was added. Receipts: `.scratch/19-109F.asm`,
`.scratch/object-dispatch-callees.asm`,
`.scratch/object-dispatch-operands.txt`,
`.scratch/remaining-binding-audit.txt`.

Final lane verification: `make check` ran 140 tests in 32.156s after the
four bitmap/state/file recoveries. Its eight failure identities match
`.scratch/check-after-preview.log` exactly; one skip remains. Ruff passes,
including the new regressions. The known status-freshness failure remains
because coordinator-owned STATUS/status.json are deliberately uncommitted.
Receipt: `.scratch/check-after-files.log`. Dedicated new-body checks and
whole-program builds pass; this does not make the eight-failure repository
suite green. Final source scope against main is exactly BAUFEN, OBJEKT
and UEBERMAP. Twenty metadata rows remain empty: seventeen documented
integration dependencies, two previously measured intentional no-ops and
the duplicate private close binding. No unexplored lane stub remains.

## Logical loader integration and recovered range selector, 2026-11-13

Authorized commits 7060484 and 1e435ed were cherry-picked as da2ca28 and
ef94959. Findings append conflicts retain both lanes; the overlapping
call-chain condition takes G04 verbatim (`atype == 3`). Both logical
segment tests pass; DataVal now covers 19074 logical bytes and the full
build succeeds. Internal-call-map tests pass. Read G03 ANIM and generator
before adding views: its maps, counts, spawn lookup and control records
use non-owning aliases of DataVal.Data3200/Data3600/Data3A00/Data3C00.
Those chunks remain the storage owners; no second initialized owner is
introduced here. Earlier encoded-data blockers are historical and are
being superseded procedure by procedure.

**Reproduced:** native `3:0x3904`, 74 bytes, defaults B5FBE to 23 and
scans 23 signed inclusive ranges against the signed word at 7044. The
ShortInt loop counter is explicitly set to 22 on a hit, retaining the
native loop-exit code. A packed non-owning view of Pair12AA +22 reaches
logical 12c0, crossing the existing contiguous 32-byte Pair12AA into
128-byte PadData1200_00CA. This table is absent from G03 references.
The independent compiler probe verifies contiguity, all six operands and
the complete 160-byte backing contents. All 62 bytes outside twelve
data-displacement bytes agree. No calls are masked and no storage is
added. Full build and regression (1.443s) pass; independent shape receipt:
`.scratch/3904-recovery-byte-match.log`. Other receipts:
`.scratch/logical-integration-test.log`,
`.scratch/logical-integration-call-test.log`,
`.scratch/logical-integration-build.log`, `.scratch/3904-recovery-test.log`.
No raw linked equality or runtime range-selection claim is made.

## Return-valued signed range selector, 2026-11-13

**Reproduced:** native `3:0x394e`, 76 bytes, returns the matching index
or 23 in AL. Its implicit ShortInt function-result byte and signed loop
counter fill the two-byte frame. An initial duplicate result local
produced a different frame; using the actual implicit result slot
preserves the native complete body. No generated callers use the old
void declaration. It reuses exactly the same non-owning range and
position views as 3904, with no new backing or owner.

All 68 bytes outside four data displacements agree. The shared regression
checks every operand against independent address probes and checks the
full backing bytes for both routines; it passes (1.238s). Full build
passes. Independent shape receipt: `.scratch/394e-recovery-byte-match.log`.
Other receipts: `.scratch/394e-recovery-build.log`,
`.scratch/394e-recovery-test.log`. No raw linked or runtime verdict is
claimed. This supersedes the earlier 394e logical-owner blocker.

## Near object direction predicate, 2026-11-13

**Reproduced:** native `19:0x0357`, 92 bytes, uses a direction Word and
slot Word, two Integer coordinate locals and a byte result. It adds the
eight signed direction pairs at 3660 to the slot coordinates and returns
one/zero from the existing 01c0 gate. A non-owning packed view references
DataVal.Data3600 +60, following G03 chunk-based aliases without a second
initialized owner. Explicit Integer coordinate views prevent Word/Integer
promotion to LongInt and retain the native wrapping 16-bit additions.
The generator-required comma-near marker preserves near ret4 and bp4/bp6
argument slots; it remains private to OBJEKT.

All 80 bytes outside twelve call/data bytes agree. The regression binds
all four global/table operands through an independent probe, compares
all 512 existing initialized bytes to the logical reference, checks the
native gate identity and the compiled fixture gate contract. The fixture
gate validates only that established signature, not its runtime behavior.
Full build and native regression (1.123s) pass; prior object regressions
and independent shape receipts are `.scratch/0357-recovery-prior-test.log`
and `.scratch/0357-recovery-byte-match.log`. No raw linked equality or
runtime placement verdict is claimed. This supersedes the 0357 blocker.

## Music start on the logical filename bank, 2026-11-13

**Reproduced:** native `3:0x3850`, 117 bytes, gates on byte 5b, records
position 12345, installs path plus indexed song name, opens and plays
the canonical background music player, then sets the active byte.
The seven string[12] entries at 31d6 are a non-owning view across
DataVal.Data3000/Data3200, preserving their single initialized owner.
A compiler probe proves the chunks contiguous and checks all 1024 bytes
against logical native data. G03 uses chunk aliases; no separate song
owner is introduced. The capacity-144 path fits at Pad4E8C +122 and
signed index/LongInt position reuse the proved Pad1751 +16/+18 slots.

All 77 bytes outside forty call/data bytes agree, including the 100h
implicit string frame and MediaPlayer field offsets. Every native call
identity is checked (three string operations, Open and Play); every data
operand is tied to independent declaration addresses. Full build and
regression (1.403s) pass. Independent shape and prior build-menu receipts:
`.scratch/3850-recovery-byte-match.log`,
`.scratch/3850-recovery-prior-test.log`. Other receipts:
`.scratch/3850-recovery-build.log`, `.scratch/3850-recovery-test.log`.
This supersedes the 3850 filename-owner blocker. Raw linked identity
and real audio playback remain unverified.

## Near direction collision query, 2026-11-13

**Reproduced:** native `19:0x02c3`, 148 bytes, takes a signed direction
and a slot Word, returning a byte. Valid directions 0..7 use the same
non-owning Data3600 +60 delta view as 0357. It returns zero only when
all three native map queries agree (terrain two, kind sixteen, tile
255); otherwise one. Invalid directions call the existing ANIM slot
release and return zero. Two Integer locals plus implicit byte result
retain the six-byte frame and near ret4.

All 124 bytes outside four call operands and four data operands agree.
The expanded regression retains the 0357 comparison, binds all data
references and uses distinct compiler fixture contracts to check each
compiled query target and the one-Word release ABI. Every native target
identity is checked. Full build and regression (1.177s) pass. Independent
shape receipt: `.scratch/02c3-recovery-byte-match.log`; build/test receipts:
`.scratch/02c3-recovery-build.log`, `.scratch/02c3-recovery-test.log`.
This supersedes the 02c3 logical-owner blocker; no raw linked equality or
runtime collision claim is made.

## Direction collision with occupancy check, 2026-11-13

**Reproduced:** native `19:0x0217`, 172 bytes, extends the same signed
0..7 direction query with native occupancy read 3d54(0,X,Y). Argument
order, zero/one result, invalid-direction deletion and the longer
conditional branches are retained. It shares the existing Data3600
non-owning delta view and six-byte frame; no initialized owner is added.

All 144 bytes outside five call operands and four data operands agree.
The regression checks all three near helper bodies, every data address,
the complete chunk and each native callee identity. The compiled fixture
occupancy query separately checks its three-Word/Word-return ABI, while
release keeps its one-Word ABI. Full build and regression (1.182s) pass.
Independent shape receipt: `.scratch/0217-recovery-byte-match.log`;
other receipts: `.scratch/0217-recovery-build.log`,
`.scratch/0217-recovery-test.log`. This supersedes the 0217 owner blocker;
raw linked identity and runtime collision checks remain unverified.

## Bound overview map dragging and initialized geometry, 2026-11-13

**Reproduced:** bound `TUebersichtsmap2.MapBildMouseMove`, native
`23:0x39b1`, 250 bytes, requires inclusive image bounds and exact shift
set [ssLeft], restores the old marker, translates through the signed
orientation geometry, updates the main viewport origin, redraws the
marker, refreshes and calls DATWIN 05a7/04b0. The two unused LongInts
retain the eight-byte frame. All 206 bytes outside 44 call/data operand
bytes agree; all native identities, both real local providers, Refresh
bytes and the existing DATWIN pointer contracts are checked.

The former free Proc23_39B1 copy and its synthetic reachability call are
removed: the published method is the actual owner. The actual 1349/1485
drawing providers now use the same non-owning TGeometry23 view over
DataVal.Data3C00, with four ten-word records at +180..+1cf (logical
3d80..3dcf). G03 uses other views of the same chunk and has no 3d80
geometry declaration; initialized storage remains DataVal alone. Removed
the obsolete fifty-six-byte zero-filled Pad3D5C/W3D80..W3D92 allocation.
Those old source names did not own the native initialized table; the
previous placement explanation is superseded by logical-loader evidence.
No other unit references them. Both providers preserve their complete
non-binding bytes: 236/316 for 1349 and 103/127 for 1485.

The regression binds every geometry, orientation and main-form operand
through independent probes, compares the whole 512-byte initialized
chunk, verifies native call identities and both native/compiled GDI
ordinal-34 imports. Full build, regression (1.513s), prior overview
regression (1.792s) and Ruff pass. Independent byte_match reports 84/84
agreeing shapes, F1 1.00 and zero raw occurrences. Receipts:
`.scratch/mapmove-recovery-build.log`, `.scratch/mapmove-recovery-test.log`,
`.scratch/mapmove-recovery-prior-test.log`,
`.scratch/mapmove-recovery-byte-match.log`, `.scratch/mapmove-mask-counts.txt`.
This supersedes the map-move owner blocker; raw linked identity and
interactive dragging remain unverified.

After the first six unblocked rows and loader integration, `make check`
ran 147 tests in 35.929s with the same eight baseline failure identities
and one skip. Receipt: `.scratch/check-after-logical-directions.log`.

## Build-menu list population with real row limits, 2026-11-13

**Reproduced:** native `3:0x1a43`, 283 bytes, uses the initialized 7/11
row limits from non-owning Data1400 +ca/+cc, starts at the selected
mode scroll index, and draws each visible choice with the selected flag.
Two Integer locals retain the four-byte frame; both existing callers
already pass the typed var receiver. Explicit mode labels reproduce the
twelve-entry CS jump table (mode 16 exits); equivalent range labels
produced comparisons and were discarded after measurement.

The name bank bound is independently established: native 6:2e19 pushes
7f00 to the allocator then installs AX/DX at 7366/7368, hence 127
string[255] entries. The choice view uses the previously proved 1920-byte
allocation. No storage, unchecked initializer guess or extra bounds gate
is introduced. All 267 bytes outside sixteen binding bytes agree. Every
CS table entry is checked relative to its function entry, not merely
masked; all global/limit operands have independent declaration probes.
Both calls reach the actual recovered 1917 provider, whose 264/276
non-call bytes still agree. The static-label helper now checks that real
population target instead of its former fixture stub.

Full build, full build-menu regression (2.074s) and Ruff pass. Independent
shape receipt: `.scratch/1a43-recovery-byte-match.log`; other receipts:
`.scratch/1a43-recovery-build.log`, `.scratch/1a43-recovery-test.log`,
`.scratch/list-name-bank-writers.txt`, `.scratch/list-name-allocation.txt`.
This supersedes the row-limit blocker. Raw linked identity and runtime
list rendering remain unverified.

## Cyclic music progression on the shared logical bank, 2026-11-13

**Reproduced:** native `3:0x367e`, 352 bytes, gates on the active byte,
compares live position to saved position, cycles the signed song index
through seven entries, skips disabled entries until returning to the
initial index, then uses the native error guards around Stop/Eject and
Open/Play. Close remains unconditional. Saved position is refreshed even
when no song change occurs. The Integer initial-index local and implicit
string temporary preserve the 102h frame.

All 252 bytes outside one hundred call/data operand bytes agree. The
shared music regression checks all native identities and requires every
repeated identity, including Position and the operations shared with
3850, to resolve to one consistent compiled provider. Every state, flag,
path and filename-bank operand is tied to independent declaration probes;
the complete existing 1024-byte filename backing is still checked. No
owner or storage is added. Full build, combined regression (1.596s), Ruff
and independent byte_match pass (107/107 agreeing shapes, F1 1.00, zero
raw occurrences). Receipts: `.scratch/367e-recovery-build.log`,
`.scratch/367e-recovery-test.log`, `.scratch/367e-recovery-byte-match.log`.
This supersedes the 367e filename-owner blocker. Raw linked identity and
audio-device execution remain unverified.

## Overview map press and cursor-relative dragging, 2026-11-13

**Reproduced:** bound `TUebersichtsmap2.MapBildMouseDown`, native
`23:0x37f5`, 444 bytes, routes exact shift set [ssLeft] through the marker
and viewport update, and [ssRight] through cursor-relative panning. It
does not inspect Button or add the move callback bounds checks. The
right branch stores signed anchors in the existing instance bytes
1cc/1ce, using the middle of hit cell nine plus the global overview
form/image position. A non-owning prefix view exposes those two words;
no instance allocation or serialized offsets change. A four-byte unused
local and the four-byte Win16 TPoint preserve the eight-byte frame and
native bp-8/bp-6 cursor coordinates.

All 380 bytes outside 64 call/data operand bytes agree. Existing logical
geometry backing is reused. The regression retains both actual marker
providers and map move, binds every geometry/orientation/form operand,
checks all nine native call identities and both native/compiled USER
ordinal-17 imports. It also includes actual range-refresh 1e25 (29/37
bytes outside its two calls), validating its two established setter
contracts. The scroll helper retains its existing Integer/Integer/var
receiver ABI; its complete body is covered by the prior overview test.

Full build and expanded regression (1.824s), including the earlier
drag/provider comparisons, pass. Independent shape receipt:
`.scratch/mapdown-recovery-byte-match.log`; other receipts:
`.scratch/mapdown-recovery-build.log`, `.scratch/mapdown-recovery-test.log`,
`.scratch/mapdown-recovery-prior-test.log`. This supersedes the map-down
geometry-owner blocker. Raw linked identity and cursor interaction are
unverified.

## Randomized object direction search, 2026-11-13

**Reproduced:** native `19:0x04f9`, 588 bytes, retains both randomized
six-candidate searches, ten-step first pass, five repeated base-coordinate
checks in the fallback, the unconditional second random draw and possible
second release from Random(50). The fallback intentionally does not
advance its coordinates. Word products explicitly truncate after unsigned
MUL; a four-byte coordinate overlay preserves the paired AX/DX load in
the second pass. Word counters, signed direction, two Boolean bytes and
random Word preserve the entire fourteen-byte frame.

The eight-by-six signed permutation view at logical 3c74..3cd3 is
non-owning DataVal.Data3C00 storage, as confirmed by full chunk comparison.
Removed the old unused ninety-six-byte zero allocation G3C74. The signed
delta view reuses Data3600. Existing 0497/04ca helpers are placed directly
before 04f9 in native order; neither body changed. The complete isolated
98-byte helper pair agrees raw, and every one of the six relative-call
operands stays unmasked and agrees. All 518 parent bytes outside seventy
far-call/data bytes agree. The regression independently binds every data
operand, checks all nine native far identities and repeated compiled
bindings, and checks the real Random provider after its near-call field.

Full build, expanded object-direction regression (1.655s), prior object
regression and independent shape measurement pass. Receipts:
`.scratch/04f9-recovery-build.log`, `.scratch/04f9-recovery-test.log`,
`.scratch/04f9-recovery-prior-test.log`,
`.scratch/04f9-recovery-byte-match.log`. This supersedes the last small
object-stub logical-owner blocker. No raw linked identity or runtime
search verdict is claimed.

## Dynamic build labels with an explicit formatter ABI view, 2026-11-13

**Behavioral candidate with measured ABI difference:** native
`3:0x16c8` is 591 bytes; candidate is 597 bytes. It preserves the mode
switch, variant availability and byte choice, global selected ID, seven
label rows, three economic LongInts through the native currency formatter,
two signed stats through real IntToStr, category lookup and existing
bitmap/preview/overlay calls. The sole untyped refresh-wrapper caller now
passes its same four-byte receiver through the typed view; the existing
complete build-menu regression still passes.

Native GFX 11a0 has the known LongInt-to-string ABI, but its separately
owned source declaration remains a procedure. A direct procedural cast
was rejected by Delphi 1 (Error 122). Following G03 renderer usage, this
body assigns that actual routine address to a local typed function
variable. Initialization is after the first label, so all switch targets
stay at their native relative positions. The exact gap is twelve setup
bytes, four extra frame bytes (104h versus 100h), and three indirect calls
two bytes shorter each. Five string temporary displacements shift by four.
No fake formatter, new data owner or shim callee was introduced.

The regression explicitly validates/removes only those setup instructions,
normalizes those three call encodings and the documented frame/temporary
slots, then checks the complete 591-byte result: all 495 bytes outside
96 binding bytes agree. Of those, 480 native bytes are unaffected by the
ABI adaptation. This is not a raw byte-match verdict. All twelve CS table
entries, every global/bank operand and six callee identities are checked.
An independent direct-call wrapper proves the stored formatter pointer
names the actual GFX entry through both its code offset and selector
relocation. Native allocation sites establish 127 strings at 736a,
127 sixteen-byte records at 736e, 127 twenty-byte stats at 7372 and eight
category strings at 7362; the views add no backing storage.

Full build, detail regression (1.366s), existing build-menu (1.619s) and
nested preview (1.514s) pass. Receipts: `.scratch/16c8-recovery-build.log`,
`.scratch/16c8-recovery-test.log`, `.scratch/16c8-recovery-prior-test.log`,
`.scratch/16c8-recovery-preview-test.log`,
`.scratch/16c8-recovery-byte-match.log`, `.scratch/format-cast-probe.log`,
`.scratch/format-variable-probe.log`, `.scratch/detail-bank-allocations.txt`.
This supersedes the 16c8 blocker: the known foreign ABI is now handled.
A corrected foreign declaration would allow removing the local adaptation;
raw linked identity and runtime label rendering remain unverified.

Full check after map callbacks and object search: 148 tests in 40.535s,
with the same eight baseline failure identities and one skip. Receipt:
`.scratch/check-after-map-search.log`.

The default byte_match CLI selected an unrelated 126-byte library window
because its prologue pool retains the native frame low byte. Reused the
same project find_candidate API on the already compiled fixture with the
known 104h ABI frame: it selects the actual 597-byte body, 213 versus
209 native instructions, shape F1 0.976303317535545 and one-byte raw
prefix. Both results are retained in the receipt; the unrelated CLI
window is not presented as this procedure measurement. The complete
explicit-ABI regression is the stronger check described above.

## Build choice insertion on the logical mode map, 2026-11-13

**Measured candidate:** native `3:23f8` and candidate both span705 bytes.
All695 bytes outside five global displacements agree; each excluded
operand is independently checked against the actual DataVal or MAP owner.
The94 initialized bytes of Pair00A4 agree with logical DGROUP A4..101,
including the signed twelve-entry mode map at EA. Existing storage is
viewed through an absolute record; no second initialized owner is added.
The native127-by20 kind bank and127-by16 alternate bank allocation sites
are checked. The special-ID case preserves its original comparison order,
four variant columns, capacity20 and both count updates.

Full locked build and the complete insertion regression pass. The project
byte_match API on that same compiled fixture reports230/230 instructions,
shape F1 1.0 and14 raw prefix bytes. Receipts: `.scratch/23f8-case-build.log`,
`.scratch/23f8-case-test.log`, `.scratch/23f8-byte-match.log`.
This resolves the prior23f8 integration blocker; raw linked equality and
runtime operation remain unverified.

## Bound build-menu mouse release, 2026-11-13

**Measured candidate:** published TBaumenue.BaumenuebildMouseUp owns
native `3:04e7`,784 bytes. Its empty free alias is removed. All630 bytes
outside144 call-operand bytes and ten global-address bytes agree. All36
callee identities are checked against the native call map: existing typed
helpers, hit gate, refresh, sound, mode dispatch, private close, clamps,
list population and ClientHeight setter. All five global references resolve
to the canonical form pointer or logical Data1400 row-limit view.

Native release restores ClientHeight from row cell **zero**, W6, plus one;
the earlier blocker note's cell-one interpretation was incorrect. Close
and mode dispatch occur only after successful release hits. Refreshes
following variant and scroll actions also occur after missed hits. The
receiver retains its bare BP frame and sixteen-byte far return.

Full locked build and the expanded complete build-menu regression pass
(1.653s). Project byte_match reports278/278 instructions, F1 1.0 and27
raw prefix bytes. Receipts: `.scratch/04e7-recovery-build.log`,
`.scratch/04e7-recovery-test.log`, `.scratch/04e7-byte-match.log`.
This resolves the04e7 integration blocker. Foreign mode-dispatch source
remains a stub in its own lane; runtime behavior and raw linked equality
are not verified here.

## Choice removal with the existing receiver ABI, 2026-11-13

**Measured candidate:** native `3:26b9` and candidate both span830 bytes.
All826 bytes outside the two global displacements agree. Those operands
resolve independently to the existing kind bank and logical signed mode
map. A local absolute view of the untyped var parameter gives the native
record accesses without an extra pointer or stack slot. The first formal
is Byte, matching the callee reads; all24 literal-ID callers in THINTERG
and TDUMMYFO retain their existing var-of-pointee calls unchanged.

The complete comparison covers all four search columns, original loop
termination, row compaction, final-row clearing, byte/word decrements and
selection reset. Full locked build and the combined insertion/removal
regression pass (1.549s). Receipts: `.scratch/26b9-recovery-build.log`,
`.scratch/26b9-recovery-test.log`, `.scratch/26b9-byte-match.log`.
This resolves the26b9 integration blocker. No raw linked or runtime claim.

## Canonical private receiver binding at3:2c71, 2026-11-13

The duplicate-binding row is **TBaumenue.M2C71, native3:2c71**,46 bytes.
The implemented private method is now its canonical managed identity;
the unused empty Proc3_2C71 declaration/body is removed. The metadata
writer recognizes explicitly recovered private M<hex> methods, using
the same body-state accounting as other definitions. Pascal generation
uses the registered method body instead of a separate hard-coded copy.

The existing complete comparison remains32/46 bytes outside three call
operands and one global displacement, with native sound, height setter,
front activation and MAP.P6532 identities verified. The expanded project
binding regression confirms the exact symbol and absence of the alias.
Full locked build and build-menu regression pass (1.845s); project tests
retain only their known generated-status freshness failure. Receipts:
`.scratch/2c71-binding-build.log`, `.scratch/2c71-binding-test.log`,
`.scratch/2c71-project-test.log`. No raw linked or runtime claim.

## Near map picker with the known foreign Byte ABI, 2026-11-13

**Behavioral candidate with measured ABI difference:** native `3:39c2`
is971 bytes; candidate979. The existing untyped result-pair ABI and near
ret8 remain intact. Logical heights at AC are a non-owning Pair00A4+8
view. All40 global operands resolve to independent canonical-owner probes,
including the frame-pointer interior view Pad54DC+2. No initialized
allocation was added.

DARSTELL075e's already-read native body returns a Byte, while its foreign
source still declares a procedure. As with the G03 formatter approach,
a typed local procedure variable points to that real declaration. This
adds twelve setup bytes and four frame bytes (20h versus1ch); its two
indirect calls save two bytes each. Setup follows the initial coordinate
calculation. The thirteen Integer slots and Boolean retain their native
positions. The regression verifies the actual stored offset and segment
against an independent direct-call wrapper, removes only that setup,
normalizes the two call encodings/frame and recalculates every branch
from independently decoded targets. The complete971-byte normalized body
then agrees in all859 bytes outside112 verified binding bytes. This is
not raw equality. Both images' sample call resolves to GDI ordinal83;
all seven internal calls have the expected native identities, with the
actual LongInt clamps checked byte-for-byte. Foreign bootstrap and height
query implementations remain outside this lane's runtime claim.

Full locked build and dedicated regression pass (1.362s). Using the actual
20h-frame anchor, the project byte_match API reports350 native versus354
candidate instructions, F1 0.9886363636363638, one raw prefix byte.
Receipts: `.scratch/39c2-recovery-build.log`,
`.scratch/39c2-recovery-test.log`, `.scratch/39c2-byte-match.log`.
This supersedes the39c2 integration blocker. Correcting the foreign Byte
signature would remove the adaptation; runtime behavior and raw linked
identity remain unverified.

Full check after insertion, release, removal, binding repair and picker:
151 tests in39.563s; the same eight baseline failure identities and one
skip. Compared the failure names explicitly with the previous full-check
receipt. Receipt: `.scratch/check-after-picker.log`.

## Native near routing provider19:0002, 2026-11-13

Dispatcher call1fb3 targets the private near helper19:0002. Its own complete
237 bytes establish ret2, a six-byte frame with cached with-pointer,
and second-coordinate reads at+2. Corrected the old W2(+4) source use to
W1(+2) and marked the existing definition near; no foreign callers exist.
The complete regression now agrees in199/237 bytes outside nine far-call
operands and one Slots displacement. All eight grid queries share the
signed reader binding; deletion uses the canonical ANIM2df2 binding.
The undefined result on the native deletion branch remains undefined.
Full build and combined direction regression pass (1.715s). Project
byte_match reports84/84 instructions, F1 1.0, ten raw prefix bytes.
Receipts: `.scratch/19-0002.asm`, `.scratch/0002-provider-build.log`,
`.scratch/0002-provider-test.log`, `.scratch/0002-byte-match.log`.
This is a dispatcher dependency repair, not raw linked equality.

## Coordinate selector reads logical initialized storage, 2026-11-13

Retargeted existing `19:00ef` (209 bytes) to a non-owning view of logical
DataVal.Data3C00+E4, preserving all189 bytes outside ten independently
verified coordinate operands. The complete512-byte logical owner is also
checked against native DGROUP. Removed the obsolete sixteen-byte zero
coordinate allocation and unused G3CD4/Pad3C6C declarations (40 bytes
in total). Existing G3CF4 remains because separately owned MAP routines
still use that exported table; it is not used by the dispatcher repair.

Full locked build and the selector/provider regression pass (1.343s).
Project byte_match reports81/81 instructions, F1 1.0 and14 raw prefix
bytes. Receipts: `.scratch/00ef-logical-build.log`,
`.scratch/00ef-logical-test.log`, `.scratch/00ef-byte-match.log`.
No raw linked or runtime claim.

## Object dispatcher recovered through logical DataVal views, 2026-11-13

Supersedes the expanded-owner blocker for native `19:0x109f`. The
candidate reads the motion, lookup, direction, route, timing and sprite
tables through non-owning views of DataVal.Data3200/3600/3A00/3C00, the
same owners G03 ANIM uses; no initialized storage was added. The probe
build (`tools/test_objekt_dispatch.py`) is 10557 bytes like the native
body plus loader zero, and agrees outside operands in all but one byte.
The test also checks that all 99 call sites reach the native callee by
position, that both CS tables (79 state entries at 1001, five W1E
entries at ff7) agree relative to the entry, and that each of the 590
DS operands resolves to the same owner and offset as native.

**Remaining gap:** `enter 8` against native `enter 6`. Both used
coordinate locals sit at bp-2/bp-4 as in native, and nothing reads bp-6
or bp-8. Probes under DCC 1.0 (`.scratch/g02_micro*.py`) show every far
`with` subject reserves a four-byte temp (no locals: 4, one Integer: 6,
two: 8) and unused locals are dropped. Removing the ten `with` blocks
gives `enter 4` but adds 100 bytes of reloads. No tested spelling gives
native's six bytes with two used Integer locals and a single pointer
load per `with`. OBJEKT is not linked into HOLIDAY.EXE, so there is no
raw linked image or verdict.

## Lane placeholder stubs were duplicates of bound event methods, 2026-11-13

The seventeen remaining empty BAUFEN/UEBERMAP bodies were never called.
Sixteen sat at VAs whose metadata rows already bind the published form
methods with recovered bodies (BAUFEN 0208/0461/2d12/3175/3290 are
TBaumenue BaumenuebildMouseDown/MouseMove, FormCreate, FormDestroy and
FormKeyDown; UEBERMAP 1c74..4c95 are the TUebersichtsmap2 mouse,
scroll and key handlers). `23:0x2dd3` is no function: it starts inside
`push 0x20` at 2dd0 in MenubildMouseDown (29a2, 1119 bytes to 2e01) and
has no inventory row. All seventeen were removed from the generator,
like the earlier 3:2c71 duplicate. The rebuilt HOLIDAY.EXE is
byte-identical to the image before the removal. Lane metadata rows with
empty bodies are now only the two measured seven-byte no-ops 3:38f6 and
3:38fd; no lane integration blocker remains.
