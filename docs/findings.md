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

## 2026-11-12: HAUS length-prefixed pointer advance

**Reproduced:** native `9:0x392d..0x3941` (21 bytes), reference SHA-256
`dfdfe07f7cc34cc1717c1a1419f2ab773a13d074e8bbcb0d33659c3e6575dd07`, returns the far pointer `Root + Byte(Root[1]) + 2`.
The former Word-pair procedure scaffold lost the DX:AX result. The generator now
declares `function Proc9_392D(Root: PChar): PChar`; no reconstructed callers exist.
`uv run --frozen python tools/byte_match.py --target 9:0x392d --source
.scratch/g08-392d.pas --tag g08-392d --call 'Proc9_392D(nil);'` measured
one exact occurrence, 21/21 byte prefix and 9/9 instructions in the Forms
harness with `-$S+`. The probe is the interface declaration and body from
HAUS, wrapped in `unit BMATCHU; {$F+} interface ... implementation ... end.`
No operands were masked. Whole-program regeneration/build/NE comparison succeeded
and still reports unequal images; all 17 byte-matcher tests passed.
This is isolated codegen evidence, not an emitted whole-program binding or a
managed EXACT verdict. Library provenance remains unresolved for this RTTI-like
helper; do not count it as established game logic.

**Tool limitation:** `kuna disassemble original/holiday.exe 0x92a05 --addr
--count 8` rejects this NE image as an unrecognized MS-DOS object format.
Continue with the existing 16-bit image/disassembly tools.

## 2026-11-12: OPTION flag-controlled building callback

**Candidate:** native `12:0x01dc..0x01f9` (30 bytes), same reference hash
as the HAUS receipt above. `Proc12_01DC(var A0: TRecP)` selects
`BAUFEN.Proc3_3850` for nonzero `A0.B10F`, otherwise `BAUFEN.Proc3_38C5`.
There are no reconstructed callers. The native far-call segment chain passes
from field `$01ed` to `$01f4` to `$04f3`; the last site calls BAUFEN `$35f0`.
This rejects SOUND or an offset-only binding. The native recovery regression
checks those links, the receiver-byte comparison and the generated branch.

`uv run --frozen python tools/byte_match.py --target 12:0x01dc --source
.scratch/g08-01dc.pas --tag g08-01dc-fixed --call 'Proc12_01DC(R);'`
measured 10/10 instruction shapes, a 15/30-byte prefix, and zero exact
occurrences with the Forms harness and `-$S-`. The probe uses the same body,
a packed 271-byte prefix plus B10F, an interface variable R, and two far
no-op callees to measure call placement. Shape comparison generalizes call
operands and addresses; it is not operand equality or a managed RELOC verdict.
The initial untyped nil probe was rejected by DCC; the typed probe above is
the successful measurement. The BAUFEN callees remain scaffolds, so this
recovers selection/forwarding only, not their end-to-end behavior.

The locked whole-program build and NE comparison passed as a pipeline; the
images remain unequal. The new native regression passed. Native-recovery
tests produced seven failures both with this edit and in a control rebuilt
with the edit removed: menu keyboard, two key/hide subcases, two flag-refresh
subcases and two volume/activation subcases. Baseline receipts are local
`.scratch/baseline-native-build.log` and `.scratch/baseline-native-tests.log`;
these failures must not be described as passing or caused by this callback.
The library scanner has no loaded signatures in this checkout; that is
inconclusive attribution evidence.

## 2026-11-12: HAUS and OPTION remaining native dependencies

**Observation:** reviewed all 78 initially empty, managed native definitions in
HAUS/OPTION at branch base `af155c0`. The review used the configured inventory
and complete `decompile.procedure_body` extents, retained locally in
`.scratch/lane.json`; the two callbacks with semicolons in their formal lists
were also reviewed with `tools/show_body.py 9:0x26f6` and `9:0x2955`.
Reference SHA-256 is the same as the HAUS receipt above. The unit source owners
are `tools/gen_tree.py`, `src/main/HAUS.PAS` and `src/main/OPTION.PAS`.
These are preliminary dependency records, not established blockers or assertions that
Pascal cannot express the bodies. No guessed callees, roots, assembly or
copied native bodies were added. No managed byte-match verdicts were assigned.

Two bodies were committed separately (receipts above). Three already-empty
callbacks need no behavior added: TFernseher.FormShow `9:26b0`,
TOptionenform.FormShow `12:0782`, TOptionenform.FormHide `12:0e79`.
Each has the complete native body `push bp; mov bp,sp; leave; retf 8`.
Published-method lookup in the rebuilt image located them at `1:3107`,
`1:020f`, `1:0216` respectively, and direct comparison of all seven bytes
returned true for each. This verifies those emitted callback bodies only.

The 73 remaining native definitions require the dependency investigations below. Each extent is complete
and half-open. A call shown as unresolved is absent from the existing strict
internal-call address map; an offset-only or inherited historical name does
not prove its callable provider. Next actions describe the evidence needed
before forwarding through that edge. Synthetic Far/Stub methods and duplicate
free-procedure callback scaffolds without native bindings are not additional
native procedures and must not be counted as progress.

