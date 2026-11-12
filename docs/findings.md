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

## 2026-11-12 - segment 24 rectangle flag setter

**Reproduced:** `24:0x004d`, complete 15-byte extent, writes byte 1 at record
+8 and returns far with four argument bytes. `Proc24_004D(var R:
TRectState24)` preserves that ABI; no existing source callers required edits.
Reference SHA-256: `dfdfe07f7cc34cc1717c1a1419f2ab773a13d074e8bbcb0d33659c3e6575dd07`.
Generator and snapshot: `tools/gen_tree.py`, `src/main/SEG24.PAS`.

`uv run --frozen python tools/byte_match.py --target 24:0x004d --source
.scratch/flag004D.pas --tag g04-004d --call 'Run(R);'` measured all 15 bytes
identical, six instructions, one occurrence in the Forms probe with `-$S-`.
The probe declares a nine-byte packed rectangle and a global R. No operands
were masked. This establishes isolated emission, not linkage or a stored EXACT
verdict. `tools/regen_build_compare.py` builds successfully and reports whole
image differences. Fifteen patch-generator tests pass. Next: recover the clear
setter and the two record predicates.

Kuna was tested once using `kuna disassemble original/holiday.exe 0x18004d
--count 8`; it rejects this NE file as an unrecognized object format. Continue
with the project's NE loader/disassembler. `rebrew library scan-signatures
--va 0x18004d --json` cannot run because no signatures are installed; library
attribution remains unestablished by that check.

### Rectangle flag clear, 24:0x005c

**Reproduced:** the complete 15-byte twin of 004d writes zero to +8.
`Proc24_005C(var R: TRectState24)` keeps the four-byte argument and far return.
Same reference and compiler as the setter above. Command: `uv run --frozen
python tools/byte_match.py --target 24:0x005c --source .scratch/flag005C.pas
--tag g04-005c --call 'Run(R);'`. All 15 bytes agree, six instructions,
Forms probe, `-$S-`, no masked operands. Whole-program build succeeds; image
still differs. Fifteen patch-generator tests pass. No source callers use the
old two-word declaration. Isolated equality does not prove emitted linkage.

### Signed record predicate, 24:0x03cc

**Reproduced:** complete extent 27 bytes / ten instructions; compare signed word
+0x1f against 1 with `jle`, Boolean result in the frame byte, far return 4.
The existing Pointer declaration and KOMPASS callers remain compatible.
`PRecord24(A0)^.Field1F > 1` preserves signedness and field width.
Same reference hash as the setter. `uv run --frozen python tools/byte_match.py
--target 24:0x03cc --source .scratch/pred03CC.pas --tag g04-03cc --call
'Run(nil);'` measured 27/27 raw bytes with `-$S-`; no operands masked.
Whole build succeeds; fifteen patch-generator tests pass. The initial probe
exceeded Delphi's source line limit; splitting declarations fixed compilation.
Next: the three-field span predicate at 03e7.

The unchanged baseline (`af155c0` SEG24 snapshot in an otherwise identical
source copy, rebuilt with `rebrew build delphi ... --dcc-args='-$S-'`) reproduces
seven native subtest failures: menu keyboard binding, Kompass key handler,
Fernseher hide handler, flag refresh 2ade/2af5, volume/activation 2453/254f.
The full 130-test run after 004d has those same seven failures plus the expected
status-freshness failure, and one skip. No additional native failure appeared.

### Signed span predicate, 24:0x03e7

**Candidate, measured:** `(Field1D - Field15) >= Field1F` uses signed 16-bit
fields at +1d, +15 and +1f. The existing Pointer ABI and KOMPASS callers remain
unchanged. Ordinary pointer casts emit two redundant LES instructions: a 40-byte
candidate versus 34 native bytes (byte_match shape F1 0.92, not equality).
The `with PRecord24(A0)^ do` spelling retains the native single LES and all
subsequent instructions. Its only byte difference is ENTER's allocation:
`enter 6,0` instead of `enter 2,0`.

Probe command: `uv run --frozen python tools/byte_match.py --target 24:0x03e7
--source .scratch/pred03E7-with.pas --tag g04-03e7-with --call 'Run(nil);'`.
Its prologue-anchored search selected an unrelated Forms routine, so its best
window is not evidence for this candidate. Independently decoded the complete
minimal-probe procedure at zero-based segment 0:0020, size 34, and compared it
to reference segment 24:03e7, size 34 through `decompile.Image/Segment.at`:
exactly one difference, byte 1, native 2 versus compiled 6; 33/34 raw bytes
agree without masking. Probe SHA-256:
`26a2d0de7ffc2ef6f592fed875687b8dfec8008a711b85dbea5f432564b9dc41`.
Same reference hash as above. Receipt/assertion: `.scratch/with-bound.txt`.
The extra unused stack reservation does not change the signed comparison or
far cleanup. Next action: establish a source spelling with the same Pointer
ABI and two-byte frame, keeping callers and field widths intact. No exact or
relocation verdict is claimed.
