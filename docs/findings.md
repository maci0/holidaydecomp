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
with the edit removed: menu keyboard, two key/hide subcases, close handler
and three volume/activation subcases. Baseline receipts are local
`.scratch/baseline-native-build.log` and `.scratch/baseline-native-tests.log`;
these failures must not be described as passing or caused by this callback.
The library scanner has no loaded signatures in this checkout; that is
inconclusive attribution evidence.