| Native extent | Dependency evidence and bounded next action |
| --- | --- |
| `9:01bd..034f` (402 B) | Unresolved far edge at `9:0230` (`es:[di + 0x78]`); trace its NE relocation chain/import record and confirm complete callee parameter/return contract before a forwarding implementation. |
| `9:034f..03c5` (118 B) | Unresolved far edge at `9:03aa` (`0x3ba, 0x254f`); trace its NE relocation chain/import record and confirm complete callee parameter/return contract before a forwarding implementation. |
| `9:03c5..077a` (949 B) | Unresolved far edge at `9:05fa` (`0xa02, 0x11a0`); trace its NE relocation chain/import record and confirm complete callee parameter/return contract before a forwarding implementation. |
| `9:077a..087f` (261 B) | Unresolved far edge at `9:082b` (`0x83b, 0x254f`); trace its NE relocation chain/import record and confirm complete callee parameter/return contract before a forwarding implementation. |
| `9:087f..0a45` (454 B) | Unresolved far edge at `9:0899` (`0x8ba, 0x1f2e`); trace its NE relocation chain/import record and confirm complete callee parameter/return contract before a forwarding implementation. |
| `9:0a54..12e9` (2197 B) | Unresolved far edge at `9:0d09` (`0x1375, 0x148`); trace its NE relocation chain/import record and confirm complete callee parameter/return contract before a forwarding implementation. |
| `9:12e9..1599` (688 B) | Unresolved far edge at `9:1313` (`0x1593, 0x2ac7`); trace its NE relocation chain/import record and confirm complete callee parameter/return contract before a forwarding implementation. |
| `9:1599..15e6` (77 B) | Unresolved far edge at `9:15d7` (`0x1b10, 0x1517`); trace its NE relocation chain/import record and confirm complete callee parameter/return contract before a forwarding implementation. |
| `9:15e6..1794` (430 B) | Unresolved far edge at `9:160a` (`0x161a, 0x254f`); trace its NE relocation chain/import record and confirm complete callee parameter/return contract before a forwarding implementation. |
| `9:1794..1939` (421 B) | Unresolved far edge at `9:17db` (`0x182a, 0x30b6`); trace its NE relocation chain/import record and confirm complete callee parameter/return contract before a forwarding implementation. |
| `9:1939..1a4b` (274 B) | Unresolved far edge at `9:195d` (`0x196d, 0x254f`); trace its NE relocation chain/import record and confirm complete callee parameter/return contract before a forwarding implementation. |
| `9:1a4b..1b39` (238 B) | Unresolved far edge at `9:1a97` (`0x1aa5, 0x56ac`); trace its NE relocation chain/import record and confirm complete callee parameter/return contract before a forwarding implementation. |
| `9:1b3e..1f91` (1107 B) | Unresolved far edge at `9:1b4b` (`0, 0x1eb7`); trace its NE relocation chain/import record and confirm complete callee parameter/return contract before a forwarding implementation. |
| `9:249d..2524` (135 B) | First dependency at `9:24bc` (`lcall 0x24d5, 0x19c`) still lacks a recovered receiver/storage or callee body contract; review that dependency’s full native body and callers before composing it here. |
| `9:2524..25ea` (198 B) | First dependency at `9:2537` (`lcall 0x254f, 0xcbe`) still lacks a recovered receiver/storage or callee body contract; review that dependency’s full native body and callers before composing it here. |
| `9:25ea..26b0` (198 B) | First dependency at `9:25fd` (`lcall 0x2615, 0xcb7`) still lacks a recovered receiver/storage or callee body contract; review that dependency’s full native body and callers before composing it here. |
| `9:26b7..26f6` (63 B) | Unresolved far edge at `9:26db` (`0x26eb, 0x254f`); trace its NE relocation chain/import record and confirm complete callee parameter/return contract before a forwarding implementation. |
| `9:26f6..286b` (373 B) | Key branches call private `9:26b7` and `9:087f` and operate on the `$663a` record tail `+$114/+$118`; finish those helpers and verify record-index/keyboard call contracts before wiring them. |
| `9:2955..29e2` (141 B) | Cursor call at `9:296f` has stored target `0:$ffff`; clamps use `$0f19/$0f53` then `$177b/$179d`. Resolve the import and LongInt clamp arities/return widths before reusing the similarly named OPTION helpers. |
| `9:2a05..2a19` (20 B) | Unresolved far edge at `9:2a08` (`0x2a72, 0x1ea0`); trace its NE relocation chain/import record and confirm complete callee parameter/return contract before a forwarding implementation. |
| `9:2a19..2bae` (405 B) | Unresolved far edge at `9:2a6f` (`0x2b44, 0xc6a`); trace its NE relocation chain/import record and confirm complete callee parameter/return contract before a forwarding implementation. |
| `9:2bae..2d72` (452 B) | Unresolved far edge at `9:2c03` (`0x2d08, 0x32e`); trace its NE relocation chain/import record and confirm complete callee parameter/return contract before a forwarding implementation. |
| `9:2d72..2df3` (129 B) | Unresolved far edge at `9:2dc8` (`0xffff, 0x243`); trace its NE relocation chain/import record and confirm complete callee parameter/return contract before a forwarding implementation. |
| `9:2dff..2ecd` (206 B) | First dependency at `9:2e14` (`lcall 0x2e21, 0x15cd`) still lacks a recovered receiver/storage or callee body contract; review that dependency’s full native body and callers before composing it here. |
| `9:2ed8..2fb0` (216 B) | Unresolved far edge at `9:2f65` (`0x3045, 0x795`); trace its NE relocation chain/import record and confirm complete callee parameter/return contract before a forwarding implementation. |
| `9:2fbd..308b` (206 B) | Unresolved far edge at `9:3042` (`0x311f, 0x795`); trace its NE relocation chain/import record and confirm complete callee parameter/return contract before a forwarding implementation. |
| `9:3098..3167` (207 B) | Unresolved far edge at `9:311c` (`0x3203, 0x795`); trace its NE relocation chain/import record and confirm complete callee parameter/return contract before a forwarding implementation. |
| `9:3172..3249` (215 B) | Unresolved far edge at `9:3200` (`0x32e7, 0x795`); trace its NE relocation chain/import record and confirm complete callee parameter/return contract before a forwarding implementation. |
| `9:3256..332c` (214 B) | Unresolved far edge at `9:32e4` (`0x33ca, 0x795`); trace its NE relocation chain/import record and confirm complete callee parameter/return contract before a forwarding implementation. |
| `9:3339..340f` (214 B) | Unresolved far edge at `9:33c7` (`0xffff, 0x795`); trace its NE relocation chain/import record and confirm complete callee parameter/return contract before a forwarding implementation. |
| `9:341c..34e1` (197 B) | First dependency at `9:3431` (`lcall 0x343e, 0x15cd`) still lacks a recovered receiver/storage or callee body contract; review that dependency’s full native body and callers before composing it here. |
| `9:34ee..3582` (148 B) | First dependency at `9:3503` (`lcall 0x3510, 0x15cd`) still lacks a recovered receiver/storage or callee body contract; review that dependency’s full native body and callers before composing it here. |
| `9:358f..36a6` (279 B) | First dependency at `9:35a4` (`lcall 0x35b1, 0x15cd`) still lacks a recovered receiver/storage or callee body contract; review that dependency’s full native body and callers before composing it here. |
| `9:36b2..3751` (159 B) | First dependency at `9:36c7` (`lcall 0x36d4, 0x15cd`) still lacks a recovered receiver/storage or callee body contract; review that dependency’s full native body and callers before composing it here. |
| `9:375e..3871` (275 B) | First dependency at `9:3773` (`lcall 0x3780, 0x15cd`) still lacks a recovered receiver/storage or callee body contract; review that dependency’s full native body and callers before composing it here. |
| `9:387c..392d` (177 B) | First dependency at `9:3891` (`lcall 0x389e, 0x15cd`) still lacks a recovered receiver/storage or callee body contract; review that dependency’s full native body and callers before composing it here. |
| `9:3a96..3ae1` (75 B) | Indirect `es:[di + ...]` / `es:[bx + di]` dispatch with RTTI-dependent offsets; recover receiver/VMT layout and argument/result contracts and establish library provenance before replacing the Word-only scaffold. |
| `9:3ae1..3b71` (144 B) | Indirect `es:[di + ...]` / `es:[bx + di]` dispatch with RTTI-dependent offsets; recover receiver/VMT layout and argument/result contracts and establish library provenance before replacing the Word-only scaffold. |
| `9:3b71..3bf1` (128 B) | Indirect `es:[di + ...]` / `es:[bx + di]` dispatch with RTTI-dependent offsets; recover receiver/VMT layout and argument/result contracts and establish library provenance before replacing the Word-only scaffold. |
| `9:3bf1..3c4b` (90 B) | Indirect `es:[di + ...]` / `es:[bx + di]` dispatch with RTTI-dependent offsets; recover receiver/VMT layout and argument/result contracts and establish library provenance before replacing the Word-only scaffold. |
| `9:3c4b..3cba` (111 B) | Indirect `es:[di + ...]` / `es:[bx + di]` dispatch with RTTI-dependent offsets; recover receiver/VMT layout and argument/result contracts and establish library provenance before replacing the Word-only scaffold. |
| `9:3cba..3d32` (120 B) | Indirect `es:[di + ...]` / `es:[bx + di]` dispatch with RTTI-dependent offsets; recover receiver/VMT layout and argument/result contracts and establish library provenance before replacing the Word-only scaffold. |
| `9:3d32..3dca` (152 B) | Indirect `es:[di + ...]` / `es:[bx + di]` dispatch with RTTI-dependent offsets; recover receiver/VMT layout and argument/result contracts and establish library provenance before replacing the Word-only scaffold. |
| `9:3dca..3e2a` (96 B) | Indirect `es:[di + ...]` / `es:[bx + di]` dispatch with RTTI-dependent offsets; recover receiver/VMT layout and argument/result contracts and establish library provenance before replacing the Word-only scaffold. |
| `9:3e2a..3e90` (102 B) | Indirect `es:[di + ...]` / `es:[bx + di]` dispatch with RTTI-dependent offsets; recover receiver/VMT layout and argument/result contracts and establish library provenance before replacing the Word-only scaffold. |
| `12:0163..0175` (18 B) | Forwards far pointer loaded from `$6edc` to `12:0e80`; existing callee is a two-Word scaffold and existing `0151` aliases `Pad66CA`, not the containing `Pad6ED4 + 8`. Reconcile the pointer ABI and both callers before installing another incompatible view. |
| `12:0175..01ab` (54 B) | Loads `$6ee0`, writes receiver byte `+$c8c`, and forwards to `$2579`/`$1cb8`; establish the actual form class and inherited-method receiver contracts before a typed call or private-field store. |
| `12:01ab..01dc` (49 B) | Construction uses class literal `$3b22:$01d6`, parent `$74ca`, result `$7232`, then `$3c42`; recover native class identity and constructor ABI, including the byte flag materialization, before allocating a guessed class. |
| `12:01fa..0224` (42 B) | Reads Word `$6efa`, writes indexed bytes `$6ef2 + N - 1`, or forces the caller byte to 1; prove the backing slice within `MAP.Pad1751` (starts `$6ee9`), seven-byte array extent, and selected-word relationship before installing a shared storage view. |
| `12:0224..0239` (21 B) | Calls private `12:01fa` with ordinal 1 and receiver byte `+$10f`; first establish the shared flag-array backing/extent described below, then retype the receiver and measure this wrapper. |
| `12:0239..024e` (21 B) | Calls private `12:01fa` with ordinal 2 and receiver byte `+$10f`; first establish the shared flag-array backing/extent described below, then retype the receiver and measure this wrapper. |
| `12:024e..0263` (21 B) | Calls private `12:01fa` with ordinal 3 and receiver byte `+$10f`; first establish the shared flag-array backing/extent described below, then retype the receiver and measure this wrapper. |
| `12:0263..0278` (21 B) | Calls private `12:01fa` with ordinal 4 and receiver byte `+$10f`; first establish the shared flag-array backing/extent described below, then retype the receiver and measure this wrapper. |
| `12:0278..028d` (21 B) | Calls private `12:01fa` with ordinal 5 and receiver byte `+$10f`; first establish the shared flag-array backing/extent described below, then retype the receiver and measure this wrapper. |
| `12:028d..02a2` (21 B) | Calls private `12:01fa` with ordinal 6 and receiver byte `+$10f`; first establish the shared flag-array backing/extent described below, then retype the receiver and measure this wrapper. |
| `12:02a2..02b7` (21 B) | Calls private `12:01fa` with ordinal 7 and receiver byte `+$10f`; first establish the shared flag-array backing/extent described below, then retype the receiver and measure this wrapper. |
| `12:02b7..044f` (408 B) | Unresolved far edge at `12:0309` (`0x32a, 0x6fe`); trace its NE relocation chain/import record and confirm complete callee parameter/return contract before a forwarding implementation. |
| `12:044f..0464` (21 B) | Calls private `12:02b7` with ordinal 1 and receiver byte `+$10f`; recover that helper’s refresh/resource-call contracts before adding a callback that invokes it. |
| `12:0464..0479` (21 B) | Calls private `12:02b7` with ordinal 2 and receiver byte `+$10f`; recover that helper’s refresh/resource-call contracts before adding a callback that invokes it. |
| `12:0479..048e` (21 B) | Calls private `12:02b7` with ordinal 3 and receiver byte `+$10f`; recover that helper’s refresh/resource-call contracts before adding a callback that invokes it. |
| `12:048e..04a3` (21 B) | Calls private `12:02b7` with ordinal 4 and receiver byte `+$10f`; recover that helper’s refresh/resource-call contracts before adding a callback that invokes it. |
| `12:04a3..04b8` (21 B) | Calls private `12:02b7` with ordinal 5 and receiver byte `+$10f`; recover that helper’s refresh/resource-call contracts before adding a callback that invokes it. |
| `12:04b8..04cd` (21 B) | Calls private `12:02b7` with ordinal 6 and receiver byte `+$10f`; recover that helper’s refresh/resource-call contracts before adding a callback that invokes it. |
| `12:04cd..04e2` (21 B) | Calls private `12:02b7` with ordinal 7 and receiver byte `+$10f`; recover that helper’s refresh/resource-call contracts before adding a callback that invokes it. |
| `12:05cb..0619` (78 B) | Unresolved far edge at `12:05e7` (`0x5f6, 0x7ee3`); trace its NE relocation chain/import record and confirm complete callee parameter/return contract before a forwarding implementation. |
| `12:0637..0656` (31 B) | Copies receiver byte `+$10f` to `$0065`, then writes 1 to `$133c` only for zero; establish the native `$133c` storage owner/view before mutating it. `Pair0060[5]` alone does not establish that second destination. |
| `12:0656..06ba` (100 B) | Unresolved far edge at `12:067e` (`0x699, 0x6fe`); trace its NE relocation chain/import record and confirm complete callee parameter/return contract before a forwarding implementation. |
| `12:06ba..071e` (100 B) | Unresolved far edge at `12:06e2` (`0x6fd, 0x6fe`); trace its NE relocation chain/import record and confirm complete callee parameter/return contract before a forwarding implementation. |
| `12:071e..0782` (100 B) | Unresolved far edge at `12:0746` (`0x761, 0x6fe`); trace its NE relocation chain/import record and confirm complete callee parameter/return contract before a forwarding implementation. |
| `12:0789..0e79` (1776 B) | Unresolved far edge at `12:0799` (`0xffff, 0x3ead`); trace its NE relocation chain/import record and confirm complete callee parameter/return contract before a forwarding implementation. |
| `12:0e80..0ec3` (67 B) | Unresolved far edge at `12:0e8d` (`0xe97, 0x29cc`); trace its NE relocation chain/import record and confirm complete callee parameter/return contract before a forwarding implementation. |
| `12:0ed0..13f3` (1315 B) | First dependency at `12:0ee5` (`lcall 0xef2, 0x15cd`) still lacks a recovered receiver/storage or callee body contract; review that dependency’s full native body and callers before composing it here. |
| `12:231c..2404` (232 B) | First dependency at `12:2329` (`lcall 0x233b, 0x20c4`) still lacks a recovered receiver/storage or callee body contract; review that dependency’s full native body and callers before composing it here. |

## 2026-11-12: OPTION shared track flag helper

**Reproduced codegen, candidate semantics:** `12:01fa..0224` is a near
procedure taking a Word at BP+8 and a far Byte reference at BP+4. If N-1
is the selected Word at $6efa it forces the referenced flag to 1; otherwise
it copies that Byte into $6ef2[N-1]. MAP.Pad1751 starts after G6EE8, at
$6ee9; a local packed view puts the seven flags at +9 and Selected at +17.
The view uses the existing 26-byte owner and allocates no storage.
The native contract regression checks both operand widths, offsets and ret 6.

The whole-project locked build passed. `tools/byte_match.py --target
12:0x01fa --source .scratch/g08-01fa.pas --tag g08-01fa-resume` measured
17/17 instruction shapes, a 9/42-byte raw prefix, and zero raw exact
occurrences (Forms, -$S-). The probe substitutes a 26-byte Storage variable
for MAP.Pad1751 and calls the same private helper from Run. Comparing the
complete selected 42-byte body allows only the two DS address words, at
relative bytes 9..10 and 36..37, to differ. No call or stack operands are
excluded. This is relocation-sensitive body evidence, not a stored RELOC or
whole-program placement verdict. The seven wrappers are the next callers.

### Track 1 wrapper at 12:0224

Recovered `Proc12_0224(var A0: TRecP)`, forwarding literal 1 and the Byte
reference A0.B10F to the reviewed private flag helper. The whole-project
build and option-track regressions passed. `tools/byte_match.py --target
12:0x0224 --source .scratch/g08-0224.pas --tag g08-0224` reproduced one
complete 21/21-byte occurrence (10/10 instructions, Forms harness, -$S-).
The relative placement of the 42-byte helper also matches in this probe;
this is isolated byte equality, not actual main-image linkage or a managed
EXACT verdict. The ordinal regression uses the native immediate push;
the initial test accidentally selected the prologue push BP and was corrected.

### Track 2 wrapper at 12:0239

Recovered `Proc12_0239(var A0: TRecP)` forwarding literal 2 and the Byte
reference `A0.B10F` to the reviewed private `12:01fa` helper. Native extent
is 21 bytes. The locked build and option-track regression passed.
`tools/byte_match.py --target 12:0x0239 --source .scratch/g08-0239.pas
--tag g08-0239` measured 10/10 instruction shapes, a 15/21-byte raw
prefix, and 0 raw exact occurrences. Probe contains the same helper and
wrapper with local storage in a unit called by Run; its near-call placement
differs. No stored verdict or actual main-image linkage is claimed.

### Track 3 wrapper at 12:024e

Recovered `Proc12_024E(var A0: TRecP)` forwarding literal 3 and the Byte
reference `A0.B10F` to the reviewed private `12:01fa` helper. Native extent
is 21 bytes. The locked build and option-track regression passed.
`tools/byte_match.py --target 12:0x024e --source .scratch/g08-024e.pas
--tag g08-024e` measured 10/10 instruction shapes, a 15/21-byte raw
prefix, and 0 raw exact occurrences. Probe contains the same helper and
wrapper with local storage in a unit called by Run; its near-call placement
differs. No stored verdict or actual main-image linkage is claimed.

### Track 4 wrapper at 12:0263

Recovered `Proc12_0263(var A0: TRecP)` forwarding literal 4 and the Byte
reference `A0.B10F` to the reviewed private `12:01fa` helper. Native extent
is 21 bytes. The locked build and option-track regression passed.
`tools/byte_match.py --target 12:0x0263 --source .scratch/g08-0263.pas
--tag g08-0263` measured 10/10 instruction shapes, a 15/21-byte raw
prefix, and 0 raw exact occurrences. Probe contains the same helper and
wrapper with local storage in a unit called by Run; its near-call placement
differs. No stored verdict or actual main-image linkage is claimed.

### Track 5 wrapper at 12:0278

Recovered `Proc12_0278(var A0: TRecP)` forwarding literal 5 and the Byte
reference `A0.B10F` to the reviewed private `12:01fa` helper. Native extent
is 21 bytes. The locked build and option-track regression passed.
`tools/byte_match.py --target 12:0x0278 --source .scratch/g08-0278.pas
--tag g08-0278` measured 10/10 instruction shapes, a 15/21-byte raw
prefix, and 0 raw exact occurrences. Probe contains the same helper and
wrapper with local storage in a unit called by Run; its near-call placement
differs. No stored verdict or actual main-image linkage is claimed.

### Track 6 wrapper at 12:028d

Recovered `Proc12_028D(var A0: TRecP)` forwarding literal 6 and the Byte
reference `A0.B10F` to the reviewed private `12:01fa` helper. Native extent
is 21 bytes. The locked build and option-track regression passed.
`tools/byte_match.py --target 12:0x028d --source .scratch/g08-028d.pas
--tag g08-028d` measured 10/10 instruction shapes, a 15/21-byte raw
prefix, and 0 raw exact occurrences. Probe contains the same helper and
wrapper with local storage in a unit called by Run; its near-call placement
differs. No stored verdict or actual main-image linkage is claimed.

### Track 7 wrapper at 12:02a2

Recovered `Proc12_02A2(var A0: TRecP)` forwarding literal 7 and the Byte
reference `A0.B10F` to the reviewed private `12:01fa` helper. Native extent
is 21 bytes. The locked build and option-track regression passed.
`tools/byte_match.py --target 12:0x02a2 --source .scratch/g08-02a2.pas
--tag g08-02a2` measured 10/10 instruction shapes, a 15/21-byte raw
prefix, and 0 raw exact occurrences. Probe contains the same helper and
wrapper with local storage in a unit called by Run; its near-call placement
differs. No stored verdict or actual main-image linkage is claimed.

### 2026-11-12: HAUS 249d

Recovered `release house allocations` at `9:249d` (135 native bytes). The full
locked project build and house native-contract regressions passed.
`tools/byte_match.py --target 9:0x249d --source .scratch/g08-249d.pas
--tag g08-249d` measured 43/43 instruction shapes, a 22/135-byte
raw prefix, and 0 raw exact occurrences. Probe uses the recovered body
with local storage replacing MAP addresses; see the shared callee evidence
below for semantics and the operand limits. This does not establish main-image
linkage or a managed byte-match verdict.

## 2026-11-12: shared HAUS runtime callee evidence

The strict native call map resolves the state-file calls to System segment 33:
`$0cb7` selects DOS read ($3f), `$0cbe` selects write ($40), and their shared
body multiplies the requested count by the file record size, performs INT 21h,
optionally writes a result through the last far pointer, and returns 14 bytes.
This establishes `BlockRead/BlockWrite(var file, var buffer, count)` with a nil
optional result, not a pair of arbitrary Word arguments. The nine native counts
are 2,1,2,$1cd8,4,1,1,1,1. The $1cd8 extent is the existing 26 * 284-byte record
array; the four-byte transfer at $664a includes the adjacent $664c Word. Source
uses the existing MAP owners. I/O checking is disabled only within these recovered
routines and restored afterward, preserving the native absence of added checks.

The allocation cleanup calls System `$019c` with a far allocation and Word size
(retf 6); `$20c4` checks a nil object then invokes its virtual destructor with flag
1 (retf 4), the stock TObject.Free convention. The three planes use $5a00 each,
then $db6, $1cd8 and $1f, followed by objects $6650,$6658,$6666,$666c in that order.
The source does not clear freed pointers; the native routine does not either.

Text-file paths resolve to System `$0625` (file record/name initialization,
retf 8), `$06ac` (open for reading, retf 4), and `$070b` (close, retf 4).
`$0a31` reads the short-string buffer with a Word bound, returns 6 bytes and
leaves the already pushed file pointer for `$08ef` (retf 4). Numeric `$0aa2`
returns DX:AX without popping that file pointer, and `$095a` consumes its four
bytes afterward. Pascal Read/ReadLn generates those intrinsic conventions;
replacing them with ordinary ten-byte stub calls would corrupt the stack.
The native table routines use a 256-byte Text record, 256-byte line and compiler
concatenation temporary. Explicit unused line locals retain the evidenced frame
in the numeric-reading variants. Copy/Delete operate on five-character fields;
all transfer, EOF, sentinel and loop details are retained, including short-string
copies of exactly 255 bytes rather than a whole 256-byte assignment.

The table-loader probes substitute local owners for the same MAP storage views.
They compare complete body shapes but generalize DS/string/call operands; they
are not proof of relocated data placement, external file contents or gameplay.
Paths are read through the native short-string byte-length convention; this does
not establish the original declaration's maximum string capacity. No extracted
game data or text content is tracked. The filenames are native code literals.

**Iterated DGROUP limitation:** coordinator evidence says segment 34's 11,641
encoded bytes expand to 19,074 initialized bytes. No loader changes are made here.
The GUI probes at initialized DS `$133c` and the HAUS rectangle rows at `$1a52`
remain tentative until logical storage is checked against the expanded image.
The recovered MAP views above are BSS addresses beyond $4a82, read directly from
native instruction operands; no VMT or initialized-data pointer was inferred by
indexing the encoded segment. Expanded-data ownership and current DATAVAL initial
values require integration with the loader correction before gameplay claims.

### 2026-11-12: HAUS 2524

Recovered `save house state` at `9:2524` (198 native bytes). The full
locked project build and house native-contract regressions passed.
`tools/byte_match.py --target 9:0x2524 --source .scratch/g08-2524.pas
--tag g08-2524` measured 103/103 instruction shapes, a 9/198-byte
raw prefix, and 0 raw exact occurrences. Probe uses the recovered body
with local storage replacing MAP addresses; see the shared callee evidence
below for semantics and the operand limits. This does not establish main-image
linkage or a managed byte-match verdict.

### 2026-11-12: HAUS 25ea

Recovered `load house state` at `9:25ea` (198 native bytes). The full
locked project build and house native-contract regressions passed.
`tools/byte_match.py --target 9:0x25ea --source .scratch/g08-25ea.pas
--tag g08-25ea` measured 103/103 instruction shapes, a 9/198-byte
raw prefix, and 0 raw exact occurrences. Probe uses the recovered body
with local storage replacing MAP addresses; see the shared callee evidence
below for semantics and the operand limits. This does not establish main-image
linkage or a managed byte-match verdict.

### 2026-11-12: HAUS 2dff

Recovered `load hauspos.dat table` at `9:2dff` (206 native bytes). The full
locked project build and house native-contract regressions passed.
`tools/byte_match.py --target 9:0x2dff --source .scratch/g08-2dff.pas
--tag g08-2dff` measured 79/79 instruction shapes, a 17/206-byte
raw prefix, and 0 raw exact occurrences. Probe uses the recovered body
with local storage replacing MAP addresses; see the shared callee evidence
below for semantics and the operand limits. This does not establish main-image
linkage or a managed byte-match verdict.

### 2026-11-12: HAUS 2ed8

Recovered the HausNr.dat loader at `9:2ed8` (216 bytes), including its
fatal EOF path. The first probe incorrectly reused Hauspos's nonfatal EOF
handling and was rejected at 42/83 positional instruction agreement. The
native branch at `9:2f40` calls System Halt with AX=0. The corrected source
and probe preserve it. `tools/byte_match.py --target 9:0x2ed8 --source
.scratch/g08-2ed8.pas --tag g08-2ed8-fixed` measured 83/83 instruction
shapes, 17/216 raw prefix bytes and zero raw exact occurrences. Locked
whole-project build and house regressions passed. The same native review
established fatal EOF for gfxpos, straspos and Flusspos; grounpos and groundNr
retain the last line on EOF. No main-image linkage or stored verdict is claimed.

### 2026-11-12: HAUS 2fbd

Recovered `load grounpos.dat table` at `9:2fbd` (206 native bytes). The full
locked project build and house native-contract regressions passed.
`tools/byte_match.py --target 9:0x2fbd --source .scratch/g08-2fbd.pas
--tag g08-2fbd` measured 79/79 instruction shapes, a 17/206-byte
raw prefix, and 0 raw exact occurrences. Probe uses the recovered body
with local storage replacing MAP addresses; see the shared callee evidence
in this finding index for semantics and the operand limits. This does not establish main-image
linkage or a managed byte-match verdict.

### 2026-11-12: HAUS 3098

Recovered `load groundnr.dat table` at `9:3098` (207 native bytes). The full
locked project build and house native-contract regressions passed.
`tools/byte_match.py --target 9:0x3098 --source .scratch/g08-3098.pas
--tag g08-3098` measured 80/80 instruction shapes, a 17/207-byte
raw prefix, and 0 raw exact occurrences. Probe uses the recovered body
with local storage replacing MAP addresses; see the shared callee evidence
in this finding index for semantics and the operand limits. This does not establish main-image
linkage or a managed byte-match verdict.

### 2026-11-12: HAUS 3172

Recovered `load gfxpos.dat table` at `9:3172` (215 native bytes). The full
locked project build and house native-contract regressions passed.
`tools/byte_match.py --target 9:0x3172 --source .scratch/g08-3172.pas
--tag g08-3172` measured 82/82 instruction shapes, a 17/215-byte
raw prefix, and 0 raw exact occurrences. Probe uses the recovered body
with local storage replacing MAP addresses; see the shared callee evidence
in this finding index for semantics and the operand limits. This does not establish main-image
linkage or a managed byte-match verdict.

### 2026-11-12: HAUS 3256

Recovered `load straspos.dat table` at `9:3256` (214 native bytes). The full
locked project build and house native-contract regressions passed.
`tools/byte_match.py --target 9:0x3256 --source .scratch/g08-3256.pas
--tag g08-3256` measured 82/82 instruction shapes, a 17/214-byte
raw prefix, and 0 raw exact occurrences. Probe uses the recovered body
with local storage replacing MAP addresses; see the shared callee evidence
in this finding index for semantics and the operand limits. This does not establish main-image
linkage or a managed byte-match verdict.

### 2026-11-12: HAUS 3339

Recovered `load flusspos.dat table` at `9:3339` (214 native bytes). The full
locked project build and house native-contract regressions passed.
`tools/byte_match.py --target 9:0x3339 --source .scratch/g08-3339.pas
--tag g08-3339` measured 82/82 instruction shapes, a 17/214-byte
raw prefix, and 0 raw exact occurrences. Probe uses the recovered body
with local storage replacing MAP addresses; see the shared callee evidence
in this finding index for semantics and the operand limits. This does not establish main-image
linkage or a managed byte-match verdict.

### 2026-11-12: HAUS 341c

Recovered `load house price table` at `9:341c` (197 native bytes). The full
locked project build and house native-contract regressions passed.
`tools/byte_match.py --target 9:0x341c --source .scratch/g08-341c.pas
--tag g08-341c` measured 71/71 instruction shapes, a 17/197-byte
raw prefix, and 0 raw exact occurrences. Probe uses the recovered body
with local storage replacing MAP addresses; see the shared callee evidence
in this finding index for semantics and the operand limits. This does not establish main-image
linkage or a managed byte-match verdict.

### 2026-11-12: HAUS 34ee

Recovered `load house numeric attributes` at `9:34ee` (148 native bytes). The full
locked project build and house native-contract regressions passed.
`tools/byte_match.py --target 9:0x34ee --source .scratch/g08-34ee.pas
--tag g08-34ee` measured 56/56 instruction shapes, a 17/148-byte
raw prefix, and 0 raw exact occurrences. Probe uses the recovered body
with local storage replacing MAP addresses; see the shared callee evidence
in this finding index for semantics and the operand limits. This does not establish main-image
linkage or a managed byte-match verdict.

### 2026-11-12: HAUS 358f

Recovered `load house names` at `9:358f` (279 native bytes). The full
locked project build and house native-contract regressions passed.
`tools/byte_match.py --target 9:0x358f --source .scratch/g08-358f.pas
--tag g08-358f` measured 98/98 instruction shapes, a 17/279-byte
raw prefix, and 0 raw exact occurrences. Probe uses the recovered body
with local storage replacing MAP addresses; see the shared callee evidence
in this finding index for semantics and the operand limits. This does not establish main-image
linkage or a managed byte-match verdict.

### 2026-11-12: HAUS 36b2

Recovered `load selection text` at `9:36b2` (159 native bytes). The full
locked project build and house native-contract regressions passed.
`tools/byte_match.py --target 9:0x36b2 --source .scratch/g08-36b2.pas
--tag g08-36b2` measured 61/61 instruction shapes, a 17/159-byte
raw prefix, and 0 raw exact occurrences. Probe uses the recovered body
with local storage replacing MAP addresses; see the shared callee evidence
in this finding index for semantics and the operand limits. This does not establish main-image
linkage or a managed byte-match verdict.

### 2026-11-12: HAUS 375e

Recovered `load sabotage text` at `9:375e` (275 native bytes). The full
locked project build and house native-contract regressions passed.
`tools/byte_match.py --target 9:0x375e --source .scratch/g08-375e.pas
--tag g08-375e` measured 104/104 instruction shapes, a 17/275-byte
raw prefix, and 0 raw exact occurrences. Probe uses the recovered body
with local storage replacing MAP addresses; see the shared callee evidence
in this finding index for semantics and the operand limits. This does not establish main-image
linkage or a managed byte-match verdict.

### 2026-11-12: HAUS 387c

Recovered `load error text` at `9:387c` (177 native bytes). The full
locked project build and house native-contract regressions passed.
`tools/byte_match.py --target 9:0x387c --source .scratch/g08-387c.pas
--tag g08-387c` measured 67/67 instruction shapes, a 17/177-byte
raw prefix, and 0 raw exact occurrences. Probe uses the recovered body
with local storage replacing MAP addresses; see the shared callee evidence
in this finding index for semantics and the operand limits. This does not establish main-image
linkage or a managed byte-match verdict.

## 2026-11-12: television close sequence at 9:034f

Recovered the private no-argument helper called by TFernseher.FormHide. It
writes low/high Words 2/0 at $6672/$6674, hides Panel1, ejects MediaPlayer1,
clears $662c, closes MediaPlayer1, then conditionally closes MediaPlayer2,
restores sound and clears $662d. The local packed view of MAP.Pad6670 combines
the two native Word stores into a four-byte value solely to reproduce DCC's
literal-store spelling; no original semantic type or extra storage is claimed.
Native receiver offsets $188,$184,$184,$18c agree with the compiled form fields.

The callee chain resolves $2258 to Controls and $28b5/$1b18 to MPlayer.
The stock TMediaPlayer.Eject probe (`tools/byte_match.py --target 25:0x28b5
--source .scratch/g08-eject.pas --tag g08-eject`) matches 64/64 instructions
and all 246 bytes outside direct far-call operands, including command $80d,
flag $100 and the receiver field offsets. MPlayer $1b18 uses command $804.
No library source or bytes were copied into the reconstruction.

The two-Word source prototype was rejected at 5/34 positional agreement because
DCC emits XOR/store for a standalone zero Word. The four-byte literal view
(`tools/byte_match.py --target 9:0x034f --source .scratch/g08-034f.pas
--tag g08-034f-long`) matches 34/34 instruction shapes. Its 116 instruction
bytes differ only at direct DS operands and direct far-call operands; no
receiver-field displacement is excluded. Raw prefix: 5/118; raw occurrences: 0.
The inventory's 118-byte physical extent includes trailing bytes `01 20`
after RET, a one-character space literal before the following procedure.
Those two bytes are not reproduced by this standalone helper, so this is not
a complete 118-byte match or stored verdict. Whole-project build and the house
regressions passed. Actual gameplay and linked operand placement remain unverified.

## 2026-11-12: conditional television stop at 9:26b7

Recovered the private helper with its ignored Word argument and near RET 2.
It tests $662c = 1, calls the reviewed 9:034f helper, then re-reads $662d = 1
before closing MediaPlayer2 and restoring sound. The second check remains after
the call even though that helper ordinarily clears the flag: library callbacks
can change state, so removing the recheck would change the native sequence.
The receiver at $6628 is the same TFernseher view established for 9:034f.

`tools/byte_match.py --target 9:0x26b7 --source .scratch/g08-26b7.pas
--tag g08-26b7` measured 19/19 instruction shapes over the complete 63-byte
extent, a 5/63-byte raw prefix and zero raw exact occurrences (Forms, -$S-).
The probe contains both reviewed helpers and the same component-field layout,
with local globals and sound-call stubs. This is shape/ABI evidence, not operand
equality or a stored verdict. Locked whole-project build and house regressions
passed. Native sound callee bodies were reviewed separately; their source owners
remain SOUND, and no synthetic reachability root was added.

## 2026-11-12: OPTION pointer forwarding at 12:0163

Recovered the pointer-value handoff through the existing two-Word declaration
of Proc12_0E80. Native $6edc is the last four bytes of MAP.Pad6ED4; its stored
selector is pushed before its stored offset. The callee reads the pair at BP+6
as a far receiver and returns four argument bytes. Neither the pointer slot's
address nor an invented selector is passed. No existing caller or callee
signature was changed; the unrelated 12:0151 candidate remains for separate review.

`tools/byte_match.py --target 12:0x0163 --source .scratch/g08-0163.pas
--tag g08-0163 --candidates` reports no exact occurrence. Its best fuzzy result
is an unrelated 16-byte library wrapper, and is explicitly rejected as this
source's measurement. Inspection of the minimal -$S- probe identifies the unique
actual caller at SEG0:$23: 20 bytes, seven instructions, RETF 4. Its two direct
memory pushes read adjacent stored words in high/low order. The native caller
has 18 bytes/eight instructions and uses LES/push ES/push DI instead. This is
a behavior/ABI candidate with a two-byte code-generation gap, not a shape or raw
match. Replacing the existing Word-pair declaration needs a coordinated review
of 12:0151 and 12:0e80 before attempting the pointer-formal spelling.
The locked project build and native stack-contract regression passed. The callee
body remains unrecovered, so end-to-end close behavior is not claimed.

## 2026-11-12: OPTION control handoff at 12:0175

Recovered the $6ee0 receiver handoff to HIGHSCOR 8:2579, the Byte store at
receiver+$c8c, and the Enabled=True/False calls for that receiver and $6edc.
The strict native map identifies both setters as Controls 29:1cb8. Its complete
42-byte/17-instruction stock SDK body was located in the same probe and agrees
outside direct far-call operands, establishing Enabled rather than Visible.
The game callee's complete 710-byte native body was reviewed; it reads the far
receiver at BP+6, clears its $c8c Byte and returns four argument bytes. Its source
implementation remains HIGHSCOR's responsibility and is still a scaffold here.

`tools/byte_match.py --target 12:0x0175 --source .scratch/g08-0175.pas
--tag g08-0175 --candidates` identifies the actual -$S- caller at SEG0:$41:
56 bytes/19 instructions against native 54 bytes/20 instructions, raw prefix
3, no exact occurrence. The first call's existing two-Word declaration requires
two direct memory pushes instead of LES/push ES/push DI. The actual emitted
caller was independently checked for stored high/low word order, the $c8c Byte
store, and RETF 4. The BSS views allocate no storage and make no claim about the
receiver's original subclass beyond the evidenced TControl operations. The
locked full build and native call/flag-contract regression passed. This is an
ABI/behavior candidate, not a byte match or end-to-end high-score recovery.

## 2026-11-12: OPTION conditional Byte update at 12:0637

Recovered the receiver+$10f Byte copy to logical DS $0065 and the conditional
write of 1 to DS $133c when that receiver Byte is zero. The logical container
identities are Pair0060[5] and PadData1200_00CA[$72] ($12ca+$72=$133c); both
widths and the branch are read from code, not inferred from encoded DGROUP
contents. DATEN 2:0f96 independently writes zero to $1334,$133c,$133e as Bytes.
No original meaning is assigned to the $133c flag.

`tools/byte_match.py --target 12:0x0637 --source .scratch/g08-0637.pas
--tag g08-0637` measured 10/10 instruction shapes, a 12/31-byte raw prefix
and zero exact occurrences. The probe replaces only the two data containers
with local arrays and retains the same receiver record view. The locked full
build and native cell/branch regression passed. This resolves the source-body
work previously held in preliminary triage; actual logical data initialization
and data placement still require the iterated-data correction and verification.
No raw/data/semantic verdict is recorded from this probe.

## 2026-11-12: television hit testing at 9:1599

Recovered the near Boolean wrapper with two signed 16-bit coordinates and a
signed Byte region index (six stack bytes). The four Word operands are read
from logical $1a52 + Region*8, then $1a54,$1a56,$1a58, and passed to the reviewed
GFX 6:1517 signed inclusive bounds test. Native callers use region ids 1..6 and
test AL. The packed local view uses 82 padding bytes and seven eight-byte rows
within the existing 142-byte Data1A00_0000 container; no allocation or initial
coordinate values were invented. HAUS now imports that existing owner directly.

`tools/byte_match.py --target 9:0x1599 --source .scratch/g08-1599.pas
--tag g08-1599` measured 28/28 instruction shapes, a 21/77-byte raw prefix
and zero raw exact occurrences. The probe uses the same view and bounds wrapper
with local storage and the canonical signed comparison spelling. The full build
and native index/word-layout regression passed. All type and offset deductions
come from code and the callee, not the encoded data bytes. This resolves the
source-body work formerly held in preliminary triage; current initialized table
contents still require the expanded-DGROUP data-generation correction. No data
agreement, linked placement, gameplay or managed byte verdict is claimed.

## 2026-11-12: television dragging at 9:2955

Recovered the wired tvleiimageMouseMove callback. It requires the Byte at $190
and ssLeft, writes the cursor point directly into $195/$197, and sets Left/Top
to min(screen dimension minus form dimension, max(0, cursor minus anchor)).
The packed prefix view puts the anchor at $191/$193 and cursor at $195/$197;
it allocates no memory and leaves the existing class's 12 private bytes intact.
All subtractions stay signed 16-bit before their LongInt extension. Return
cleanup remains 14 bytes. No event X/Y substitution or extra zero clamp was added.

The USER ordinal-17 import chain includes 9:296f, 9:28c2 and 9:1a14. The four
math calls belong to the internal segment-word chain headed at 9:05b1, target
segment 7 one-based: GFX 6:0f19 and 6:0f53. Their complete 58-byte bodies both
return eight argument bytes and implement signed LongInt max/min. The upper
bound remains on the stack across the inner max call. Thus the historical
OPTION FarF19(three LongInts)/FarF53(one LongInt) interpretation is refuted;
those addressless legacy caller scaffolds need a separate caller repair.
This callback calls the existing canonical GFX definitions directly.

The first pointer-arithmetic probe expanded to 85 instructions; the packed
field view removes those address calculations. `tools/byte_match.py --target
9:0x2955 --source .scratch/g08-2955.pas --tag g08-2955-view` measured 57/57
instructions, a 32/141-byte raw prefix and no exact occurrence (Forms, -$S-).
Comparing all 141 bytes leaves differences only at direct DS operands and
far-call operands; stack slots, receiver offsets and branch bytes agree.
The probe uses the existing form field order and canonical LongInt helpers.
The full project build and native field/clamp regression passed. No actual
window interaction or linked/data equality was tested or claimed.

**Resolver limitation:** internal_call_address_targets currently skips a typed
record's chain walk when its head already decodes as a direct call. Walking
that same validated atype-2 record with chained_head_call_sites resolves the
remaining calls. Likewise, atype-3 import chains link call offset words, not
standalone function entries: GDI ordinal 34 and USER ordinals 13/17 account for
the misleading 0981/16ea/0fb8/10dd/etc. apparent targets. No shared resolver or
loader was patched in this lane. This corrects the preliminary missing-callee
classifications; absent entries at those link words are not concrete blockers.

## 2026-11-12: checked event ABI at 9:0a54

An external typed-signature hint was independently checked against the callee,
its call chains and a fresh DCC capture probe. The declaration now groups the
same 20 argument bytes as three Words, three LongInt-sized value carriers and
a Boolean flag. Generic A0..A5 names retain uncertainty about value roles;
Amount/Date labels were not adopted. This is an ABI regroup only: the 2,197-byte,
667-instruction body remains an empty scaffold with no source-progress or byte
verdict. Four-byte record copies alone do not establish pointer field types.

Native reads: Word BP+$18/$16/$14, Word pairs BP+$10/$12, BP+$0c/$0e,
BP+$08/$0a, and Byte BP+$06; RETF $14. Native 5:0964 pushes event $25,
actor [$6548], zero, [$654c:$654a], zero/zero, the saved [$5532:$5530]
pair and zero. Native 20:122e zero-extends its actor Byte before the Word push
and passes the final value from receiver+5/+3 before a zero flag. The flag is
read/copied as a Byte and truth-tested against zero; no historical spelling,
value-role signedness proof or broader Boolean input domain is claimed.
Walking both the direct heads and their complete typed segment-word chains
finds all 46 references to 9:0a54, rather than the strict map's two heads.

`uv run --frozen rebrew build delphi .scratch/abi0a54/PROBE.DPR --output
.scratch/abi0a54/PROBE.EXE --map .scratch/abi0a54/PROBE.MAP --dcc-args='-$S-'`
compiled the grouped declaration with a capture body and False/True callers.
The decoded capture at SEG0:$0002 reads exactly the native cells above and
returns 20 bytes. The same-invocation map and output remain local. The whole
project build and native frame-contract regression passed. No source callers
currently reference this entry, so no other unit was edited.

The old generator dossier's terminal names $0fb8/$10dd/$1202/$12da/$1581 were
import-chain words, not independent callees, and that false blocker statement
has been removed. Retained native facts for later body work: 26 records with
stride $11c; the search uses the paired $ffff markers; I=$19 triggers a shift,
including the slot-25-only-empty boundary case; the local frame is $106 bytes;
the event-kind dispatch uses logical table $199e and five code-table branches.
Earlier far-pointer spelling/probe claims in the discarded dossier are historical,
not fresh measurements. Actual constructor/class bindings and initialized data
must still be reviewed with the logical data image before body reconstruction.

## 2026-11-12: house reset sequence at 9:2a05

Recovered the three calls to THINTERG 0:1ea0, DATEN 2:0f96 and ANIM
17:0002 in native order. Reviewed each callee's complete native body
(301, 20 and 10 bytes); each accepts zero stack arguments. The typed
segment-word fixup chains distinguish ANIM from the unrelated 21:0002.
The latter two source callees remain scaffolds, so this restores the caller
sequence without claiming an end-to-end reset implementation.

The isolated probe measured 7/7 instruction shapes, 20 bytes and a four-byte
raw prefix, with no exact occurrence. All differences are far-call operands;
those operands are independently bound by the native relocation chains.
The full project build and native call-order regression passed.

### Song 1 selector at 12:044f

Recovered Proc12_044F forwarding literal 1 and the receiver Byte at $10f
to 12:02b7. Read the complete 408-byte helper: its Word at BP+8 is the
selector, BP+4/+6 is a Byte reference, and its near return discards six
bytes. The prototype now expresses that existing ABI; the helper body
remains a scaffold. This restores only the caller's forwarding behavior.
The isolated probe measured 10/10 shapes, 15/21 raw prefix and 0
exact occurrences. The local helper is empty, so near-call placement differs;
no exact linked match or playback behavior is claimed. The project build
and native receiver/literal/call-target regression passed.

### Song 2 selector at 12:0464

Recovered Proc12_0464 forwarding literal 2 and the receiver Byte at $10f
to 12:02b7. Read the complete 408-byte helper: its Word at BP+8 is the
selector, BP+4/+6 is a Byte reference, and its near return discards six
bytes. The prototype now expresses that existing ABI; the helper body
remains a scaffold. This restores only the caller's forwarding behavior.
The isolated probe measured 10/10 shapes, 15/21 raw prefix and 0
exact occurrences. The local helper is empty, so near-call placement differs;
no exact linked match or playback behavior is claimed. The project build
and native receiver/literal/call-target regression passed.

### Song 3 selector at 12:0479

Recovered Proc12_0479 forwarding literal 3 and the receiver Byte at $10f
to 12:02b7. Read the complete 408-byte helper: its Word at BP+8 is the
selector, BP+4/+6 is a Byte reference, and its near return discards six
bytes. The prototype now expresses that existing ABI; the helper body
remains a scaffold. This restores only the caller's forwarding behavior.
The isolated probe measured 10/10 shapes, 15/21 raw prefix and 0
exact occurrences. The local helper is empty, so near-call placement differs;
no exact linked match or playback behavior is claimed. The project build
and native receiver/literal/call-target regression passed.

### Song 4 selector at 12:048e

Recovered Proc12_048E forwarding literal 4 and the receiver Byte at $10f
to 12:02b7. Read the complete 408-byte helper: its Word at BP+8 is the
selector, BP+4/+6 is a Byte reference, and its near return discards six
bytes. The prototype now expresses that existing ABI; the helper body
remains a scaffold. This restores only the caller's forwarding behavior.
The isolated probe measured 10/10 shapes, 15/21 raw prefix and 0
exact occurrences. The local helper is empty, so near-call placement differs;
no exact linked match or playback behavior is claimed. The project build
and native receiver/literal/call-target regression passed.

### Song 5 selector at 12:04a3

Recovered Proc12_04A3 forwarding literal 5 and the receiver Byte at $10f
to 12:02b7. Read the complete 408-byte helper: its Word at BP+8 is the
selector, BP+4/+6 is a Byte reference, and its near return discards six
bytes. The prototype now expresses that existing ABI; the helper body
remains a scaffold. This restores only the caller's forwarding behavior.
The isolated probe measured 10/10 shapes, 15/21 raw prefix and 0
exact occurrences. The local helper is empty, so near-call placement differs;
no exact linked match or playback behavior is claimed. The project build
and native receiver/literal/call-target regression passed.

### Song 6 selector at 12:04b8

Recovered Proc12_04B8 forwarding literal 6 and the receiver Byte at $10f
to 12:02b7. Read the complete 408-byte helper: its Word at BP+8 is the
selector, BP+4/+6 is a Byte reference, and its near return discards six
bytes. The prototype now expresses that existing ABI; the helper body
remains a scaffold. This restores only the caller's forwarding behavior.
The isolated probe measured 10/10 shapes, 15/21 raw prefix and 0
exact occurrences. The local helper is empty, so near-call placement differs;
no exact linked match or playback behavior is claimed. The project build
and native receiver/literal/call-target regression passed.

### Song 7 selector at 12:04cd

Recovered Proc12_04CD forwarding literal 7 and the receiver Byte at $10f
to 12:02b7. Read the complete 408-byte helper: its Word at BP+8 is the
selector, BP+4/+6 is a Byte reference, and its near return discards six
bytes. The prototype now expresses that existing ABI; the helper body
remains a scaffold. This restores only the caller's forwarding behavior.
The isolated probe measured 10/10 shapes, 15/21 raw prefix and 0
exact occurrences. The local helper is empty, so near-call placement differs;
no exact linked match or playback behavior is claimed. The project build
and native receiver/literal/call-target regression passed.

### Animation control at 12:05cb

Recovered Proc12_05CB. The toggle at 05cb writes the logical DS $55 Byte and
chooses ANIM 17:7f4a/7ee3, then 7fb1 or DATWIN 4:04b0 plus image.Refresh.
The mode callbacks write logical $58/$59, clear the two peers through
SEG24 24:06fe, then use the same map refresh sequence. Complete native
callee bodies establish the zero-argument animation calls, eight-byte peer
clear ABI, four-byte main callback and Controls.Refresh virtual $48 call.
The packed mode view keeps the $17c LongInt and $2c00 + n*$118 records.
Logical data cell widths come from instructions, not encoded seg34 values.

The project build and native flag/peer/branch regression passed. The isolated
probe measured 25/25 instruction shapes, 78 bytes and a 12-byte
raw prefix. No whole-image/data equality or actual animation was tested.
The called SEG24 peer-clear body and DATWIN main callback still contain
scaffolds; this change restores this caller, with that dependency explicit.

### Animation control at 12:0656

Recovered Proc12_0656. The toggle at 05cb writes the logical DS $55 Byte and
chooses ANIM 17:7f4a/7ee3, then 7fb1 or DATWIN 4:04b0 plus image.Refresh.
The mode callbacks write logical $58/$59, clear the two peers through
SEG24 24:06fe, then use the same map refresh sequence. Complete native
callee bodies establish the zero-argument animation calls, eight-byte peer
clear ABI, four-byte main callback and Controls.Refresh virtual $48 call.
The packed mode view keeps the $17c LongInt and $2c00 + n*$118 records.
Logical data cell widths come from instructions, not encoded seg34 values.

The project build and native flag/peer/branch regression passed. The isolated
probe measured 30/30 instruction shapes, 100 bytes and a 6-byte
raw prefix. No whole-image/data equality or actual animation was tested.
The called SEG24 peer-clear body and DATWIN main callback still contain
scaffolds; this change restores this caller, with that dependency explicit.

### Animation control at 12:06ba

Recovered Proc12_06BA. The toggle at 05cb writes the logical DS $55 Byte and
chooses ANIM 17:7f4a/7ee3, then 7fb1 or DATWIN 4:04b0 plus image.Refresh.
The mode callbacks write logical $58/$59, clear the two peers through
SEG24 24:06fe, then use the same map refresh sequence. Complete native
callee bodies establish the zero-argument animation calls, eight-byte peer
clear ABI, four-byte main callback and Controls.Refresh virtual $48 call.
The packed mode view keeps the $17c LongInt and $2c00 + n*$118 records.
Logical data cell widths come from instructions, not encoded seg34 values.

The project build and native flag/peer/branch regression passed. The isolated
probe measured 30/30 instruction shapes, 100 bytes and a 6-byte
raw prefix. No whole-image/data equality or actual animation was tested.
The called SEG24 peer-clear body and DATWIN main callback still contain
scaffolds; this change restores this caller, with that dependency explicit.

### Animation control at 12:071e

Recovered Proc12_071E. The toggle at 05cb writes the logical DS $55 Byte and
chooses ANIM 17:7f4a/7ee3, then 7fb1 or DATWIN 4:04b0 plus image.Refresh.
The mode callbacks write logical $58/$59, clear the two peers through
SEG24 24:06fe, then use the same map refresh sequence. Complete native
callee bodies establish the zero-argument animation calls, eight-byte peer
clear ABI, four-byte main callback and Controls.Refresh virtual $48 call.
The packed mode view keeps the $17c LongInt and $2c00 + n*$118 records.
Logical data cell widths come from instructions, not encoded seg34 values.

The project build and native flag/peer/branch regression passed. The isolated
probe measured 30/30 instruction shapes, 100 bytes and a 6-byte
raw prefix. No whole-image/data equality or actual animation was tested.
The called SEG24 peer-clear body and DATWIN main callback still contain
scaffolds; this change restores this caller, with that dependency explicit.

## 2026-11-12: options object release at 12:231c

Recovered the fifteen TObject.Free calls in their native order: receiver
fields $18c, $1a0, $1a4, $190, $194, $198, $19c, $1a8, $1ac, $1b0,
$1b4, $1b8, $1bc, $1c0, $1c4. The typed selector chain headed at $233b
binds these calls to System 33:20c4, the same complete Free body reviewed
for 9:249d. Each loaded field is an object reference, passed as ES:DI.
The source accepts the original four-byte receiver as a var TRecP.

The full build and release-order regression passed. The isolated probe
measured 79/79 instruction shapes, a 14/232-byte raw prefix and no exact
occurrence; only the far-call operand fields differ. The generic class views
are used only through inherited TObject.Free and add no allocation/VMT.
This does not establish the concrete subclasses or linked operand equality.

## 2026-11-12: options closure at 12:0e80

Recovered Hide, DATEN 2:29cc, DATEN 2:2ade(2), the fifteen-object release,
DATWIN 4:24b7, main-form SetFocus and Close in native order. Complete
callee bodies confirm each ABI; the SDK probe emits the native virtual
slot $78 for SetFocus. Hide 30:56ce is the 19-byte SetVisible(False)
wrapper and Close 30:54bd is the complete 242-byte form close routine.

Changed the receiver to var TRecP and repaired both existing source callers
0151/0163 to pass the object at MAP.Pad6ED4+8. The old 0151 Pad66CA alias
and forced zero selector were incorrect. Its old 51-byte match assertion
was also impossible: the complete native extent is 18 bytes. Both repaired
callers now measure 8/8 instructions and 18 bytes, with five-byte raw
prefixes; 0163 previously emitted 20 bytes/seven instructions. The new
close routine measures 25/25 instructions, 67 bytes and a nine-byte prefix.
No exact occurrence was found in any of the three isolated probes.
The whole project build and call-sequence regression passed. Native
field/stack offsets agree; linked globals and callee placement still differ.

## 2026-11-12: television close at 9:077a

Recovered the visible-form gate, saved Left/Top, zeroed client/image sizes,
DATEN flag update, optional media/sound cleanup, Hide, sound $0e and main
Show. The logical $67 clear and $61-controlled sound restoration remain
outside the visibility gate. The SDK client-size setters' complete 40-byte
bodies distinguish field $11e/Controls $18ce from $120/Controls $1919.
The typed internal chains bind Hide/Show to Forms 30:56ce/56e1 and the
sound calls to SOUND; all callees' native ABI bodies were reviewed.

The isolated probe measured 82/82 instructions, 261 bytes, five-byte raw
prefix and no exact occurrence. The project build and visibility/sound-tail
regression passed. Reused the existing TFernseher field order and MAP cells;
no new storage, class VMT or simulated media behavior was introduced.
Linked call/global operands and actual playback remain unverified.

## 2026-11-12: credit launcher at 12:01ab

Recovered TCreditform.Create followed by GFX 6:3c42. The selector fixup
at 12:01bd targets code segment 6, not DGROUP; VMT $3b22 points into
that code segment's TCreditform class/RTTI area ($3b9e/$3bf0 names).
The complete Forms 30:24ba constructor and GFX 6:3c42 helper were reviewed.
Likewise, the repeated bitmap class literal $083f resolves to code segment
28, whose class area contains TBitmap. Interpreting either offset as
segment-34 data was incorrect. This resolves the preliminary class blocker.

The existing SEG24.P74CA owner is cast to TComponent, and the result uses
MAP.G71F2[16] (logical $7232), with no new allocation for the global. The
GFX helper's existing two-Word signature is preserved: high selector then
low offset carry the same four receiver bytes. That signature prevents the
native LES/push ES/push DI spelling here, and GFX is outside this lane.

The isolated body is 51 bytes/18 instructions against native 49/19, with
13 positional instruction agreements, shape F1 .86, five-byte raw prefix
and no exact occurrence. The two memory pushes add two bytes and remove
one instruction compared with the native receiver forwarding. The full
build and code-VMT/global-index regression passed. No raw byte match,
linked VMT placement or actual form initialization was claimed.

Full check before this launcher: 152 tests, eight failures and one skip.
The failures are exactly the seven independently reproduced native baselines
and the expected status-freshness failure. No new regression was observed.

### Stock TypInfo.GetTypeData at 9:392d

Stock Delphi 1 TypInfo.GetTypeData: complete 21-byte SDK body equals native raw bytes. Probe source calls the named public TypInfo routine, using
SysUtils.TMethod for the method pair; SDK bodies come from the unmodified
rebrew/delphi:1.0-win16 toolchain. Match at SDK SEG0:$0c58;
0 intra-body address words adjusted, no other masking. The full
21-byte extent, including inline float tables where present, was checked.
Removed the duplicate HAUS definition and retired its incorrect binding
through the reviewed digest API. The generator preserves reviewed retirements.
The original native row/history remains; no source byte verdict or raw-link
provider claim was assigned. Stock TypInfo stays linked normally. The project
build and retirement-preservation regression passed.

### Stock TypInfo.IsStoredProp at 9:3a96

Stock Delphi 1 TypInfo.IsStoredProp: complete 75-byte SDK body equals native raw bytes. Probe source calls the named public TypInfo routine, using
SysUtils.TMethod for the method pair; SDK bodies come from the unmodified
rebrew/delphi:1.0-win16 toolchain. Match at SDK SEG0:$0dc1;
0 intra-body address words adjusted, no other masking. The full
75-byte extent, including inline float tables where present, was checked.
Removed the duplicate HAUS definition and retired its incorrect binding
through the reviewed digest API. The generator preserves reviewed retirements.
The original native row/history remains; no source byte verdict or raw-link
provider claim was assigned. Stock TypInfo stays linked normally. The project
build and retirement-preservation regression passed.

### Stock TypInfo.GetOrdProp at 9:3ae1

Stock Delphi 1 TypInfo.GetOrdProp: complete 144-byte SDK body equals native raw bytes. Probe source calls the named public TypInfo routine, using
SysUtils.TMethod for the method pair; SDK bodies come from the unmodified
rebrew/delphi:1.0-win16 toolchain. Match at SDK SEG0:$0e0c;
0 intra-body address words adjusted, no other masking. The full
144-byte extent, including inline float tables where present, was checked.
Removed the duplicate HAUS definition and retired its incorrect binding
through the reviewed digest API. The generator preserves reviewed retirements.
The original native row/history remains; no source byte verdict or raw-link
provider claim was assigned. Stock TypInfo stays linked normally. The project
build and retirement-preservation regression passed.

### Stock TypInfo.SetOrdProp at 9:3b71

Stock Delphi 1 TypInfo.SetOrdProp: complete 128-byte SDK body equals native raw bytes. Probe source calls the named public TypInfo routine, using
SysUtils.TMethod for the method pair; SDK bodies come from the unmodified
rebrew/delphi:1.0-win16 toolchain. Match at SDK SEG0:$0e9c;
0 intra-body address words adjusted, no other masking. The full
128-byte extent, including inline float tables where present, was checked.
Removed the duplicate HAUS definition and retired its incorrect binding
through the reviewed digest API. The generator preserves reviewed retirements.
The original native row/history remains; no source byte verdict or raw-link
provider claim was assigned. Stock TypInfo stays linked normally. The project
build and retirement-preservation regression passed.

### Stock TypInfo.GetStrProp at 9:3bf1

Stock Delphi 1 TypInfo.GetStrProp: complete 90-byte SDK body equals native raw bytes. Probe source calls the named public TypInfo routine, using
SysUtils.TMethod for the method pair; SDK bodies come from the unmodified
rebrew/delphi:1.0-win16 toolchain. Match at SDK SEG0:$0f1c;
0 intra-body address words adjusted, no other masking. The full
90-byte extent, including inline float tables where present, was checked.
Removed the duplicate HAUS definition and retired its incorrect binding
through the reviewed digest API. The generator preserves reviewed retirements.
The original native row/history remains; no source byte verdict or raw-link
provider claim was assigned. Stock TypInfo stays linked normally. The project
build and retirement-preservation regression passed.

### Stock TypInfo.SetStrProp at 9:3c4b

Stock Delphi 1 TypInfo.SetStrProp: complete 111-byte SDK body equals native raw bytes. Probe source calls the named public TypInfo routine, using
SysUtils.TMethod for the method pair; SDK bodies come from the unmodified
rebrew/delphi:1.0-win16 toolchain. Match at SDK SEG0:$0f76;
0 intra-body address words adjusted, no other masking. The full
111-byte extent, including inline float tables where present, was checked.
Removed the duplicate HAUS definition and retired its incorrect binding
through the reviewed digest API. The generator preserves reviewed retirements.
The original native row/history remains; no source byte verdict or raw-link
provider claim was assigned. Stock TypInfo stays linked normally. The project
build and retirement-preservation regression passed.

### Stock TypInfo.GetFloatProp at 9:3cba

Stock Delphi 1 TypInfo.GetFloatProp: complete 120-byte SDK body equals native after adjusting only evidenced intra-body code addresses. Probe source calls the named public TypInfo routine, using
SysUtils.TMethod for the method pair; SDK bodies come from the unmodified
rebrew/delphi:1.0-win16 toolchain. Match at SDK SEG0:$0fe5;
5 intra-body address words adjusted, no other masking. The full
120-byte extent, including inline float tables where present, was checked.
Removed the duplicate HAUS definition and retired its incorrect binding
through the reviewed digest API. The generator preserves reviewed retirements.
The original native row/history remains; no source byte verdict or raw-link
provider claim was assigned. Stock TypInfo stays linked normally. The project
build and retirement-preservation regression passed.

### Stock TypInfo.SetFloatProp at 9:3d32

Stock Delphi 1 TypInfo.SetFloatProp: complete 152-byte SDK body equals native after adjusting only evidenced intra-body code addresses. Probe source calls the named public TypInfo routine, using
SysUtils.TMethod for the method pair; SDK bodies come from the unmodified
rebrew/delphi:1.0-win16 toolchain. Match at SDK SEG0:$105d;
7 intra-body address words adjusted, no other masking. The full
152-byte extent, including inline float tables where present, was checked.
Removed the duplicate HAUS definition and retired its incorrect binding
through the reviewed digest API. The generator preserves reviewed retirements.
The original native row/history remains; no source byte verdict or raw-link
provider claim was assigned. Stock TypInfo stays linked normally. The project
build and retirement-preservation regression passed.

### Stock TypInfo.GetMethodProp at 9:3dca

Stock Delphi 1 TypInfo.GetMethodProp: complete 96-byte SDK body equals native raw bytes. Probe source calls the named public TypInfo routine, using
SysUtils.TMethod for the method pair; SDK bodies come from the unmodified
rebrew/delphi:1.0-win16 toolchain. Match at SDK SEG0:$10f5;
0 intra-body address words adjusted, no other masking. The full
96-byte extent, including inline float tables where present, was checked.
Removed the duplicate HAUS definition and retired its incorrect binding
through the reviewed digest API. The generator preserves reviewed retirements.
The original native row/history remains; no source byte verdict or raw-link
provider claim was assigned. Stock TypInfo stays linked normally. The project
build and retirement-preservation regression passed.

### Stock TypInfo.SetMethodProp at 9:3e2a

Stock Delphi 1 TypInfo.SetMethodProp: complete 102-byte SDK body equals native raw bytes. Probe source calls the named public TypInfo routine, using
SysUtils.TMethod for the method pair; SDK bodies come from the unmodified
rebrew/delphi:1.0-win16 toolchain. Match at SDK SEG0:$1155;
0 intra-body address words adjusted, no other masking. The full
102-byte extent, including inline float tables where present, was checked.
Removed the duplicate HAUS definition and retired its incorrect binding
through the reviewed digest API. The generator preserves reviewed retirements.
The original native row/history remains; no source byte verdict or raw-link
provider claim was assigned. Stock TypInfo stays linked normally. The project
build and retirement-preservation regression passed.

## 2026-11-12: television image buttons at 9:1939

Recovered regions 5/6 under the shared $6663 latch, the bitmap-to-image
BitBlt and refresh, and relative cursor anchoring followed by ClientHeight
$10. The media cleanup tests exactly 1; the latch clears unconditionally.
The source bitmap is MAP.ShutdownObjects[1] (logical $54bc); handles occupy
$665c/$665e inside the existing six-byte pad. The point view uses $6046.
No storage is allocated by these local views.

Typed call chains identify Graphics 28:56ac (complete 143-byte bitmap
canvas getter), 28:1f2e (45-byte canvas Handle), ExtCtrls 27:0e60
(247-byte image canvas getter) and Controls 29:22c6 (Refresh). USER ordinal
17 and GDI ordinal 34 identify GetCursorPos/BitBlt. The Graphics.TBitmap
qualification is necessary because WinTypes also exports TBitmap.

The isolated probe measured 92/92 instruction shapes, 274 bytes, five-byte
raw prefix and no exact occurrence. The project build and latch/cursor
regression passed. The primitive/library ABI evidence establishes this
caller's behavior; live display, linked placement and global values remain
unverified. Bounds read by 9:1599 still depend on the separate logical-data
owner correction; this change adds no copied initialized data.

## 2026-11-12: options text loader at 12:0ed0

Recovered Assign/Reset, all 26 ReadLn+Move pairs and Close. The filename
is the native code literal Optionen.txt, prefixed by the existing $4e74
path. Source uses the original destination offsets, including the nonsequential
$2393/$062b/$24a2 ordering, and copies exactly $ff bytes per line. No EOF
guard was invented. The var TRecP receiver retains four-byte cleanup; F is
a 256-byte Text record and the string/concat temporaries reproduce the $300
frame. I/O checking is disabled as in the native.

Typed fixups bind the primitives to System 33:0625 Assign (92 bytes),
06ac Reset through 0704 (91 bytes), 0a31 string read (40 bytes), 08ef line
end (35 bytes) and 070b Close (65 bytes). ReadStr returns six bytes and
borrows the live file pointer consumed by ReadLnEnd, explaining the native
five-push window without inventing a five-argument string reader. Each
complete entry body through RETF was reviewed directly.

The isolated probe measured 494/494 instruction shapes, 1,315 bytes,
17-byte raw prefix and no exact occurrence. The whole project build and
26-destination/copy-width regression passed. Operand placement and actual
file reading were not executed or claimed as verified.

## 2026-11-12: game load caller at 9:2a19

Recovered the by-value filename copy, untyped file Reset with record size
1, six-byte header read, all serializer calls in native order, and Close.
Every non-RTL callee's complete body was decoded into the local contract
receipt (53 distinct load/save entries, sizes 6..2,364 bytes). RETF cleanup
and BP+6/+a accesses distinguish four-byte file receivers from the four
eight-byte file-plus-object receivers. Crucially, the $0c6a edge is
THINTERG 0:0c6a, not the unrelated interior byte at System 33:0c6a.
The direct/chained segment-word records bind all callers without an
offset-only provider guess.

Existing foreign two-Word declarations are forwarded as Seg(F), Ofs(F).
The BAUFEN and overview four-Word APIs get the file pair followed by the
verified global receiver pair. Typed DATWIN/HAUS/overview APIs retain var
file/record references. GELD's first file formal is currently declared as
a record, so a documented pointer view preserves its native address ABI
until that unit's owner repairs the declaration. No pointed-to records are
allocated and no serializer internals were changed. Many callees remain
scaffolds; this reconstructs the orchestration, not end-to-end load behavior.

The isolated probe emits 409 bytes/156 instructions versus native 405/158:
66 positional agreements, shape F1 .83, a 40-byte raw prefix and no exact
occurrence. The two foreign four-Word receiver forwards add four bytes and
remove two instructions; explicit Seg/Ofs forwarding also changes register
and push scheduling. The project build and header/serializer-order regression
passed. Delphi 1 requires unqualified type identifiers after ^; imported
record types are used without allocating duplicate storage. Actual game-file
execution, raw call operands and linked placement remain unverified.

## 2026-11-12: game save caller at 9:2bae

Recovered Rewrite(F,1), the six-byte logical $004e header, ordered
serializer calls, Close/Reset/Seek(FileSize(F)), the appended serializer
group and final Close. The by-value filename and file record reproduce
the native $180 frame. No truncation, reopen, append or finalization step
was removed. FileSize/Seek are the actual System 33:1fa4/0d1f targets;
the first serializer is THINTERG 0:032e, not an RTL offset-only alias.
The same complete callee/ABI review and existing foreign declaration
bridges described for 9:2a19 apply. The six header bytes are a view into
DataVal.Data0000_004E, not copied initialized data.

The probe emits 454 bytes/176 instructions against native 452/177:
68 positional agreements, shape F1 .87, 40-byte raw prefix and no exact
occurrence. The foreign BAUFEN four-Word forwarding adds two bytes and
removes one instruction; explicit Seg/Ofs bridges change register/push
scheduling. The whole build and header/reopen/append regression passed.
Serializer scaffolds and foreign file-formal type repairs remain outside
this change; no complete save-file behavior or linked equality was claimed.

The optional REA second view was unavailable: direct NE open is rejected
as unsupported. A scratch DOS COM view keeping original CS offsets above
$100 was accepted as a format, but the configured Ghidra installation lacks
its application properties and native decompiler. No provider session
opened, no tool configuration was changed and no decompiler output was
used as evidence. Native project decoding remains authoritative.

## 2026-11-12: television keyboard at 9:26f6

Recovered Escape/Space close, left/right bounded selection, Enter coordinate
toggle and Alt-F4 with Key := $ff. Only the empty shift set or [ssShift]
enter the main key dispatch; exactly [ssAlt] enables F4. Record coordinates
remain at $114/$116 and $118/$11a in the $11c-stride, 26-entry queue.
All media-stop calls precede their action, and sound ordinal 9 is retained.
The complete DATWIN 4:0787 body (85 bytes, RETF 8) confirms coordinate words
and the four-byte main receiver.

The four native calls to 9:26b7 each push BP, establishing a nested static
link rather than an arbitrary Word argument. Moved that existing body into
the callback as near StopTV, with explicit F-/F+ directives. Its complete
63-byte/19-instruction probe matches all instruction shapes and RET 2, with
a five-byte raw prefix; it never reads the link. Rebound the helper through
the locked, digest-checked source-binding API and taught metadata generation
its nested source name. The previous free Word-formal stand-in is removed.
The private renderer's definition now includes its already-declared Word
parameter; its body is still a scaffold.

The callback probe emits 377 bytes/112 instructions versus native 373/114:
71 positional agreements, shape F1 .96, 16-byte raw prefix and no exact
occurrence. DATWIN's existing four-Word declaration forces two memory-pair
receiver forwards in place of LES/push ES/push DI, adding four bytes and
removing two instructions. The project build and key/static-link/conditional
stop regressions passed. The native row retains its historical source claim
and earns no byte verdict. Rendering and the foreign main callback remain
dependencies; no live keyboard or window behavior was exercised.

Rizin's installed rz-ghidra plugin provides a usable second control-flow
view despite REA's unavailable provider. The scratch input is native segment
9 starting at $100, mapped at $100 using `rizin -n -a x86 -b 16 -m 0x100`.
`af @ 0x3c5; pdgo @ 0x3c5` selects x86:LE:16:Real Mode. This keeps CS offsets
aligned; DS data and far-selector chains are not mapped, and the decompiler
warns that argument storage is inaccurate. Those guesses are not operand
evidence. Native project bytes/fixups continue to determine all call identities.

## 2026-11-12: queue template formatting at 9:03c5

Recovered the near string-returning function, post-tested '*' termination,
three text planes, nine name rows and the '&', '}' and '$' substitutions.
The template code is divided/modulo 3 with signed 16-bit operations; each
plane is $5a00 bytes (90 rows of 256). The queue is 26 records of $11c.
The native THINTERG file transfers establish the $0902 name span as $900
bytes, nine shortstrings. Its local view spans DataVal's existing contiguous
fragments; it adds no initialized contents or storage. The $7352 cell is
a shortstring pointer, with the byte length read by the RTL append routine.
The opaque 16-byte local view preserves the otherwise-unused byte/word
initializations without naming unproved original local types.

A rejecting control matters here: substituting SysUtils.IntToStr measured
342/342 instruction shapes and 949 bytes, but it is behaviorally wrong.
The complete typed fixup chain binds both numeric calls (9:05ae/05fa) to
GFX 6:11a0, not SysUtils. Its complete 570-byte body applies additional
conversion/formatting using logical $7346/$7348 and returns a string through
BP+$0a, reading LongInt BP+6/+8 and returning four bytes. The old GFX
declaration exposes only two Words and no result. That unit is outside this
lane. A local far function variable and Pointer alias bind @GFX.Proc6_11A0
with the evidenced LongInt-to-string ABI; no stand-in callee or copied
formatter body was introduced. Delphi 1 rejects direct procedural casts.
The comment identifies the owner-side declaration repair needed to remove
this compatibility view. GFX's source callee remains a scaffold.

The selected probe emits 961 bytes/346 instructions versus native 949/342:
31 positional agreements, shape F1 .99, one-byte raw prefix and no exact
occurrence. Its extra four-byte procedure variable and indirect calls change
the frame/temporaries and add 12 code bytes. This selected measurement is
distinct from the rejected shape-perfect IntToStr control. The whole build
and native-callee/marker-consumption regression passed. The native near
RET 2 and hidden string-result ABI are preserved. DataVal initialized values,
the foreign formatter body, live formatting and raw-linked placement remain
unverified. The raw 33:16e9 char-to-shortstring helper was also checked through
RETF 2; it writes length 1 followed by the input Char.

## 2026-11-13: queue entry rendering at 9:087f

Recovered background restore, TBitmap creation/file load, the 125-square
photo blit, Free, optional marker blit, both text calls and final refresh.
The photo global remains dangling after Free as in the reference. The media
name rows have stride $27: string[25] at zero and string[12] at $1a; the
native $db6 allocation proves 90 rows. Queue records retain their $11c
stride and the $14 string field. Marker coordinates at logical $1a5a/$1a5c
are views within the existing DataVal block; no values were extracted into
source. TBitmap identity comes from the code-segment VMT proof above.

Both draw calls bind to GFX 6:23d3. Its complete 1,413-byte body copies the
input string and returns 20 argument bytes, agreeing with the existing
Pointer/Word/Integer/Byte/Word/string declaration. The second call uses the
recovered string-returning 9:03c5. Standard bitmap/image/canvas primitives
reuse the previously reviewed complete SDK bodies.

The probe measured 161/161 instruction shapes, 454 bytes, six-byte raw
prefix and no exact occurrence. The whole build and bitmap-lifetime/text
regression passed. The probe substitutes ABI-compatible empty text helpers;
linked callee/global operands, decoded initialized data and live rendering
remain unverified. No game byte verdict was assigned.

## 2026-11-13: television title release at 9:1a4b

Recovered the region-5 close arm, region-6 client-height restoration,
title-background blit, text draw, refresh, optional queue redraw and final
latch := 1. Close requires the original zero latch and armed region 5.
The draw width remains logical $1a86 minus $1a82 without an added pixel.
The title at $6634 is viewed as string[30], consistent with the native
$1f allocation and string argument ABI; no new backing storage is created.
Existing bitmap/image/canvas and GFX 6:23d3 contracts are reused.

The isolated probe measured 82/82 instruction shapes, 238 bytes, 12-byte
raw prefix and no exact occurrence. The full project build and close-gate/
width/latch regression passed. Initialized bounds, live redraws and raw
callee/global placement were not verified.

## 2026-11-13: television button press at 9:15e6

Recovered media cleanup, marker/destination handles and the four independent
hit checks in native order 2,3,1,4. The three sprite copies use source columns
$24/$48/$6c, 32-square extents and the corresponding logical bounds rows.
Region 1 refreshes without a sprite copy. Every accepted hit plays sound 8;
the close flag clears before testing and the input latch clears afterward.
The checks remain independent rather than changing overlap behavior with
else-if. Existing SDK/callee identities and the seven-row bounds view are
reused without new storage or decoded constants.

The probe measured 139/139 instruction shapes, 430 bytes, five-byte raw
prefix and no exact occurrence. The project build and region/sprite/latch
regression passed. No initialized-data, linked-operand or live mouse
behavior claim is made.

## 2026-11-13: television button release at 9:1794

Recovered independent armed-region checks 2,3,1,4 under the zero latch,
signed selection clamps, mode := 3, coordinate toggling and five sound-$0a
calls. The final latch sets to 1 before the close test; the subsequent
zero-close-flag redraw remains a separate recheck after the close call.
The two coordinate pairs are read at $114/$116 and $118/$11a exactly as
in the keyboard handler, using the existing DATWIN call ABI.

The probe emits 425 bytes/124 instructions against native 421/126:
73 positional agreements, shape F1 .96, 12-byte raw prefix and no exact
occurrence. The two foreign four-Word receiver forwards account for the
four-byte/two-instruction difference. Project build and signed-bound/
coordinate/latch regression passed. Actual mouse interaction and raw
linked operands remain unverified.

## 2026-11-13: template formatter local frame correction

The verified GFX string-function ABI pointer now aliases the first four
unused bytes of the formatter's existing 16-byte scratch record. Native
reads never use those bytes. This restores the native $312 frame without
allocating another local. The probe remains 961 bytes/346 instructions
against native 949/342, shape F1 .99; its raw prefix improves to 32 bytes.
There is no exact occurrence. Project build and formatter regression pass.
The remaining gap is the local indirect ABI bridge to the foreign owner.

## 2026-11-13: queue window opening at 9:12e9

Recovered the busy-window gate, saved placement, bitmap handles, title draw,
show/sound/tick sequence and category-$15 footprint animation. GFX 6:154c
reads Y then X and writes the two-word coordinate; THINTERG 0:3dc9 returns
the tile kind. The existing 16-byte GFX selection row supplies signed width
at +6 and signed height at +8 (the current owner exposes the latter as two
bytes, so this procedure uses a word view without allocating storage).
Native callees' own bodies establish those contracts and cleanup sizes.

The probe measures 699 bytes/236 instructions against native 688/233,
shape F1 .99, six-byte raw prefix and no exact occurrence. Split coordinate
formals, the height view and foreign receiver forwarding retain a measured
gap. Full project build, NE comparison and footprint/gate regression pass.
Initialized bounds, placement of linked operands and live UI remain unverified.

## 2026-11-13: television video startup at 9:01bd

Recovered the visible-only path, saved main timer and enabled flags, focus
transfers, message pumping, panel sizing and MediaPlayer1 open/play. The
by-value filename and the two saved Boolean locals reproduce the $202
frame. Callees' bodies confirm timer Enabled, control Enabled and the
ProcessMessages loop. The existing $74ca root remains an application view;
its upstream provider has not been proved and no replacement root is added.

The isolated probe is 402 bytes/135 instructions with 135/135 instruction
shapes, a 29-byte raw prefix and no exact occurrence. Full project build,
NE comparison and state-restoration/order regression pass. Initialized
paths, linked root placement and live media execution remain unverified.

## 2026-11-13: television media timer at 9:1b3e

Recovered the pending-event gate, signed elapsed-time thresholds (3000 and
6000 ms), sound start flags, nine native sprite-copy sites, random frames
and video completion/close paths. The name allocation has 90 rows of 39
bytes: three string[12] fields at +0, +$d and +$1a. The first sound test uses
+$1a; both video tests and startup calls use +$d. Each compares the native
CS short-string literal 'kein'. The SDK status getters at 25:2fd7 and
25:2ea9 request MCI status items 2 (Position) and 1 (Length), respectively.
Sound 20:24bc ignores its two formal Words but cleans four bytes; forwarding
the original $633a/$6338 words preserves that ABI without inventing meanings.

The isolated probe measures 1107 bytes/381 instructions with all 381 shapes
agreeing, five-byte raw prefix and no exact occurrence. Full project build,
NE comparison and deadline/field/completion regressions pass. Live playback,
initialized data and raw linked operand identity remain unverified.

## 2026-11-13: queue insertion and category dispatch at 9:0a54

Recovered 26-slot search, full-queue field shifts, the original 255-byte
text copy, timestamps, signed intermediate variant arithmetic and five
category branches. Only categories 0..3 use their four enable bytes and
conditionally recenter the main view; category 4 bypasses both gates.
The 90-row name table uses three string[12] fields; sound is at +$1a and
the native sentinel is 'kein'. Three string[144] prefixes at $5304 lie
within existing MAP.TileAnchorA (628 + 435 + 1 = 1064 bytes).

GFX 6:0148's own 283-byte body establishes one pointer input, a hidden
string result at bp+$a and retf4. A local function view aliases dead search
slots after the search; the native $106 frame is preserved. The foreign
GFX prototype remains unchanged. The public 20-byte argument contract
previously verified against 46 callers is retained. DATWIN's existing
four-Word receiver ABI is forwarded in native push order.

The retained probe measures 2215 bytes/661 instructions against native
2197/667, shape F1 .98, six-byte raw prefix and no exact occurrence. The
indirect GFX bridge and foreign receiver forwarding retain a measured gap.
Project build, NE comparison and shift/category regressions pass. The
canonical DataVal.G199E view is reused, but its generator currently reads
a source-shifted encoded-data slice ($18d0); logical $199e values must be
revalidated after the separate DGROUP/data-owner repair. No initialized
table, raw linked operand or live-event behavior claim is made.

## 2026-11-13: options state and drawing at 12:0789

Recovered all state writes, seven selected-track comparisons, four signed
LongInt slider ranges/values, bitmap draw and 45 embedded draw dispatches
in native order. The receiver is a var TRecP at bp+6 with retf4. A packed
local view aliases the existing receiver; it allocates no second instance.
The $7342 root lies 252 bytes into the existing 260-byte MAP.TileAnchorB.
Its callee is HIGHSCOR 8:3ead, whose own body tests +$24 before hiding it.
Other direct callees' own bodies establish main-timer disable, image canvas
Draw and TForm.Show; the existing 12:14f1 initializer is retained.

A bounded scratch expansion of iterated DGROUP, cross-checked against the
constructor literals in 12:14f1 and selector relocation chains, resolves
all 45 VMT slot+$c entries to 24:00ba. Its complete 42-byte body reads a
receiver at bp+6 and the image pointer at bp+$a, dispatches slot+$14 and
cleans eight bytes. This verifies the existing OPTION TDispatch.Slot2
contract without relying on raw encoded DGROUP offsets or modifying the
shared loader. The different VMTs and their initialization remain owned
by the existing initializer/data reconstruction.

The isolated probe is 1776 bytes/525 instructions with 525/525 shapes,
six-byte raw prefix and no exact occurrence. Full project build, NE
comparison and native draw-order/state regression pass. Runtime dispatch
initialization, live options interaction and raw linked operands remain
unverified; the existing incomplete initializer is a separate limitation.

## 2026-11-13: full-build correction for recovered procedures

The earlier entries for 9:01bd, 1b3e, 0a54 and 12:0789 incorrectly
reported full project build success. Their isolated probes and focused
source regressions passed, but the shell sequence continued after DCC
failed. The full-build receipts are corrected here: first HAUS lacked
SEG24 in implementation uses for the existing application root; then four
qualified queue calls exceeded Delphi 1's 126-character source-line limit;
finally Delphi 1 rejected ^HIGHSCOR.TObj8 without an intermediate type alias.

HAUS now imports the existing owner. The calls are wrapped and the options
object alias is declared before its pointer type. No storage or procedure
behavior changes. The combined fail-fast rerun in
.scratch/build-compile-final.log successfully builds bin/main/HOLIDAY.EXE
and performs the NE comparison (images still differ, expected exit 1).
Video restoration, queue shift/gates and native options draw-order tests
all pass on this successful build. The prior isolated measurements remain
shape results, not raw linked byte identity.

## 2026-11-13: map writer 9:2d72 blocked by absent data owner

**Claim and confidence:** the callable contracts are resolved; the remaining
blocker is two complete initialized blocks missing from this checkout's
DATAVAL owner. Native extent is 9:$2d72..$2df3 (129 bytes), reference
SHA-256 dfdfe07f7cc34cc1717c1a1419f2ab773a13d074e8bbcb0d33659c3e6575dd07.
Source remains the empty Proc9_2D72 in tools/gen_tree.py/src/main/HAUS.PAS
at 98935f3; no body or byte-match verdict is claimed. Delphi profile is
the pinned delphi-1.0 Win16 Docker compiler and project switches.

**Evidence:** cached `tools/show_body.py 9:0x2d72` identifies AssignFile
(System 33:$b88, retf8), Rewrite with record size 1 (33:$bd5, retf6),
two BlockWrite calls (33:$cbe, retf14), THINTERG 0:$0243 (retf4) and
CloseFile (33:$c4d, retf4). Complete runtime byte ranges and the complete
235-byte THINTERG callee were read; THINTERG writes the nine map planes
and final scalar through the same file receiver. The two direct BlockWrite
buffers are logical DS:$2fd6 and $30d6, each exactly $100 bytes, with null
result pointers. The native filename is copied by value into a 256-byte
local and the untyped file occupies 128 bytes (frame $180).

**Interpretation:** these are bounded byte blocks, not unknown callee
signatures. Current gen_data/DATAVAL stops at the 11,641 encoded bytes
($2d79), while the separately expanded logical DGROUP is 19,074 bytes.
Both 256-byte ranges are outside every emitted DATAVAL piece; MAP's
declarations do not own them. Raw encoded offset reads cannot establish
these blocks. Adding a root, copying extracted initializers or changing
another lane's loader/data unit would not establish the existing owner.
Scratch receipts: .scratch/9-2d72-native.asm, remaining-contracts.log,
map-file-runtime.asm and g08-logical-data.bin. This is an uncompiled
blocked body, not a measured mismatch.

**Next action:** integrate the separately owned logical-DGROUP/data emission
repair, verify that the owning unit exports both complete 256-byte ranges,
then implement Assign/Rewrite/BlockWrite/THINTERG/BlockWrite/Close with the
native I/O checking setting and measure the complete 129-byte procedure.

## 2026-11-13: track selector 12:02b7 blocked by absent name table

**Claim and confidence:** native extent 12:$02b7..$044f (408 bytes), same
reference SHA-256 as the map-writer receipt. Source remains the empty
Proc12_02B7(N: Word; var Flag: Byte) in tools/gen_tree.py/src/main/OPTION.PAS
at 98935f3; the near ret6 prototype and seven wrappers are already verified.
Compiler remains the pinned Delphi 1 Win16 profile. No body match is claimed.

**Evidence:** cached `tools/show_body.py 12:0x02b7` and the complete own
bodies of SEG24 24:$06fe (39 bytes, retf8) and MPlayer 25:$1ee2, $28b5,
$1b18, $1810, $1c10 establish deselection and media contracts. The first
three media calls issue MCI_STOP ($808), MCI_SEEK ($80d, start flag $100)
and MCI_CLOSE ($804), respectively; all take one receiver and retf4.
The native builds FileName from logical $4f06 plus a string at
$31d6 + (N - 1) * 13, then opens/plays when logical $5b is nonzero.
The selector's seven native callers pass N=1..7. The enabled bytes
$6ef2..$6ef8 and selected Word $6efa are already bound to MAP.Pad1751.
When disabled it writes zero to the caller's flag; that path is resolved.
Receipts: .scratch/12-2b7-native.asm and remaining-callee-bodies.json.

**Interpretation:** the seven string[12] rows occupy exactly 91 bytes at
logical $31d6..$3231. This lies outside the current encoded-data DATAVAL
extent $2d79 and has no existing MAP allocation. A fabricated filename
list or absolute address in the rebuilt DS would conceal the missing owner.
The control and player signatures are not blockers. The logical-DGROUP
loader/data repair is separately owned; no out-of-lane unit is modified.

**Next action:** after that repair, verify/export the complete 91-byte
initialized table from its owner, implement the seven deselections and
stop/seek/close/filename/open/play path, then compare this complete near
procedure with its native 408 bytes. No executable candidate was retained.

## 2026-11-13: renderer media-name field bounds

Corrected 9:087f's local name-row view to three string[12] fields (Image,
Video, Sound), matching the initializer's three 12-byte copies at offsets
0, $d and $1a. The earlier string[25] Image view preserved the 39-byte
stride and valid native values but overstated the first field's extent.
The corrected probe retains 454 bytes/161 instructions, 161/161 shapes,
six-byte raw prefix and no exact occurrence. Full project build, NE
comparison and renderer lifetime/order regression pass. No new storage
or raw operand identity claim is made.
