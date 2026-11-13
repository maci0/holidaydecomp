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

## 2026-11-12 - G04 initial stub worklist

**Observation:** reviewed native extents for the 90 initially empty bindings in AUKTION/SEG24. Nine are genuine no-op bodies (listed below); four simple bodies were recovered above. The remaining 77 entries below are routine analysis work, not accepted blockers. Their initial blocker classification was rejected on review; a true blocker requires examining the callee itself and identifying the specific unresolved signature fact. No speculative calls or replacement dispatch objects were added. Extents come from the configured native discovery through `decompile.discover`/`procedure_body`; local review receipt: `.scratch/lane.json`. Same reference SHA-256 as the setter. The table records the initial worklist only; later entries supersede it as procedures are recovered.

The nine existing no-ops are `5:0x3e3a`, `5:0x3e41`, `24:0x00b3`, `24:0x0116`, `24:0x0552`, `24:0x0725`, `24:0x191b`, `24:0x1922`, `24:0x1929`. They contain only frame entry/exit and far cleanup (8 bytes for 0116, 4 for the others). 3e41 has six physical bytes and a zero-filled instruction tail. No additional behavior belongs in those bodies; their empty source is retained. No new per-function verdict is assigned.

For indirect-dispatch rows, the existing object model inserts an implicit Self argument; the native code pushes only the explicit arguments, loads a near table pointer from record +9, then calls its slot. The next action is to establish the table entry type and complete receiver extent without that extra argument. For direct-call rows, resolve the indicated call using NE fixups and bind its actual Pascal signature/provider before emitting it; the on-disk selector is a relocation-chain artifact, not provider identity. A known field offset alone does not establish allocation ownership.

| Native identity | Bytes | Initial analysis question |
| Native identity | Bytes | Concrete blocker and next evidence |
| --- | ---: | --- |
| `5:0x01d4` | 77 | resolve `lcall 0x638, 0x1517`. Confirm callee signature and operand ownership. |
| `5:0x0221` | 597 | Bind DS storage 0x6590, 0x6594, 0x6544; resolve `lcall 0x238, 0x56ac` and 21 other call sites. Confirm callee signature and operand ownership. |
| `5:0x0476` | 299 | Bind DS storage 0x6544, 0x6532, 0x6574; resolve `lcall 0x5e1, 0x123d` and 18 other call sites. Confirm callee signature and operand ownership. |
| `5:0x05a3` | 777 | Bind DS storage 0x6544, 0x657c, 0x658c; resolve `lcall 0x5ce, 0x56ac` and 27 other call sites. Confirm callee signature and operand ownership. |
| `5:0x08ac` | 59 | Bind DS storage 0x654a, 0x654c, 0x659c; resolve `lcall 0xfb4, 0x123d`. Confirm callee signature and operand ownership. |
| `5:0x08e7` | 923 | Bind DS storage 0x654a, 0x654c, 0x6548; resolve `lcall 0xb39, 0x1e7` and 32 other call sites. Confirm callee signature and operand ownership. |
| `5:0x0c82` | 348 | Bind DS storage 0x6554, 0x6552, 0x6558; resolve `lcall 0xcc8, 0xf19` and 10 other call sites. Confirm callee signature and operand ownership. |
| `5:0x0dde` | 2065 | Explicit-argument dispatch ABI: `lcall es:[di + 0x30]`. Resolve near table entry and receiver layout. |
| `5:0x15ef` | 798 | Bind DS storage 0x6544, 0x6596, 0x65a0; resolve `lcall 0x1690, 0x123d` and 33 other call sites. Confirm callee signature and operand ownership. |
| `5:0x190d` | 51 | Bind DS storage 0x6544; resolve `lcall 0x195a, 0x123d` and 1 other call sites. Confirm callee signature and operand ownership. |
| `5:0x1940` | 49 | Bind DS storage 0x662d, 0x6544, 0x656e; resolve `lcall 0x1a4e, 0x123d`. Confirm callee signature and operand ownership. |
| `5:0x1973` | 516 | Bind DS storage 0x65ae, 0x65a2, 0x65a4; resolve `lcall 0x1ab2, 0x1d8c` and 17 other call sites. Confirm callee signature and operand ownership. |
| `5:0x1b77` | 214 | Bind DS storage 0x6599, 0x54bc, 0x658e; resolve `lcall 0x1ba2, 0x56ac` and 7 other call sites. Confirm callee signature and operand ownership. |
| `5:0x1c4d` | 134 | Bind DS storage 0x6599, 0x54fc, 0x6544; resolve `lcall 0, 0x2e3d` and 6 other call sites. Confirm callee signature and operand ownership. |
| `5:0x1ce0` | 308 | Explicit-argument dispatch ABI: `lcall es:[di + 0x30]`. Resolve near table entry and receiver layout. |
| `5:0x1e23` | 995 | Explicit-argument dispatch ABI: `lcall es:[di + 0x30]`. Resolve near table entry and receiver layout. |
| `5:0x2208` | 565 | Bind DS storage 0x63, 0x65ae, 0x6599; resolve `lcall 0x2255, 0x56ac` and 19 other call sites. Confirm callee signature and operand ownership. |
| `5:0x2449` | 168 | Bind DS storage 0x65b0, 0x65b2, 0x65b8; resolve `lcall 0x2470, 0x182` and 8 other call sites. Confirm callee signature and operand ownership. |
| `5:0x24f1` | 21 | Bind DS storage 0x65b2, 0x65b0; resolve `lcall 0x251c, 0x19c`. Confirm callee signature and operand ownership. |
| `5:0x2506` | 238 | resolve `lcall 0x2531, 0xcb7` and 10 other call sites. Confirm callee signature and operand ownership. |
| `5:0x25f4` | 238 | resolve `lcall 0x261f, 0xcbe` and 10 other call sites. Confirm callee signature and operand ownership. |
| `5:0x26e4` | 540 | Bind DS storage 0x63, 0x65ae, 0x657c; resolve `lcall 0x28f7, 0x476` and 20 other call sites. Confirm callee signature and operand ownership. |
| `5:0x2ad7` | 77 | resolve `lcall 0x2b99, 0x1517`. Confirm callee signature and operand ownership. |
| `5:0x2b24` | 123 | resolve `lcall 0x2c12, 0x23d3`. Confirm callee signature and operand ownership. |
| `5:0x2b9f` | 121 | resolve `lcall 0x2f04, 0x23d3`. Confirm callee signature and operand ownership. |
| `5:0x2c18` | 74 | Bind DS storage 0x735a, 0x735e; resolve `lcall 0x2c42, 0x33d0` and 2 other call sites. Confirm callee signature and operand ownership. |
| `5:0x2c62` | 261 | Bind DS storage 0x54bc, 0x65cc, 0x735a; resolve `lcall 0x3375, 0xe60` and 8 other call sites. Confirm callee signature and operand ownership. |
| `5:0x2d67` | 357 | Bind DS storage 0x65d0, 0x6046, 0x65c0; resolve `lcall 0x2dcf, 0x2c62` and 13 other call sites. Confirm callee signature and operand ownership. |
| `5:0x2ecc` | 130 | Bind DS storage 0x65d0, 0x54fc, 0x6042; resolve `lcall 0, 0xffff` and 6 other call sites. Confirm callee signature and operand ownership. |
| `5:0x2f4e` | 297 | Bind DS storage 0x65d0, 0x65c0, 0x6056; resolve `lcall 0x2fc5, 0x2c18` and 16 other call sites. Confirm callee signature and operand ownership. |
| `5:0x3079` | 855 | Explicit-argument dispatch ABI: `lcall es:[di + 0x30]`. Resolve near table entry and receiver layout. |
| `5:0x33d0` | 188 | Bind DS storage 0x65c4; resolve `lcall 0x33e8, 0x56ac` and 4 other call sites. Confirm callee signature and operand ownership. |
| `5:0x34a2` | 332 | Explicit-argument dispatch ABI: `lcall es:[di + 0x30]`. Resolve near table entry and receiver layout. |
| `5:0x35ee` | 36 | Bind DS storage 0x65c4, 0x65cc; resolve `lcall 0x3a17, 0x30b6` and 2 other call sites. Confirm callee signature and operand ownership. |
| `5:0x361f` | 729 | Bind DS storage 0x7356, 0x7358, 0x735a; resolve `lcall 0x3638, 0x182` and 38 other call sites. Confirm callee signature and operand ownership. |
| `5:0x38f8` | 84 | Bind DS storage 0x7358, 0x7356, 0x735c; resolve `lcall 0x3919, 0x19c` and 4 other call sites. Confirm callee signature and operand ownership. |
| `5:0x394c` | 284 | Bind DS storage 0x65c0, 0x6056, 0x65ba; resolve `lcall 0x3a2d, 0x56ce` and 13 other call sites. Confirm callee signature and operand ownership. |
| `5:0x3a68` | 276 | Bind DS storage 0x7c, 0x6fd6, 0x6f04; resolve `lcall 0x3b88, 0x3dad` and 11 other call sites. Confirm callee signature and operand ownership. |
| `5:0x3b7c` | 276 | Bind DS storage 0x7c, 0x6fd6, 0x6f04; resolve `lcall 0x3c9c, 0x3dad` and 11 other call sites. Confirm callee signature and operand ownership. |
| `5:0x3c90` | 33 | resolve `lcall 0x3cbd, 0x3d8d` and 1 other call sites; near ret 2 requires a byte-valued formal; current declaration has none. Confirm callee signature and operand ownership. |
| `5:0x3cb1` | 116 | Bind DS storage 0x6058, 0x64bc, 0x64ba; resolve `lcall 0x3d99, 0x3d8d` and 5 other call sites. Confirm callee signature and operand ownership. |
| `5:0x3d93` | 61 | Bind DS storage 0x65ba, 0x605c, 0x605a; resolve `lcall 0xffff, 0x39b3` and 1 other call sites. Confirm callee signature and operand ownership. |
| `5:0x3dd0` | 106 | CS jump table at 3db0, selector DS:6056 minus 6. Recover all 16 case slots and fix near callee argument types (3c90 consumes two bytes despite its no-argument declaration). |
| `24:0x0002` | 60 | Hidden constructor/destructor ABI (`lcall 0x47, 0x468`). Recover object allocation size, VMT and hidden arguments. |
| `24:0x003e` | 15 | Hidden constructor/destructor ABI (`lcall 0x18a, 0x4b2`). Recover object allocation size, VMT and hidden arguments. |
| `24:0x00ba` | 42 | Explicit-argument dispatch ABI: `lcall [di + 0x14]`. Resolve near table entry and receiver layout. |
| `24:0x00e4` | 50 | Explicit-argument dispatch ABI: `lcall [di + 0x18]`. Resolve near table entry and receiver layout. |
| `24:0x011d` | 100 | resolve `lcall 0x1e8, 0xe60` and 4 other call sites. Confirm callee signature and operand ownership. |
| `24:0x0181` | 91 | Hidden constructor/destructor ABI (`lcall 0x279, 0x468`). Recover object allocation size, VMT and hidden arguments. |
| `24:0x01dc` | 198 | resolve `lcall 0x4f9, 0xe60` and 9 other call sites. Confirm callee signature and operand ownership. |
| `24:0x02a2` | 116 | Hidden constructor/destructor ABI (`lcall 0x2f7, 0x468`). Recover object allocation size, VMT and hidden arguments. |
| `24:0x0316` | 135 | Hidden constructor/destructor ABI (`lcall 0x344, 0x468`). Recover object allocation size, VMT and hidden arguments. |
| `24:0x039d` | 47 | Hidden constructor/destructor ABI (`lcall 0x57a, 0x4b2`). Recover object allocation size, VMT and hidden arguments. |
| `24:0x0431` | 188 | Explicit-argument dispatch ABI: `lcall [di + 0x1c]`, `lcall [di + 8]`, `lcall [di + 0x14]`. Resolve near table entry and receiver layout. |
| `24:0x04ed` | 101 | resolve `lcall 0x5e2, 0xe60` and 4 other call sites. Confirm callee signature and operand ownership. |
| `24:0x0559` | 125 | Hidden constructor/destructor ABI (`lcall 0x74d, 0x468`). Recover object allocation size, VMT and hidden arguments. |
| `24:0x05d6` | 144 | resolve `lcall 0x8d7, 0xe60` and 6 other call sites. Confirm callee signature and operand ownership. |
| `24:0x0666` | 97 | Explicit-argument dispatch ABI: `lcall [di + 0x1c]`, `lcall [di + 8]`, `lcall [di + 0x14]`. Resolve near table entry and receiver layout. |
| `24:0x06c7` | 55 | Explicit-argument dispatch ABI: `lcall [di + 0x1c]`, `lcall [di + 8]`, `lcall [di + 0x14]`. Resolve near table entry and receiver layout. |
| `24:0x06fe` | 39 | Explicit-argument dispatch ABI: `lcall [di + 0x14]`. Resolve near table entry and receiver layout. |
| `24:0x072c` | 107 | Hidden constructor/destructor ABI (`lcall 0x85c, 0x468`). Recover object allocation size, VMT and hidden arguments. |
| `24:0x07fa` | 65 | Explicit-argument dispatch ABI: `lcall [di + 0x1c]`, `lcall [di + 8]`, `lcall [di + 0x14]`. Resolve near table entry and receiver layout. |
| `24:0x083b` | 144 | Hidden constructor/destructor ABI (`lcall 0x8b4, 0x468`). Recover object allocation size, VMT and hidden arguments. |
| `24:0x08cb` | 141 | resolve `lcall 0xaf8, 0xe60` and 6 other call sites. Confirm callee signature and operand ownership. |
| `24:0x0958` | 64 | Explicit-argument dispatch ABI: `lcall [di + 0x14]`. Resolve near table entry and receiver layout. |
| `24:0x0998` | 83 | Explicit-argument dispatch ABI: `lcall [di + 0x14]`, `lcall [di + 8]`. Resolve near table entry and receiver layout. |
| `24:0x09eb` | 257 | Hidden constructor/destructor ABI (`lcall 0xd65, 0x468`). Recover object allocation size, VMT and hidden arguments. |
| `24:0x0aec` | 821 | resolve `lcall 0xffff, 0xe60` and 25 other call sites. Confirm callee signature and operand ownership. |
| `24:0x0e21` | 239 | Explicit-argument dispatch ABI: `lcall [di + 0x1c]`, `lcall [di + 0x24]`. Resolve near table entry and receiver layout. |
| `24:0x0f10` | 211 | Explicit-argument dispatch ABI: `lcall [di + 0x20]`. Resolve near table entry and receiver layout. |
| `24:0x0fe3` | 973 | Explicit-argument dispatch ABI: `lcall [di + 0x14]`, `lcall [di + 8]`. Resolve near table entry and receiver layout. |
| `24:0x13b0` | 583 | Explicit-argument dispatch ABI: `lcall [di + 0x14]`, `lcall [di + 8]`. Resolve near table entry and receiver layout. |
| `24:0x15f7` | 804 | Explicit-argument dispatch ABI: `lcall [di + 0x20]`, `lcall [di + 0x14]`, `lcall [di + 8]`. Resolve near table entry and receiver layout. |
| `24:0x1930` | 144 | Hidden constructor/destructor ABI (`lcall 0x19a0, 0x468`). Recover object allocation size, VMT and hidden arguments. |
| `24:0x19c0` | 23 | Forwarding to 24:0116 needs the final two placeholder Words retyped as a borrowed far record address (`les di,[bp+6]; push es; push di`). Establish its shared receiver type before changing callers. |
| `24:0x19d7` | 580 | Explicit-argument dispatch ABI: `lcall [di + 8]`, `lcall [di + 0x18]`, `lcall [di + 0x14]`. Resolve near table entry and receiver layout. |
| `24:0x1c1b` | 166 | Explicit-argument dispatch ABI: `lcall [di + 0x18]`, `lcall [di + 0x14]`. Resolve near table entry and receiver layout. |

Validation limitation: no runtime gameplay check was performed. No native bytes, assets or scratch probes are tracked. Native no-op inspection and the blockers above earn no EXACT/RELOC verdicts.

## 2026-11-12 - rectangle bitmap transfer, 24:011d

**Candidate, measured:** complete native extent 100 bytes, 36 instructions.
NE chain resolution binds the four calls to 27:0e60 (TImage.Canvas),
28:1f2e (TCanvas.Handle, twice), and 28:56ac (TBitmap.Canvas). Read each
callee's bytes: e60 checks Picture.Graphic then acquires bitmap Canvas;
56ac lazily creates its Canvas field at +12; 1f2e invokes RequiredState then
returns its word Handle at +4. The native import fixup at 24:0179 is
module 7 GDI, ordinal 34 (BitBlt); the same import chain covers later blits.

`Proc24_011D(A0: Pointer; var A1: TBitmap; var R: TRectState24)` follows
the far address at bp+e, dereferences the bitmap-reference address at bp+a,
and reads the rectangle at bp+6. This replaces six placeholder Words without
changing retf12 cleanup. No source callers used the old declaration.
The source uses stock VCL methods and WinProcs.BitBlt, with SRCCOPY $00CC0020;
no unresolved local callee is introduced. Exact operand positions retain the
native rectangle order, including source coordinates from +2 and +0.

`uv run --frozen python tools/byte_match.py --target 24:0x011d --source
.scratch/probe011d.pas --tag g04-011d --call 'Run(nil,B,R);'`: complete
100-byte candidate, 36/36 normalized instructions, shape F1 1.00, raw prefix
10/100. The excluded differences are call operands in the isolated build;
this is not raw equality. Whole build succeeds and still differs from the
reference. Fifteen patch-generator tests pass; metadata records a candidate,
not EXACT. Same reference SHA-256 as the preceding receipts.

### Referenced-bitmap transfer, 24:04ed

**Candidate, measured:** complete 101-byte extent, 37 instructions. Keeps
`Proc24_04ED(A0: Pointer; var A1)` and the DATEN caller unchanged. The
receiver's +0b is a far pointer to a TBitmap reference: native loads the receiver,
then +0b, then the reference at +0 before calling 28:56ac. A local packed view
with a `^TBitmap` field at +0b and `absolute A1` preserves these three loads
without allocating storage or a new global. Destination Canvas/Handle and the
GDI BitBlt chain are the stock callees established for 011d. Source origin is
(0,0), unlike 011d; destination/extent words remain +2,+0,+4,+6.
## DATEN flag initializer (2026-11-12)

**Candidate:** `MAIN.0x00022FA9`, complete extent 37 bytes, clears `MAP.Pad651A[0..23]` then writes one at index 22 (native `6530`). `ShortInt` preserves the native sign extension and two-byte frame. Reference SHA-256: `dfdfe07f7cc34cc1717c1a1419f2ab773a13d074e8bbcb0d33659c3e6575dd07`. Source: `tools/gen_tree.py`, `DATEN.Proc2_2FA9`.

`uv run --frozen python tools/byte_match.py --target 2:0x2fa9 --source .scratch/G01INIT.PAS --tag g01init` gives 13/13 instructions, shape F1 1.00, prefix 21/37 under Delphi 1 `-$S-` with Forms. Complete probe bytes agree outside global displacements at body bytes 21–22 and 32–33; their difference is independently checked as 22. No calls or library operands occur. Whole `./build.sh` succeeds; no emitted initializer is found because no reconstructed caller reaches it. No byte verdict is claimed. Next action: recover a native caller and verify its linked storage operands.

**Tool limitation:** `kuna disassemble original/holiday.exe 0x1e9b --addr --count 4` rejects this NE image as an unrecognized object format (Unknown MS-DOS file). Project `show_body.py`/Rebrew NE decoding remains usable.

## DATEN flag block writer (2026-11-12)

**Candidate:** `MAIN.0x00022FCE`, complete extent 28 bytes, writes the 24-byte `MAP.Pad651A` buffer through a `var file` parameter (same four stack bytes as the prior two Words). Reference SHA-256 is recorded in the flag initializer finding. Source: `tools/gen_tree.py`, `DATEN.Proc2_2FCE`. The native `0CBE` call family is the same BlockWrite intrinsic used by existing serializers.

`uv run --frozen python tools/byte_match.py --target 2:0x2fce --source .scratch/WRITE.PAS --tag g01writeio` measures 15/15 instructions, F1 1.00 and prefix 9/28 with Delphi 1 `-$S-` (Forms). Complete probe bytes agree except buffer displacement bytes 9–10 and far-call bytes 20–23. A rejecting `{$I+}` control emits an additional I/O-check call; a local `{$I-}` restored immediately after the statement reproduces the native single-call sequence. Whole build succeeds; the routine remains unlinked. Next: reconstruct a native caller and resolve the linked runtime provider and data operand; no raw byte verdict.

## DATEN flag block reader (2026-11-12)

**Candidate:** `MAIN.0x00022FEA`, complete extent 28 bytes, reads 24 bytes into `MAP.Pad651A` through a `var file` parameter. Same reference and Delphi 1 profile as the writer above. Source: `tools/gen_tree.py`, `DATEN.Proc2_2FEA`. The native `0CB7` family is the BlockRead intrinsic used by existing deserializers.

`uv run --frozen python tools/byte_match.py --target 2:0x2fea --source .scratch/READ.PAS --tag g01readio`: 15/15 instructions, F1 1.00, 9/28 prefix. Complete 28-byte probe agrees outside the buffer displacement (bytes 9–10) and far-call operand (20–23). Local `{$I-}` preserves the single native I/O call, restored to `{$I+}` afterward. Whole build succeeds; native linkage/provider and data placement remain unverified. Next: recover the native file-I/O caller; no raw byte verdict.

## DATEN flag switch (2026-11-12)

**Candidate:** `MAIN.0x00022BC4`, complete 29-byte extent, stores `$16` in `MAP.W6056`, clears the supplied byte index through `Proc2_2ADE`, then sets index `$16` through `Proc2_2AC7`. Their reviewed complete native bodies sign-extend the byte, write zero/one to `651A[index]`, call `2AF5`, and return far popping two bytes. Reject the other `2ADE` entry in segment 21: it returns near popping six bytes and cannot consume this caller stack. Both targets and the existing ShortInt declarations agree.

Reference hash/profile as above. `uv run --frozen python tools/byte_match.py --target 2:0x2bc4 --source .scratch/SWITCH.PAS --tag g01switch --call 'Run(0);'`: 10/10 instructions, F1 1.00, prefix 5/29. Complete probe bytes agree outside the global displacement at 5–6 and far-call operands at 14–17 and 21–24. Whole build succeeds. Next: verify linked target operands and data placement; no raw byte verdict.

## DATEN selection refresh (2026-11-12)

**Candidate:** `MAIN.0x00022C20`, complete 15 bytes, calls `BAUFEN.Proc3_3904` then `Proc2_2C8B`, with no arguments. Both complete callee bodies were inspected: segment 3's `3904` has no parameters and returns far; segment 22's same-offset candidate reads three parameters and returns near popping six bytes, so it is rejected. `2:2C8B` returns far without cleanup and reads no parameter slots.

`uv run --frozen python tools/byte_match.py --target 2:0x2c20 --source .scratch/REFRESH.PAS --tag g01refresh`: 6/6 instructions, F1 1.00, prefix 4/15. Complete bytes agree outside far-call operands 4–7 and 9–12. Same reference/profile as above; whole build succeeds. Next: verify linked callees and reachability; no raw byte verdict.

## DATEN three-byte reset (2026-11-12)

**Candidate:** `MAIN.0x00020F96`, complete 20 bytes, writes zero to native bytes `1334`, `133C`, `133E`. `gen_data.py` owns the initialized-data slicing: these addresses lie in the existing `PadData1200_00CA` span at offsets `$6A`, `$72`, `$74`. No new allocation or semantic flag names are introduced. The DataVal implementation-use edge is added only to DATEN.

`uv run --frozen python tools/byte_match.py --target 2:0x0f96 --source .scratch/ZERO.PAS --tag g01zero`: 7/7 instructions, F1 1.00, prefix 5/20. Complete probe agrees except the three global displacements (5–6, 10–11, 15–16); relative offsets +8 and +10 are checked. Whole build succeeds. The existing initialized-data placement shift remains; no raw byte verdict. Next: verify linked storage placement and a native caller. Reference/profile as above.

## DATEN restore control states (2026-11-12)

**Candidate:** `MAIN.0x000229CC`, complete 64 bytes, restores Enabled for controls 0..16 except 10 and 11 from saved byte states. Pointer-table view starts 18 bytes into the existing 96-byte `MAP.Pad645A` BSS allocation; its 17 pointers occupy 68 bytes entirely inside that backing. The reviewed native setter `29:1CB8` compares/stores field `2A`, sends `$F0C`, and returns far popping six bytes. The probe's linked TControl.Enabled setter matches its complete 42 bytes outside its one far-call operand, supporting the API binding.

`uv run --frozen python tools/byte_match.py --target 2:0x29cc --source .scratch/RESTORE.PAS --tag g01restore`: 25/25 instructions, F1 1.00, prefix 33/64. Complete bytes agree outside globals 33–34/47–48 and call operand 52–55; the +18 displacement relationship is checked. Reference/profile as above. Whole build succeeds. Next: verify linked storage/operands; no raw byte verdict. This BSS view is based on disassembly addresses, not reads from encoded segment-34 data.

## Correction: byte reset requires expanded initialized data (2026-11-12)

**Withdrawn candidate:** `MAIN.0x00020F96` is restored to an empty body. Its disassembly proves byte writes to `1334`, `133C`, and `133E`, but the earlier `PadData1200_00CA` association used encoded segment-34 offsets. The coordinator reports the segment is iterated NE data (11,641 encoded bytes versus 19,074 expanded initialization bytes), with the loader correction owned by another lane. Probe instruction agreement does not validate those storage operands. No byte verdict had been assigned.

Concrete blocker: the current DataVal generator consumes the encoded view, so it cannot supply a verified logical backing for these three writes. Next: after the shared loader correction is integrated, regenerate/cross-check the logical data view at those exact addresses, then reimplement and measure. Do not carry the earlier source association forward. The earlier probe remains a code-shape experiment only.

## DATEN wrapper 15D2 (2026-11-12)

**Candidate:** `MAIN.0x000215D2`, 24 native bytes. Forwards its four argument bytes to the native empty `24:0725` (reviewed complete seven-byte body, far return popping four), then calls `20:30B6(9)` (reviewed complete 143-byte sound body). Both exact providers are established by walking the segment-word chain of the original atype-2 records, including tails after direct call heads. Existing two-Word declarations preserve the forwarded high/low words; no other unit is changed.

`uv run --frozen python tools/byte_match.py --target 2:0x15d2 --source .scratch/g01w15d2.PAS --tag g01w15d2 --call 'Run(0,0);'` compiles the probe. Its automatic closest match selects unrelated library code, so it is rejected as this procedure's measurement. Explicitly selecting the source wrapper in probe segment 0 instead finds a complete 25-byte, nine-instruction body, F1 0.7368 against ten native instructions. It forwards the same words with two stack pushes instead of native LES/PUSH ES/PUSH DI; this is a codegen gap, not a byte match. The call identities and sound constant are preserved. Whole build and byte-match tool tests pass; reference/profile as above. Next: recover a source spelling preserving the pointer load while retaining the shared callee signature.

## DATEN wrapper 169D (2026-11-12)

**Candidate:** `MAIN.0x0002169D`, 24 native bytes. Forwards its four argument bytes to the native empty `24:0725` (reviewed complete seven-byte body, far return popping four), then calls `20:30B6(9)` (reviewed complete 143-byte sound body). Both exact providers are established by walking the segment-word chain of the original atype-2 records, including tails after direct call heads. Existing two-Word declarations preserve the forwarded high/low words; no other unit is changed.

`uv run --frozen python .scratch/wrapper-batch-fast.py` compiles the probe through byte_match.compile_probe with the configured `-$S-`, and explicitly selects the unique complete source wrapper in probe segment 0. This finds a complete 25-byte, nine-instruction body, F1 0.7368 against ten native instructions. It forwards the same words with two stack pushes instead of native LES/PUSH ES/PUSH DI; this is a codegen gap, not a byte match. The call identities and sound constant are preserved. Whole build and byte-match tool tests pass; reference/profile as above. Next: recover a source spelling preserving the pointer load while retaining the shared callee signature.

## DATEN wrapper 1715 (2026-11-12)

**Candidate:** `MAIN.0x00021715`, 24 native bytes. Forwards its four argument bytes to the native empty `24:0725` (reviewed complete seven-byte body, far return popping four), then calls `20:30B6(9)` (reviewed complete 143-byte sound body). Both exact providers are established by walking the segment-word chain of the original atype-2 records, including tails after direct call heads. Existing two-Word declarations preserve the forwarded high/low words; no other unit is changed.

`uv run --frozen python .scratch/wrapper-batch-fast.py` compiles the probe through byte_match.compile_probe with the configured `-$S-`, and explicitly selects the unique complete source wrapper in probe segment 0. This finds a complete 25-byte, nine-instruction body, F1 0.7368 against ten native instructions. It forwards the same words with two stack pushes instead of native LES/PUSH ES/PUSH DI; this is a codegen gap, not a byte match. The call identities and sound constant are preserved. Whole build and byte-match tool tests pass; reference/profile as above. Next: recover a source spelling preserving the pointer load while retaining the shared callee signature.

## DATEN wrapper 17F0 (2026-11-12)

**Candidate:** `MAIN.0x000217F0`, 24 native bytes. Forwards its four argument bytes to the native empty `24:191B` (reviewed complete seven-byte body, far return popping four), then calls `20:30B6(8)` (reviewed complete 143-byte sound body). Both exact providers are established by walking the segment-word chain of the original atype-2 records, including tails after direct call heads. Existing two-Word declarations preserve the forwarded high/low words; no other unit is changed.

`uv run --frozen python .scratch/wrapper-batch-fast.py` compiles the probe through byte_match.compile_probe with the configured `-$S-`, and explicitly selects the unique complete source wrapper in probe segment 0. This finds a complete 25-byte, nine-instruction body, F1 0.7368 against ten native instructions. It forwards the same words with two stack pushes instead of native LES/PUSH ES/PUSH DI; this is a codegen gap, not a byte match. The call identities and sound constant are preserved. Whole build and byte-match tool tests pass; reference/profile as above. Next: recover a source spelling preserving the pointer load while retaining the shared callee signature.

## DATEN wrapper 1808 (2026-11-12)

**Candidate:** `MAIN.0x00021808`, 24 native bytes. Forwards its four argument bytes to the native empty `24:1922` (reviewed complete seven-byte body, far return popping four), then calls `20:30B6(10)` (reviewed complete 143-byte sound body). Both exact providers are established by walking the segment-word chain of the original atype-2 records, including tails after direct call heads. Existing two-Word declarations preserve the forwarded high/low words; no other unit is changed.

`uv run --frozen python .scratch/wrapper-batch-fast.py` compiles the probe through byte_match.compile_probe with the configured `-$S-`, and explicitly selects the unique complete source wrapper in probe segment 0. This finds a complete 25-byte, nine-instruction body, F1 0.7368 against ten native instructions. It forwards the same words with two stack pushes instead of native LES/PUSH ES/PUSH DI; this is a codegen gap, not a byte match. The call identities and sound constant are preserved. Whole build and byte-match tool tests pass; reference/profile as above. Next: recover a source spelling preserving the pointer load while retaining the shared callee signature.

## DATEN wrapper 1820 (2026-11-12)

**Candidate:** `MAIN.0x00021820`, 24 native bytes. Forwards its four argument bytes to the native empty `24:1929` (reviewed complete seven-byte body, far return popping four), then calls `20:30B6(9)` (reviewed complete 143-byte sound body). Both exact providers are established by walking the segment-word chain of the original atype-2 records, including tails after direct call heads. Existing two-Word declarations preserve the forwarded high/low words; no other unit is changed.

`uv run --frozen python .scratch/wrapper-batch-fast.py` compiles the probe through byte_match.compile_probe with the configured `-$S-`, and explicitly selects the unique complete source wrapper in probe segment 0. This finds a complete 25-byte, nine-instruction body, F1 0.7368 against ten native instructions. It forwards the same words with two stack pushes instead of native LES/PUSH ES/PUSH DI; this is a codegen gap, not a byte match. The call identities and sound constant are preserved. Whole build and byte-match tool tests pass; reference/profile as above. Next: recover a source spelling preserving the pointer load while retaining the shared callee signature.

## DATEN wrapper 1919 (2026-11-12)

**Candidate:** `MAIN.0x00021919`, 24 native bytes. Forwards its four argument bytes to the native empty `24:0552` (reviewed complete seven-byte body, far return popping four), then calls `20:30B6(9)` (reviewed complete 143-byte sound body). Both exact providers are established by walking the segment-word chain of the original atype-2 records, including tails after direct call heads. Existing two-Word declarations preserve the forwarded high/low words; no other unit is changed.

`uv run --frozen python .scratch/wrapper-batch-fast.py` compiles the probe through byte_match.compile_probe with the configured `-$S-`, and explicitly selects the unique complete source wrapper in probe segment 0. This finds a complete 25-byte, nine-instruction body, F1 0.7368 against ten native instructions. It forwards the same words with two stack pushes instead of native LES/PUSH ES/PUSH DI; this is a codegen gap, not a byte match. The call identities and sound constant are preserved. Whole build and byte-match tool tests pass; reference/profile as above. Next: recover a source spelling preserving the pointer load while retaining the shared callee signature.

## Route dummy form keyboard input (2026-11-12)

**Candidate:** `MAIN.0x00003D0C`. Both call providers are established by native NE chains: 13:198A is TSchlussform.FormKeyDown (reviewed 17-byte body, far return popping 14); 0:3938 is THintergrund.FormKeyDown (reviewed complete 127-byte body). Route Sender, Key and Shift according to the Visible byte at receiver+29. P6EEE is a four-byte view inside MAP.Pad1751; no new storage is allocated.

Probe `g01dummy-s1-forms`: 30/30 instructions, 72-byte body, 5-byte prefix; complete bytes agree except explicitly excluded absolute global displacements and far-call operands at body offsets [5, 6, 31, 32, 36, 37, 38, 39, 59, 60, 64, 65, 66, 67]. Relative global offsets are checked too (for the dummy callback, against the actual linked published callback rather than the compact isolated probe). Same reference SHA-256 and Delphi 1 profile as above. `tools/regen_build_compare.py` builds the whole project; byte-match tool tests pass. Storage and call identities come from disassembly/relocation evidence, not encoded segment-34 contents. No raw byte verdict is recorded. Next: verify linked placement and remaining callers/callees.

## Recover indexed grid reader (2026-11-12)

**Candidate:** `MAIN.0x00003D54`. Signed coordinate guards use A2 then A1; row stride is 251, and the pointer index scales by four at native 551C. All four reviewed call sites (18:2095, 19:01EC, 19:029A, 19:12B7) push selector zero. The one-entry view is backed by MAP.MapTile1 itself; it allocates nothing and does not assert a larger pointer-table extent.

Probe `g01grid-s0-forms`: 25/25 instructions, 74-byte body, 46-byte prefix; complete bytes agree except explicitly excluded absolute global displacements and far-call operands at body offsets [46, 47]. Relative global offsets are checked too (for the dummy callback, against the actual linked published callback rather than the compact isolated probe). Same reference SHA-256 and Delphi 1 profile as above. `tools/regen_build_compare.py` builds the whole project; byte-match tool tests pass. Storage and call identities come from disassembly/relocation evidence, not encoded segment-34 contents. No raw byte verdict is recorded. Next: verify linked placement and remaining callers/callees.

## Save and disable control states (2026-11-12)

**Candidate:** `MAIN.0x00022970`. Save Enabled bytes for indices 0..16 except 10/11, and disable all except the supplied signed byte index. The 17-pointer view starts 18 bytes into the existing 96-byte MAP.Pad645A BSS span. The VCL Enabled setter identity was checked against its complete native 42-byte body in the control-state restore finding.

Probe `g01disable-s0-forms`: 34/34 instructions, 92-byte body, 36-byte prefix; complete bytes agree except explicitly excluded absolute global displacements and far-call operands at body offsets [36, 37, 50, 51, 73, 74, 78, 79, 80, 81]. Relative global offsets are checked too (for the dummy callback, against the actual linked published callback rather than the compact isolated probe). Same reference SHA-256 and Delphi 1 profile as above. `tools/regen_build_compare.py` builds the whole project; byte-match tool tests pass. Storage and call identities come from disassembly/relocation evidence, not encoded segment-34 contents. No raw byte verdict is recorded. Next: verify linked placement and remaining callers/callees.

## Recover buffer record initialization (2026-11-12)

**Candidate:** `MAIN.0x00023006`. The native 3AB4 allocation pushes 0854 and stores the returned far pointer at 6536; 0854 equals 41 records of stride 52. The view writes LongInts at offsets 0,14,2C,30, leaving the opaque byte regions alone. A3 supplies offset 14, A1 supplies 2C, and PLong2(@A6)^ preserves the contiguous native low/high formal words at bp+6/bp+8. The full 22-byte cleanup and unused A2/A4 slots are retained.

Probe `g01record-s1-forms`: 38/38 instructions, 112-byte body, 12-byte prefix; complete bytes agree except explicitly excluded absolute global displacements and far-call operands at body offsets [12, 13, 42, 43, 69, 70, 96, 97]. Relative global offsets are checked too (for the dummy callback, against the actual linked published callback rather than the compact isolated probe). Same reference SHA-256 and Delphi 1 profile as above. `tools/regen_build_compare.py` builds the whole project; byte-match tool tests pass. Storage and call identities come from disassembly/relocation evidence, not encoded segment-34 contents. No raw byte verdict is recorded. Next: verify linked placement and remaining callers/callees.

## Release the record buffer (2026-11-12)

**Candidate:** `MAIN.0x00023E75`. The exact NE chain provider is runtime 33:019C. Its reviewed frame reads size at bp+6 and pointer words at bp+8/bp+A, calls the memory manager and returns far popping six bytes. FreeMem releases the pointer stored at 6536 with size 0854, without clearing the native slot.

Probe `g01free-s1-forms`: 8/8 instructions, 21-byte body, 5-byte prefix; complete bytes agree except explicitly excluded absolute global displacements and far-call operands at body offsets [5, 6, 9, 10, 15, 16, 17, 18]. Relative global offsets are checked too (for the dummy callback, against the actual linked published callback rather than the compact isolated probe). Same reference SHA-256 and Delphi 1 profile as above. `tools/regen_build_compare.py` builds the whole project; byte-match tool tests pass. Storage and call identities come from disassembly/relocation evidence, not encoded segment-34 contents. No raw byte verdict is recorded. Next: verify linked placement and remaining callers/callees.

## Read record buffer state (2026-11-12)

**Candidate:** `MAIN.0x00023E8A`. The four atype-2 call chains name runtime 33:0CB7. The reviewed shared body selects DOS read (AH=3F), uses file record size, accepts optional result pointer, writes InOutRes on errors, and returns far popping 14. BlockRead transfers 0854 bytes through pointer 6536, then 4/2/4 bytes at 653A/653E/6540. Local I-minus preserves the native unchecked-call sequence and is restored afterward.

Probe `g01statein-s1-forms`: 48/48 instructions, 93-byte body, 10-byte prefix; complete bytes agree except explicitly excluded absolute global displacements and far-call operands at body offsets [10, 11, 22, 23, 24, 25, 32, 33, 43, 44, 45, 46, 53, 54, 64, 65, 66, 67, 74, 75, 85, 86, 87, 88]. Relative global offsets are checked too (for the dummy callback, against the actual linked published callback rather than the compact isolated probe). Same reference SHA-256 and Delphi 1 profile as above. `tools/regen_build_compare.py` builds the whole project; byte-match tool tests pass. Storage and call identities come from disassembly/relocation evidence, not encoded segment-34 contents. No raw byte verdict is recorded. Next: verify linked placement and remaining callers/callees.

## Write record buffer state (2026-11-12)

**Candidate:** `MAIN.0x00023EE7`. The four atype-2 chains name runtime 33:0CBE, selecting DOS write (AH=40) in the reviewed shared BlockRead/BlockWrite implementation. Transfer 0854 bytes through pointer 6536, then 4/2/4 bytes at 653A/653E/6540 with local I-minus restored afterward. The native physical extent is 92 bytes; the final retf immediate is completed by one mapped zero byte, and comparison covers all 93 bytes.

Probe `g01stateout-direct-forms`: 48/48 instructions, 93-byte mapped body; complete bytes agree except explicitly excluded absolute global displacements and far-call operands at body offsets [10, 11, 22, 23, 24, 25, 32, 33, 43, 44, 45, 46, 53, 54, 64, 65, 66, 67, 74, 75, 85, 86, 87, 88]. Relative global offsets are checked too (for the dummy callback, against the actual linked published callback rather than the compact isolated probe). Same reference SHA-256 and Delphi 1 profile as above. `tools/regen_build_compare.py` builds the whole project; byte-match tool tests pass. Storage and call identities come from disassembly/relocation evidence, not encoded segment-34 contents. No raw byte verdict is recorded. Next: verify linked placement and remaining callers/callees.

## Recover the screen forwarder (2026-11-12)

**Candidate:** `MAIN.0x000226EA`. Native atype-2 chains bind the call to 4:067C. Its complete 27-byte body forwards its four-byte parameter to C8B and 1413, then returns far popping four. The address expression @MAP.P6532^ preserves the native LES/PUSH ES/PUSH DI sequence while retaining the existing Pointer formal.

Probe `g01ptrval-direct-forms`: 8/8 instructions, 16-byte body, 5-byte prefix; complete bytes agree except explicitly excluded absolute global displacements and far-call operands at body offsets [5, 6, 10, 11, 12, 13]. Relative global offsets are checked too (for the dummy callback, against the actual linked published callback rather than the compact isolated probe). Same reference SHA-256 and Delphi 1 profile as above. `tools/regen_build_compare.py` builds the whole project; byte-match tool tests pass. Storage and call identities come from disassembly/relocation evidence, not encoded segment-34 contents. No raw byte verdict is recorded. Next: verify linked placement and remaining callers/callees.

## Release the three screen buffers (2026-11-12)

**Candidate:** `MAIN.0x00020765`. Native chains bind all three calls to runtime 33:019C, reviewed as the six-byte pointer/size memory-release ABI. The native 064A allocator establishes slots 6502/64B0/64B4 and byte counts C8/A8/7E. The source uses four-byte views entirely inside MAP.Pad64F6 and MAP.Pad645A; no additional storage is allocated.

Probe `g01free3-direct-forms`: native 52-byte body; complete bytes agree except explicitly excluded absolute global displacements and far-call operands at body offsets [5, 6, 9, 10, 15, 16, 17, 18, 21, 22, 25, 26, 31, 32, 33, 34, 37, 38, 41, 42, 46, 47, 48, 49]. Relative global offsets are checked too (for the dummy callback, against the actual linked published callback rather than the compact isolated probe). Same reference SHA-256 and Delphi 1 profile as above. `tools/regen_build_compare.py` builds the whole project; byte-match tool tests pass. Storage and call identities come from disassembly/relocation evidence, not encoded segment-34 contents. No raw byte verdict is recorded. Next: verify linked placement and remaining callers/callees.

## Recover the long threshold chance test (2026-11-12)

**Candidate:** `MAIN.0x00003D9E`. The native provider 33:1D8C is the Word-range Random helper: its complete body multiplies the generated random value by the caller range and returns a Word popping two bytes. The caller increments Random(65000), zero-extends it, compares against a signed LongInt, and returns Boolean in AL. Preserve the native ten-byte frame with eight reserved local bytes. The prior two-Word procedure declaration is corrected to a LongInt Boolean function without changing the four-byte argument footprint.

Probe `g01chance-direct-forms`: 17/17 instructions, 43-byte body; complete bytes agree except explicitly excluded absolute global displacements and far-call operands at body offsets [8, 9, 10, 11]. Relative global offsets are checked too (for the dummy callback, against the actual linked published callback rather than the compact isolated probe). Same reference SHA-256 and Delphi 1 profile as above. `tools/regen_build_compare.py` builds the whole project; byte-match tool tests pass. Storage and call identities come from disassembly/relocation evidence, not encoded segment-34 contents. No raw byte verdict is recorded. Next: verify linked placement and remaining callers/callees.

## Recover guarded cell lookup (2026-11-12)

**Candidate:** `MAIN.0x00003E51`. The original chain binds the one call to 6:1FDB. Its complete 178-byte body returns Byte in AL with four-byte cleanup and signed coordinate guards; its existing Pascal declaration is SmallInt,SmallInt to Byte. This wrapper returns Word, zero-extends AL and returns zero outside coordinates 1..249. The prior procedure declaration is corrected to a Word function with signed coordinate parameters.

Probe `g01gridcall-direct-forms`: 20/20 instructions, 60-byte body; complete bytes agree except explicitly excluded absolute global displacements and far-call operands at body offsets [37, 38, 39, 40]. Relative global offsets are checked too (for the dummy callback, against the actual linked published callback rather than the compact isolated probe). Same reference SHA-256 and Delphi 1 profile as above. `tools/regen_build_compare.py` builds the whole project; byte-match tool tests pass. Storage and call identities come from disassembly/relocation evidence, not encoded segment-34 contents. No raw byte verdict is recorded. Next: verify linked placement and remaining callers/callees.

## Release graphic and hide form (2026-11-12)

**Candidate:** `MAIN.0x00003CEC`. The native chains bind System.TObject.Free at 33:20C4 and the VCL hide wrapper at 30:56CE. The complete Free body checks nil, dispatches the virtual destructor with flag one and returns far popping four; its complete bytes also occur in the stock probe. Free the TObject field at receiver+180 (the object created in the existing 3C01 body), then hide the receiver. The var formal preserves its native four-byte self address; the local packed record is a view, not storage.

Probe `g01release-direct-forms`: 13/13 instructions, 32-byte body; complete bytes agree except explicitly excluded absolute global displacements and far-call operands at body offsets [14, 15, 16, 17, 24, 25, 26, 27]. Relative global offsets are checked too (for the dummy callback, against the actual linked published callback rather than the compact isolated probe). Same reference SHA-256 and Delphi 1 profile as above. `tools/regen_build_compare.py` builds the whole project; byte-match tool tests pass. Storage and call identities come from disassembly/relocation evidence, not encoded segment-34 contents. No raw byte verdict is recorded. Next: verify linked placement and remaining callers/callees.

## Stock WinProcs GlobalAllocPtr (2026-11-12)

**Library origin:** native `MAIN.0x00003F59`, 34 physical bytes / 34 complete mapped bytes. The original relocations identify KERNEL ordinals [15, 18], in addition to the System stack-check helper at 33:0444. These are the memory-helper imports and argument order emitted by the stock GlobalAllocPtr API.

`uv run --frozen rebrew build delphi build/bmatch-src/g01memlib-direct/BMATCHP.DPR --output build/MEMLIB.EXE --map build/MEMLIB.MAP --work-dir build/dcc-memlib-map --dcc-args='-$S-'` produced a fresh executable and same-invocation segment map. Its SHA-256 is `475babf807829c6d0aee48b9c1a699c5957a562ec77e15cc80295f891dd9043d`. The map places WinProcs at zero-based segment 0 offset 10B4, length 75 hex; the full corresponding helper at 10B4 matches every native byte outside its explicitly resolved far-call operands. The three helpers occupy the whole 117-byte WinProcs contribution. The reference hash is recorded above; stock units are unmodified.

Retired the incorrect empty project-source binding through `rebrew source binding retire` with the reviewed digest, removed the duplicate scaffold from both generated segment-0 units, and rebound its identification to the Pascal declaration header `src/main/library/WINPROCS.INC` through the reviewed locked API. The header is not compiled and selects no replacement implementation. A metadata-refresh regression test proves LIBRARY survives regeneration. Whole build and matching-tool tests pass. This is library accounting, not reversing progress or a raw byte verdict. The original linked provider still needs an original raw map; the rebuilt probe provider is WinProcs.

## Stock WinProcs GlobalReAllocPtr (2026-11-12)

**Library origin:** native `MAIN.0x00003F7B`, 49 physical bytes / 49 complete mapped bytes. The original relocations identify KERNEL ordinals [21, 19, 16, 18], in addition to the System stack-check helper at 33:0444. These are the memory-helper imports and argument order emitted by the stock GlobalReAllocPtr API.

`uv run --frozen rebrew build delphi build/bmatch-src/g01memlib-direct/BMATCHP.DPR --output build/MEMLIB.EXE --map build/MEMLIB.MAP --work-dir build/dcc-memlib-map --dcc-args='-$S-'` produced a fresh executable and same-invocation segment map. Its SHA-256 is `475babf807829c6d0aee48b9c1a699c5957a562ec77e15cc80295f891dd9043d`. The map places WinProcs at zero-based segment 0 offset 10B4, length 75 hex; the full corresponding helper at 10D6 matches every native byte outside its explicitly resolved far-call operands. The three helpers occupy the whole 117-byte WinProcs contribution. The reference hash is recorded above; stock units are unmodified.

Retired the incorrect empty project-source binding through `rebrew source binding retire` with the reviewed digest, removed the duplicate scaffold from both generated segment-0 units, and rebound its identification to the Pascal declaration header `src/main/library/WINPROCS.INC` through the reviewed locked API. The header is not compiled and selects no replacement implementation. A metadata-refresh regression test proves LIBRARY survives regeneration. Whole build and matching-tool tests pass. This is library accounting, not reversing progress or a raw byte verdict. The original linked provider still needs an original raw map; the rebuilt probe provider is WinProcs.

## Stock WinProcs GlobalFreePtr (2026-11-12)

**Library origin:** native `MAIN.0x00003FAC`, 33 physical bytes / 34 complete mapped bytes. The original relocations identify KERNEL ordinals [21, 19, 17], in addition to the System stack-check helper at 33:0444. These are the memory-helper imports and argument order emitted by the stock GlobalFreePtr API.

`uv run --frozen rebrew build delphi build/bmatch-src/g01memlib-direct/BMATCHP.DPR --output build/MEMLIB.EXE --map build/MEMLIB.MAP --work-dir build/dcc-memlib-map --dcc-args='-$S-'` produced a fresh executable and same-invocation segment map. Its SHA-256 is `475babf807829c6d0aee48b9c1a699c5957a562ec77e15cc80295f891dd9043d`. The map places WinProcs at zero-based segment 0 offset 10B4, length 75 hex; the full corresponding helper at 1107 matches every native byte outside its explicitly resolved far-call operands. The three helpers occupy the whole 117-byte WinProcs contribution. The reference hash is recorded above; stock units are unmodified.

Retired the incorrect empty project-source binding through `rebrew source binding retire` with the reviewed digest, removed the duplicate scaffold from both generated segment-0 units, and rebound its identification to the Pascal declaration header `src/main/library/WINPROCS.INC` through the reviewed locked API. The header is not compiled and selects no replacement implementation. A metadata-refresh regression test proves LIBRARY survives regeneration. Whole build and matching-tool tests pass. This is library accounting, not reversing progress or a raw byte verdict. The original linked provider still needs an original raw map; the rebuilt probe provider is WinProcs.

## Enable controls when dialogs allow (2026-11-12)

**Candidate:** `MAIN.0x00022A0C`. The two native guards test a Byte at P65FC+1E6 and the Visible field of the receiver at 6EEE. The packed state record is only a view ending at the observed byte, not a claimed allocation size. Restore Enabled for control indices 0..16 except 10/11 through the existing pointer-table view in MAP.Pad645A. The native atype-2 chain selects the reviewed VCL Enabled setter 29:1CB8, whose complete bytes match the stock probe as documented above.

Probe `g01enable-direct-forms`: 78-byte body, all native instructions; complete bytes agree except explicitly excluded absolute global displacements and far-call operands at body offsets [6, 7, 18, 19, 61, 62, 66, 67, 68, 69]. Relative global offsets are checked too (for the dummy callback, against the actual linked published callback rather than the compact isolated probe). Same reference SHA-256 and Delphi 1 profile as above. `tools/regen_build_compare.py` builds the whole project; byte-match tool tests pass. Storage and call identities come from disassembly/relocation evidence, not encoded segment-34 contents. No raw byte verdict is recorded. Next: verify linked placement and remaining callers/callees.

## Advance animation timer on keyboard input (2026-11-12)

**Candidate:** `MAIN.0x00003938`. The complete native setter at 27:125E takes a Word, compares/stores receiver+1C and calls UpdateTimer. The stock probe binds its TTimer.Interval setter to the matching complete 33-byte body; it is not the Boolean Enabled setter. Timer1 is the third component pointer at self+184, and its inherited Tag is LongInt at +C. Set Interval to one, advance tag 459 to 460, and advance tag 19A to 1A4 with Interval one.

Probe `g01timer-direct-forms`: 36/36 instructions, 127-byte body; complete bytes agree except explicitly excluded absolute global displacements and far-call operands at body offsets [16, 17, 18, 19, 99, 100, 101, 102]. Relative global offsets are checked too (for the dummy callback, against the actual linked published callback rather than the compact isolated probe). Same reference SHA-256 and Delphi 1 profile as above. `tools/regen_build_compare.py` builds the whole project; byte-match tool tests pass. Storage and call identities come from disassembly/relocation evidence, not encoded segment-34 contents. No raw byte verdict is recorded. Next: verify linked placement and remaining callers/callees.

## Advance animation timer on panel input (2026-11-12)

**Candidate:** `MAIN.0x000039B7`. At tag 459 set Timer1.Interval to one and tag 460; independently, at tag 19A set Interval one and tag 1A4. Other tags leave the interval untouched. The complete 27:125E setter and its Word interval field at +1C are verified against the compiler library. Sender remains unused and the native eight-byte cleanup is preserved.

Probe `g01timer-direct-forms`: 36/36 instructions, 127-byte body; complete bytes agree except explicitly excluded absolute global displacements and far-call operands at body offsets [39, 40, 41, 42, 99, 100, 101, 102]. Relative global offsets are checked too (for the dummy callback, against the actual linked published callback rather than the compact isolated probe). Same reference SHA-256 and Delphi 1 profile as above. `tools/regen_build_compare.py` builds the whole project; byte-match tool tests pass. Storage and call identities come from disassembly/relocation evidence, not encoded segment-34 contents. No raw byte verdict is recorded. Next: verify linked placement and remaining callers/callees.

## Recover aggregate record addition (2026-11-12)

**Candidate:** `MAIN.0x00022225`. Two 204-byte TBoard2 values are copied into the native 410-byte frame. Add all 51 LongInt cells, using unsigned Byte I for cells and ShortInt J for rows/tail. The compiler leaves the hidden result-buffer address at bp+E while retf 8 cleans only the two record arguments. The native copy helper 33:148C reads source/destination far pointers and a Word count, copies forward with REP MOVSB, restores DS and returns far popping ten. The probe call resolves to a helper whose full 24 bytes are identical. No guessed caller-frame casts or extra parameters are used.

Probe `g01boardadd-final-direct-forms`: 148/148 instructions, 433-byte body, 425-byte prefix; complete bytes agree except explicitly excluded absolute global displacements and far-call operands at body offsets [425, 426, 427, 428]. Relative global offsets are checked too (for the dummy callback, against the actual linked published callback rather than the compact isolated probe). Same reference SHA-256 and Delphi 1 profile as above. `tools/regen_build_compare.py` builds the whole project; byte-match tool tests pass. Storage and call identities come from disassembly/relocation evidence, not encoded segment-34 contents. No raw byte verdict is recorded. Next: verify linked placement and remaining callers/callees.

## Set the tile state and refresh views (2026-11-12)

**Candidate:** `MAIN.0x000211CD`. Write 24 hex into MapTileMid[row,column], then write the low byte of Random(Word at Sel10Board+240) into G5510. The packed upper-bound view ends at the observed Word and asserts no allocation size. The native chains select runtime Random at 33:1D8C, DARSTELL 10:21F9 and UEBERMAP 23:1624; their complete bodies and cleanup widths were reviewed. The third Word argument remains unused but is retained for six-byte cleanup. Both redraw calls receive row,column,1,1; the overview receiver is the existing G723A pointer.

Probe `g01tile11cd-direct-forms`: 98-byte body, all native instructions; complete bytes agree except explicitly excluded absolute global displacements and far-call operands at body offsets [13, 14, 25, 26, 33, 34, 35, 36, 49, 50, 69, 70, 71, 72, 85, 86, 90, 91, 92, 93]. Relative global offsets are checked too (for the dummy callback, against the actual linked published callback rather than the compact isolated probe). Same reference SHA-256 and Delphi 1 profile as above. `tools/regen_build_compare.py` builds the whole project; byte-match tool tests pass. Storage and call identities come from disassembly/relocation evidence, not encoded segment-34 contents. No raw byte verdict is recorded. Next: verify linked placement and remaining callers/callees.

## Clear the tile state and refresh views (2026-11-12)

**Candidate:** `MAIN.0x0002122F`. Write FF into MapTileMid[row,column], retain the native Random(1) call (which consumes random state despite producing zero), store its low byte into G5510, and clear G5514. The atype-2 chains identify 10:21F9 and 23:1564; the alternate same-offset candidates have incompatible cleanup and are rejected. Preserve both redraw argument groups and the G723A receiver address expression.

Probe `g01tile122f-direct-forms`: 111-byte body, all native instructions; complete bytes agree except explicitly excluded absolute global displacements and far-call operands at body offsets [13, 14, 26, 27, 28, 29, 42, 43, 61, 62, 82, 83, 84, 85, 98, 99, 103, 104, 105, 106]. Relative global offsets are checked too (for the dummy callback, against the actual linked published callback rather than the compact isolated probe). Same reference SHA-256 and Delphi 1 profile as above. `tools/regen_build_compare.py` builds the whole project; byte-match tool tests pass. Storage and call identities come from disassembly/relocation evidence, not encoded segment-34 contents. No raw byte verdict is recorded. Next: verify linked placement and remaining callers/callees.

## Restore the application and control group (2026-11-12)

**Candidate:** `MAIN.0x00022A5A`. Preserve both modal guards, then call canonical Forms.Application.Restore and ProcessMessages before raising control indices 0..16 except 10/11 and raising index 13 once more. The complete stock VCL bodies at 30:697E (127 bytes), 30:6D18 (23 bytes), and 29:201C (22 bytes) were compared against the actual probe call targets, excluding their globals/far operands; all other bytes agree. Application is the stock Forms singleton, independent of the control-table BSS view.

Probe `g01restore-direct-forms`: 109-byte body, all native instructions; complete bytes agree except explicitly excluded absolute global displacements and far-call operands at body offsets [6, 7, 18, 19, 29, 30, 34, 35, 36, 37, 40, 41, 45, 46, 47, 48, 81, 82, 86, 87, 88, 89, 98, 99, 103, 104, 105, 106]. Relative global offsets are checked too (for the dummy callback, against the actual linked published callback rather than the compact isolated probe). Same reference SHA-256 and Delphi 1 profile as above. `tools/regen_build_compare.py` builds the whole project; byte-match tool tests pass. Storage and call identities come from disassembly/relocation evidence, not encoded segment-34 contents. No raw byte verdict is recorded. Next: verify linked placement and remaining callers/callees.

## Draw text beside the control (2026-11-12)

**Candidate:** `MAIN.0x0002152D`. Forward the receiver and record to native SEG24 0116, then draw through GFX 6:23D3. Both complete callee bodies were read: the base returns far popping eight, while the renderer copies a short-string value into its frame and returns far popping twenty. The source formal is corrected from four raw words to Pointer plus var, retaining eight argument bytes; no reconstructed caller currently names this function. A packed two-Word view of the receiver and Seg/Ofs of the var argument preserve the existing four-Word foreign interface without changing it. Record fields and signed division by two come from the native code; no initialized data is inferred.

Probe `g01draw152d-words-forms`: 69-byte body, all native instructions; complete bytes agree except explicitly excluded absolute global displacements and far-call operands at body offsets [15, 16, 17, 18, 61, 62, 63, 64]. Relative global offsets are checked too (for the dummy callback, against the actual linked published callback rather than the compact isolated probe). Same reference SHA-256 and Delphi 1 profile as above. `tools/regen_build_compare.py` builds the whole project; byte-match tool tests pass. Storage and call identities come from disassembly/relocation evidence, not encoded segment-34 contents. No raw byte verdict is recorded. Next: verify linked placement and remaining callers/callees.

## Draw text below the control (2026-11-12)

**Candidate:** `MAIN.0x00021572`. Forward the receiver and record to native SEG24 05D6, then draw through GFX 6:23D3. Both complete callee bodies were read: the base returns far popping eight, while the renderer copies a short-string value into its frame and returns far popping twenty. The source formal is corrected from four raw words to Pointer plus var, retaining eight argument bytes; no reconstructed caller currently names this function. A packed two-Word view of the receiver and Seg/Ofs of the var argument preserve the existing four-Word foreign interface without changing it. Record fields and signed division by two come from the native code; no initialized data is inferred.

Probe `g01draw1572-words-forms`: 96-byte body, all native instructions; complete bytes agree except explicitly excluded absolute global displacements and far-call operands at body offsets [15, 16, 17, 18, 88, 89, 90, 91]. Relative global offsets are checked too (for the dummy callback, against the actual linked published callback rather than the compact isolated probe). Same reference SHA-256 and Delphi 1 profile as above. `tools/regen_build_compare.py` builds the whole project; byte-match tool tests pass. Storage and call identities come from disassembly/relocation evidence, not encoded segment-34 contents. No raw byte verdict is recorded. Next: verify linked placement and remaining callers/callees.

## Draw alternate text below the control (2026-11-12)

**Candidate:** `MAIN.0x000216B5`. Forward the receiver and record to native SEG24 05D6, then draw through GFX 6:23D3. Both complete callee bodies were read: the base returns far popping eight, while the renderer copies a short-string value into its frame and returns far popping twenty. The source formal is corrected from four raw words to Pointer plus var, retaining eight argument bytes; no reconstructed caller currently names this function. A packed two-Word view of the receiver and Seg/Ofs of the var argument preserve the existing four-Word foreign interface without changing it. Record fields and signed division by two come from the native code; no initialized data is inferred.

Probe `g01draw16b5-words-forms`: 96-byte body, all native instructions; complete bytes agree except explicitly excluded absolute global displacements and far-call operands at body offsets [15, 16, 17, 18, 88, 89, 90, 91]. Relative global offsets are checked too (for the dummy callback, against the actual linked published callback rather than the compact isolated probe). Same reference SHA-256 and Delphi 1 profile as above. `tools/regen_build_compare.py` builds the whole project; byte-match tool tests pass. Storage and call identities come from disassembly/relocation evidence, not encoded segment-34 contents. No raw byte verdict is recorded. Next: verify linked placement and remaining callers/callees.

## Draw the selected control caption (2026-11-12)

**Candidate:** `MAIN.0x000215EA`. Forward the receiver and record to native SEG24 05D6, then draw through GFX 6:23D3. Both complete callee bodies were read: the base returns far popping eight, while the renderer copies a short-string value into its frame and returns far popping twenty. The source formal is corrected from four raw words to Pointer plus var, retaining eight argument bytes; no reconstructed caller currently names this function. A packed two-Word view of the receiver and Seg/Ofs of the var argument preserve the existing four-Word foreign interface without changing it. Record fields and signed division by two come from the native code; no initialized data is inferred.

Probe `g01draw15ea-words-forms`: 179-byte body, all native instructions; complete bytes agree except explicitly excluded absolute global displacements and far-call operands at body offsets [15, 16, 17, 18, 96, 97, 98, 99, 171, 172, 173, 174]. Relative global offsets are checked too (for the dummy callback, against the actual linked published callback rather than the compact isolated probe). Same reference SHA-256 and Delphi 1 profile as above. `tools/regen_build_compare.py` builds the whole project; byte-match tool tests pass. Storage and call identities come from disassembly/relocation evidence, not encoded segment-34 contents. No raw byte verdict is recorded. Next: verify linked placement and remaining callers/callees.

## Draw the pressed control caption (2026-11-12)

**Candidate:** `MAIN.0x00021432`. Forward the receiver and record to native SEG24 08CB, then draw through GFX 6:23D3. Both complete callee bodies were read: the base returns far popping eight, while the renderer copies a short-string value into its frame and returns far popping twenty. The source formal is corrected from four raw words to Pointer plus var, retaining eight argument bytes; no reconstructed caller currently names this function. A packed two-Word view of the receiver and Seg/Ofs of the var argument preserve the existing four-Word foreign interface without changing it. Record fields and signed division by two come from the native code; no initialized data is inferred.

Probe `g01draw1432-words-forms`: 143-byte body, all native instructions; complete bytes agree except explicitly excluded absolute global displacements and far-call operands at body offsets [15, 16, 17, 18, 79, 80, 81, 82, 135, 136, 137, 138]. Relative global offsets are checked too (for the dummy callback, against the actual linked published callback rather than the compact isolated probe). Same reference SHA-256 and Delphi 1 profile as above. `tools/regen_build_compare.py` builds the whole project; byte-match tool tests pass. Storage and call identities come from disassembly/relocation evidence, not encoded segment-34 contents. No raw byte verdict is recorded. Next: verify linked placement and remaining callers/callees.

## Write control geometry and flags (2026-11-12)

**Candidate:** `MAIN.0x00020799`. Write each control's Top, Left, Width, Height (two bytes each), Visible and Enabled (one byte each), skipping index 2. For nil slots 10/11 preserve the initialized zero temporaries instead of dereferencing. All six native calls resolve to the reviewed complete `33:0CBE` block-write helper. The var-file formal preserves the four argument bytes and the native near return; local I/W/B/C slots preserve the ten-byte frame. I/O checks stay disabled at the six transfers, matching the absence of an extra runtime check.

The unique source probe at segment 0 offset 003A in `g01writewindows-direct-forms` measures 325 bytes/131 instructions against 318/129 native, shape F1 0.969231. It copies the control pointer via AX/DX and reloads it for the first property read instead of retaining ES:DI, adding seven bytes and two instructions. Pointer-address and packed-record alternatives were measured too and did not remove this codegen gap. The six property offsets, transfer sizes, order, loop and conditional accesses agree. This is a behaviorally reviewed candidate, not a byte verdict. Whole build and byte-match tool tests pass. Next: recover the native retained-pointer code generation without changing storage or ABI.

## Draw the text insertion caret (2026-11-12)

**Candidate:** `MAIN.0x0002172F`. The native chain binds 24:19C0 (complete 23-byte forwarder, retf 8), runtime 33:15E7 short-string assignment (complete 36-byte helper), runtime 33:1716 Insert (complete 95-byte helper, retf 12), and GFX 6:23D3. Copy the record string to a local string, insert the code literal vertical bar at byte-index plus one, then render it; otherwise render the original field. Both complete runtime bodies were read directly because inventory discovery does not list their assembly-only entries. The two-byte code literal was checked as 01 7C in the actual probe; its code offset is excluded separately from far-call operands. The Pointer-plus-var signature retains eight argument bytes and has no reconstructed source callers.

Probe `g01draw172f-insert-forms`: 193-byte body, all native instructions; complete bytes agree except explicitly excluded the code-literal address and far-call operands at body offsets [16, 17, 18, 19, 46, 47, 48, 49, 51, 52, 77, 78, 79, 80, 130, 131, 132, 133, 185, 186, 187, 188]. Relative global offsets are checked too (for the dummy callback, against the actual linked published callback rather than the compact isolated probe). Same reference SHA-256 and Delphi 1 profile as above. `tools/regen_build_compare.py` builds the whole project; byte-match tool tests pass. Storage and call identities come from disassembly/relocation evidence, not encoded segment-34 contents. No raw byte verdict is recorded. Next: verify linked placement and remaining callers/callees.

## Initialize screen buffers and control pointers (2026-11-12)

**Candidate:** `MAIN.0x0002064A`. Allocate buffers of C8, A8 and 7E bytes, call the existing configuration and form initializers, then copy the seventeen native table entries (two nil entries at indices 10/11). All source views reuse MAP storage: 7342 is TileAnchorB+FC, and the four-byte 6FB4 pointer view covers the declared Word plus its adjacent two-byte Pad1822; it claims no new allocation or storage owner. The near 2:000E and far 2:0414 callee tails have no argument cleanup, matching their declarations. The allocation helper 33:0182 reads its Word size, invokes the allocator and returns DX:AX popping two. Every masked global displacement is checked for its relative difference, including the two words of each pointer.

Probe `g01initcontrols-direct-forms`: 283-byte body, all native instructions; complete bytes agree except explicitly excluded absolute global displacements and near/far-call operands at body offsets [7, 8, 9, 10, 12, 13, 16, 17, 22, 23, 24, 25, 27, 28, 31, 32, 36, 37, 38, 39, 41, 42, 45, 46, 48, 49, 51, 52, 53, 54, 56, 57, 60, 61, 63, 64, 67, 68, 70, 71, 74, 75, 77, 78, 81, 82, 84, 85, 88, 89, 91, 92, 95, 96, 98, 99, 102, 103, 105, 106, 109, 110, 112, 113, 116, 117, 119, 120, 123, 124, 126, 127, 130, 131, 133, 134, 137, 138, 140, 141, 144, 145, 147, 148, 151, 152, 154, 155, 158, 159, 161, 162, 165, 166, 168, 169, 172, 173, 175, 176, 179, 180, 182, 183, 186, 187, 189, 190, 193, 194, 198, 199, 201, 202, 206, 207, 209, 210, 212, 213, 216, 217, 219, 220, 223, 224, 226, 227, 230, 231, 233, 234, 237, 238, 240, 241, 244, 245, 247, 248, 251, 252, 254, 255, 258, 259, 261, 262, 265, 266, 268, 269, 272, 273, 275, 276, 279, 280]. Relative global offsets are checked too (for the dummy callback, against the actual linked published callback rather than the compact isolated probe). Same reference SHA-256 and Delphi 1 profile as above. `tools/regen_build_compare.py` builds the whole project; byte-match tool tests pass. Storage and call identities come from disassembly/relocation evidence, not encoded segment-34 contents. No raw byte verdict is recorded. Next: verify linked placement and remaining callers/callees.

## Load the fixed-width record table (2026-11-12)

**Candidate:** `MAIN.0x000236F8`. Accept a value short string (the same four-byte caller address footprint), assign and reset a text file, read exactly 41 lines, and Halt(0) on premature EOF as the native does. Parse twelve ten-character signed integers per line using StrToInt(Copy(S,1,10)), deleting each consumed field. Write offsets 00 through 2C of each existing 52-byte record; leave 30 untouched. Preserve the 402-hex frame including the copied parameter, file, ShortInt index, line and compiler Copy temporary. The actual probe parser target has the complete 81 native bytes of SysUtils 32:0795 outside its call operands. An I/O-check-enabled negative control emitted 20 extra bytes/four check calls; disabled checks recover all 943 native bytes outside relocated operands. No new storage or file-format assumptions are introduced.

Probe `g01loadrecords-io-off-forms`: 943-byte body, 354/354 instructions; complete bytes agree except explicitly excluded absolute global displacements and far-call operands at body offsets [40, 41, 42, 43, 51, 52, 53, 54, 73, 74, 75, 76, 97, 98, 99, 100, 102, 103, 104, 105, 111, 112, 113, 114, 132, 133, 134, 135, 137, 138, 139, 140, 155, 156, 177, 178, 179, 180, 198, 199, 200, 201, 203, 204, 205, 206, 221, 222, 244, 245, 246, 247, 265, 266, 267, 268, 270, 271, 272, 273, 288, 289, 311, 312, 313, 314, 332, 333, 334, 335, 337, 338, 339, 340, 355, 356, 378, 379, 380, 381, 399, 400, 401, 402, 404, 405, 406, 407, 422, 423, 445, 446, 447, 448, 466, 467, 468, 469, 471, 472, 473, 474, 489, 490, 512, 513, 514, 515, 533, 534, 535, 536, 538, 539, 540, 541, 556, 557, 579, 580, 581, 582, 600, 601, 602, 603, 605, 606, 607, 608, 623, 624, 646, 647, 648, 649, 667, 668, 669, 670, 672, 673, 674, 675, 690, 691, 713, 714, 715, 716, 734, 735, 736, 737, 739, 740, 741, 742, 757, 758, 780, 781, 782, 783, 801, 802, 803, 804, 806, 807, 808, 809, 824, 825, 847, 848, 849, 850, 868, 869, 870, 871, 873, 874, 875, 876, 891, 892, 914, 915, 916, 917, 935, 936, 937, 938]. Relative global offsets are checked too (for the dummy callback, against the actual linked published callback rather than the compact isolated probe). Same reference SHA-256 and Delphi 1 profile as above. `tools/regen_build_compare.py` builds the whole project; byte-match tool tests pass. Storage and call identities come from disassembly/relocation evidence, not encoded segment-34 contents. No raw byte verdict is recorded. Next: verify linked placement and remaining callers/callees.

## Switch building modes (2026-11-12)

**Candidate:** `MAIN.0x00022B60`. Check the unsigned low mode byte in ranges 9..15 and 17..20. If the build-form flag at receiver+1FE is set, reset the mode to 22, update flags and call BAUFEN 3:2C71; otherwise call 3:2B01 and the near mode helper 2:2B4C. Other modes reset to 22. Clear G634C after every branch. Complete 46-byte/368-byte BAUFEN callees were reviewed, as were the current-form field accesses and the 20-byte near mode helper. Its previously private empty declaration now explicitly retains the native Word parameter (ret 2); its body remains pending the logical 14E0 table owner.

Probe `g01switchbuild-direct-forms`, segment 0 offset 0056: native 100 bytes/35 instructions, source 108/37, F1 0.972222. Seg/Ofs preserve the existing foreign two-Word interfaces but reload the pointer once per call, adding eight bytes and two instructions. All branches, field offsets, constants, native callee identities and global views agree. This remains a behaviorally reviewed candidate with a codegen gap, not a raw verdict. Whole build and byte-match tool tests pass. Next: recover the receiver forwarding spelling once the foreign declarations are typed.

## Initialize the fixed-width event table (2026-11-12)

**Candidate:** `MAIN.0x00023AB4`. Clear the event counter G653A, allocate 854 hex bytes at the existing 6536 buffer cell, then read 41 rows of twelve ten-character signed integers from the native path expression G4DE2 plus the code literal ereignis.dat. This reuses the buffer extent and parsing established for 36F8; field 30 stays untouched. G4DE2 is used only as a read-only short-string address view, matching the native concat input; no allocation extent or new owner is claimed. The exact thirteen code-literal bytes (0C plus ereignis.dat) are checked in the probe, and all DS displacement differences are checked independently of that literal address. The 302-hex frame, no-argument return, disabled I/O checks and premature-EOF Halt(0) behavior are retained.

Probe `g01initrecords-raw-forms`: 961-byte body, 357/357 instructions; complete bytes agree except explicitly excluded absolute global displacements, the code-literal address and far-call operands at body offsets [7, 8, 10, 11, 16, 17, 18, 19, 21, 22, 25, 26, 40, 41, 45, 46, 47, 48, 50, 51, 55, 56, 57, 58, 60, 61, 62, 63, 71, 72, 73, 74, 93, 94, 95, 96, 117, 118, 119, 120, 122, 123, 124, 125, 131, 132, 133, 134, 152, 153, 154, 155, 157, 158, 159, 160, 175, 176, 197, 198, 199, 200, 218, 219, 220, 221, 223, 224, 225, 226, 241, 242, 264, 265, 266, 267, 285, 286, 287, 288, 290, 291, 292, 293, 308, 309, 331, 332, 333, 334, 352, 353, 354, 355, 357, 358, 359, 360, 375, 376, 398, 399, 400, 401, 419, 420, 421, 422, 424, 425, 426, 427, 442, 443, 465, 466, 467, 468, 486, 487, 488, 489, 491, 492, 493, 494, 509, 510, 532, 533, 534, 535, 553, 554, 555, 556, 558, 559, 560, 561, 576, 577, 599, 600, 601, 602, 620, 621, 622, 623, 625, 626, 627, 628, 643, 644, 666, 667, 668, 669, 687, 688, 689, 690, 692, 693, 694, 695, 710, 711, 733, 734, 735, 736, 754, 755, 756, 757, 759, 760, 761, 762, 777, 778, 800, 801, 802, 803, 821, 822, 823, 824, 826, 827, 828, 829, 844, 845, 867, 868, 869, 870, 888, 889, 890, 891, 893, 894, 895, 896, 911, 912, 934, 935, 936, 937, 955, 956, 957, 958]. Relative global offsets are checked too (for the dummy callback, against the actual linked published callback rather than the compact isolated probe). Same reference SHA-256 and Delphi 1 profile as above. `tools/regen_build_compare.py` builds the whole project; byte-match tool tests pass. Storage and call identities come from disassembly/relocation evidence, not encoded segment-34 contents. No raw byte verdict is recorded. Next: verify linked placement and remaining callers/callees.

## Preserve the native control receiver while saving (2026-11-12)

**Candidate:** `MAIN.0x00020799`. A compiler-managed with context, rather than an explicit local pointer assignment, explains the native hidden far-pointer slot at bp-A. The packed view contains only the observed Left/Top/Width/Height and Visible/Enabled fields, at their VCL offsets. This removes the previous extra copies/reload while preserving the exact six writes, nil-slot guards and loop. The prior 325-byte candidate is superseded by this complete 318-byte agreement; original six providers remain 33:0CBE. The no-with negative control and the complete source body were both measured.

Probe `g01writewindows-with-forms`: 318-byte body, 129/129 instructions; complete bytes agree except explicitly excluded absolute global displacements and far-call operands at body offsets [33, 34, 86, 87, 88, 89, 129, 130, 131, 132, 172, 173, 174, 175, 215, 216, 217, 218, 258, 259, 260, 261, 301, 302, 303, 304]. Relative global offsets are checked too (for the dummy callback, against the actual linked published callback rather than the compact isolated probe). Same reference SHA-256 and Delphi 1 profile as above. `tools/regen_build_compare.py` builds the whole project; byte-match tool tests pass. Storage and call identities come from disassembly/relocation evidence, not encoded segment-34 contents. No raw byte verdict is recorded. Next: verify linked placement and remaining callers/callees.

## Apply the paid record upgrade (2026-11-12)

**Candidate:** `MAIN.0x000219F1`. The original chains close all eight providers: SEG15 15:0191 (complete 84-byte Byte-to-LongInt funds reader), GFX 6:0EE7/0F19/0F53 (complete 50/58/58-byte positive clamp/max/min), SEG15 15:01E7 (complete 639-byte signed funds adjustment), GELD 14:1419 (complete 57-byte indexed counter update), ANIM 17:0153 (complete 207-byte effect allocator), and GFX 6:232D (complete 43-byte message selector). Their complete native bodies were reviewed.

Require funds >=5000, clamp the signed field at record+5 with the exact nested LongInt expressions and signed div 4/div 2, charge -5000, then update money/effects only for player 1; insufficient funds show message 14 only for player 1. The template index is an unsigned Byte with evidenced 20-byte stride at G7372. Record and template types are views, not new storage or allocation-size claims. A with context preserves the native hidden four-byte receiver slot. Correcting the formal to var plus Byte retains six caller bytes and affects no current reconstructed source caller.

Probe `g01upgrade19f1-with-forms`, segment 0 offset 00BA: 243 bytes/96 instructions versus native 241/95, F1 0.994764. The single extra XOR AH,AH widens the Byte player for the existing three-Word foreign 15:01E7 declaration; that callee reads only the low byte. Removing that extension gives complete instruction agreement, with every branch target matched by instruction identity and both DS cell differences closed (7372-6F04 = 46E). Absolute global addresses and far-call operands remain excluded. Whole build and byte-match tests pass; this is a behaviorally reviewed candidate, not a byte verdict. Next: verify typed foreign forwarding and linked placement.

## Read the native text configuration (2026-11-12)

**Candidate:** `MAIN.0x0002000E`. Read MoDatyp.dat from the existing read-only G4DE2 path view. Preserve skipped header lines, language case order E/A/F, Byte writes at 64BE/64BF/64C0, sixteen LongInt values at 64C2..64FE, the 10x10 signed Word grid through 6502, six key bytes indexed -1..4, and three button bytes indexed by ShortInt. All storage views stay within the existing MAP fields/padding; the native 64C0 Byte intentionally uses a Byte view of the current Word declaration. The frame is 208 hex, I/O checks are disabled, and the helper stays near with no arguments. The complete runtime character, integer, line-end and read-end helper paths were reviewed; ReadChar/ReadLong leave the file argument for the subsequent ReadLn/Read-end helper. An if-chain negative control compared the character from memory, while case recovers the native AL comparisons. The 1030-byte inventory extent includes following code-string bytes: the executable body ends at RET 03FD, giving 1008 bytes; those trailing strings are excluded explicitly rather than claimed as instructions. The exact twelve bytes 0B plus MoDatyp.dat are separately checked at both code-literal addresses.

Probe `g01initconfig-case-forms`: 1008 executable bytes, 333/333 instructions; complete bytes agree except explicitly excluded absolute global displacements, the checked code-literal address and far-call operands at body offsets [17, 18, 22, 23, 24, 25, 27, 28, 32, 33, 34, 35, 37, 38, 39, 40, 48, 49, 50, 51, 59, 60, 61, 62, 70, 71, 72, 73, 79, 80, 81, 82, 93, 94, 104, 105, 115, 116, 122, 123, 132, 133, 134, 135, 143, 144, 145, 146, 148, 149, 151, 152, 153, 154, 162, 163, 164, 165, 173, 174, 175, 176, 178, 179, 181, 182, 183, 184, 192, 193, 194, 195, 203, 204, 205, 206, 208, 209, 212, 213, 215, 216, 217, 218, 226, 227, 228, 229, 237, 238, 239, 240, 242, 243, 246, 247, 249, 250, 251, 252, 260, 261, 262, 263, 271, 272, 273, 274, 276, 277, 280, 281, 283, 284, 285, 286, 294, 295, 296, 297, 305, 306, 307, 308, 310, 311, 314, 315, 317, 318, 319, 320, 328, 329, 330, 331, 339, 340, 341, 342, 344, 345, 348, 349, 351, 352, 353, 354, 362, 363, 364, 365, 373, 374, 375, 376, 378, 379, 382, 383, 385, 386, 387, 388, 396, 397, 398, 399, 407, 408, 409, 410, 412, 413, 416, 417, 419, 420, 421, 422, 430, 431, 432, 433, 441, 442, 443, 444, 446, 447, 450, 451, 453, 454, 455, 456, 464, 465, 466, 467, 475, 476, 477, 478, 480, 481, 484, 485, 487, 488, 489, 490, 498, 499, 500, 501, 509, 510, 511, 512, 514, 515, 518, 519, 521, 522, 523, 524, 532, 533, 534, 535, 543, 544, 545, 546, 548, 549, 552, 553, 555, 556, 557, 558, 566, 567, 568, 569, 577, 578, 579, 580, 582, 583, 586, 587, 589, 590, 591, 592, 600, 601, 602, 603, 611, 612, 613, 614, 616, 617, 620, 621, 623, 624, 625, 626, 634, 635, 636, 637, 645, 646, 647, 648, 650, 651, 654, 655, 657, 658, 659, 660, 668, 669, 670, 671, 679, 680, 681, 682, 684, 685, 688, 689, 691, 692, 693, 694, 702, 703, 704, 705, 713, 714, 715, 716, 718, 719, 722, 723, 725, 726, 727, 728, 736, 737, 738, 739, 771, 772, 773, 774, 792, 793, 802, 803, 804, 805, 820, 821, 822, 823, 838, 839, 840, 841, 849, 850, 851, 852, 854, 855, 857, 858, 859, 860, 868, 869, 870, 871, 891, 892, 893, 894, 901, 902, 904, 905, 906, 907, 922, 923, 924, 925, 933, 934, 935, 936, 955, 956, 957, 958, 970, 971, 973, 974, 975, 976, 991, 992, 993, 994, 1002, 1003, 1004, 1005]. Relative global offsets are checked too (for the dummy callback, against the actual linked published callback rather than the compact isolated probe). Same reference SHA-256 and Delphi 1 profile as above. `tools/regen_build_compare.py` builds the whole project; byte-match tool tests pass. Storage and call identities come from disassembly/relocation evidence, not encoded segment-34 contents. No raw byte verdict is recorded. Next: verify linked placement and remaining callers/callees.

## Write the native map buffers (2026-11-12)

**Candidate:** `MAIN.0x00000243`. Write seven 63001-byte buffers at MAP.Map0 through G5518, the 15876-byte G5524 buffer, the 63252-byte HalfMap buffer, and the two-byte W552C count, in native order. All ten original atype-2 call chains bind the already reviewed complete System 33:0CBE block-write helper. The existing four raw argument bytes become a var-file formal without changing stack cleanup. I/O checks remain disabled around the ten writes. No global allocation or extra serialization record is introduced; each pointer/count is read directly from native code and its relative MAP address is checked in the probe.

Probe `g01writemaps-direct-forms`: 235-byte body, 114/114 instructions; complete bytes agree except explicitly excluded absolute global displacements and far-call operands at body offsets [10, 11, 22, 23, 24, 25, 33, 34, 45, 46, 47, 48, 56, 57, 68, 69, 70, 71, 79, 80, 91, 92, 93, 94, 102, 103, 114, 115, 116, 117, 125, 126, 137, 138, 139, 140, 148, 149, 160, 161, 162, 163, 171, 172, 183, 184, 185, 186, 194, 195, 206, 207, 208, 209, 216, 217, 227, 228, 229, 230]. Relative global offsets are checked too (for the dummy callback, against the actual linked published callback rather than the compact isolated probe). Same reference SHA-256 and Delphi 1 profile as above. `tools/regen_build_compare.py` builds the whole project; byte-match tool tests pass. Storage and call identities come from disassembly/relocation evidence, not encoded segment-34 contents. No raw byte verdict is recorded. Next: verify linked placement and remaining callers/callees.

## Account stock library declarations separately (2026-11-12)

The final full check exposed a status-generator assumption: every bound source path was indexed as a generated Pascal unit. The three reviewed stock WinProcs declarations live in a metadata-only header, so the old report raised KeyError and the binding test required missing address anchors. Added those three anchors and classified LIBRARY rows in a separate report count, excluding them from game candidate/stub counts while retaining the total native count. The identification header is included in the status source hash; it still provides no replacement implementation.

`PYTHONPATH=tools uv run --frozen python -m unittest test_project.TestProject.test_status_accounts_library_rows_separately` rejects the old report with KeyError. After the fix, that regression and `test_native_bindings_resolve_to_committed_pascal_definitions` both pass; ruff and `tools/gen_rebrew_functions.py --check` pass. Negative/positive receipts: `.scratch/library-status-negative.log` and `.scratch/library-status-positive.log`. STATUS artifacts remain deliberately uncommitted for integration regeneration.

## Dispatch the selected mode (2026-11-12)

**Candidate:** `MAIN.0x00022C8B`, 798 native bytes/253 instructions. Preserve both 23-arm case tables, signed selector conversion, the flag-dependent close/open paths, and all mode/coordinate writes. Native constructor segment relocations prove the class references are code-segment `8:394A` (TPauseform) and `12:0022` (TOptionenform), not DGROUP addresses. Their length-prefixed names occur at VMT+7C, independently of the iterated-data problem. Both original case tables at 2C2F/2C5D were read directly from code and compared by destination instruction identity. The private near 2:2BE1 forward declaration now retains its observed Word argument and near ret 2; its data-dependent body remains pending.

Probe `g01toggle2c8b-signed-forms`, segment 0 offset 0296: 858 bytes/268 instructions, F1 0.971209. Fifteen repeated LES loads arise from Seg/Ofs forwarding through existing foreign two-Word declarations, adding sixty bytes. Removing only those redundant receiver reloads gives complete instruction agreement, including every branch, both 23-entry case tables, relative global displacements, and both constructor class identities. Receipt: `.scratch/toggle-measure.json`, assertion command `uv run --frozen python .scratch/check-toggle.py`. The source reuses MAP's pointer cells and a four-byte view of P6348; no new allocation or global is introduced. Whole build and byte-match tests pass. This is a behaviorally reviewed candidate with a codegen gap, not a raw linked verdict. Next: type the foreign receiver declarations and verify linked placement.

## Restore the start screen (2026-11-12)

**Candidate:** `MAIN.0x000225DC`, 270 native bytes/96 instructions. Load the path at 50BC plus Last.map, hide control indices 0..16 except 10/11, refresh the background, run the three native reset helpers, set MusikMediaPlayer.FileName from 4F06 plus holiday.mid, open/play it, enable the background, create TStartform, initialize/show it and enable it. Native segment relocation at 26B5 selects code segment 11, so class `11:0022` is TStartform; its length-prefixed name at VMT+7C is checked directly in code. These class references do not depend on encoded DGROUP data. Native path assignment at 0:18F1 caps the path at 90 hex characters, supporting the read-only string[144] views within TileAnchorA and Pad4E8C.

The complete 452-byte native HAUS 9:2BAE copies a value short string from its four argument bytes. Its foreign placeholder still declares two Words. A local four-byte callable view supplies the verified string ABI without changing that unit or adding global storage. The probe proves the far address targets the intended procedure and emits an indirect far call. A direct constant typecast was rejected by Delphi 1; an explicit local filename variant measured 294 bytes with a 202-hex frame. The retained callable view measures **284 bytes/101 instructions**, F1 **0.964467**, frame **106 hex versus native 102** (four extra stack bytes), in `g01reset25dc-abi-view-forms` at segment 0 offset 0144. It adds the four address-setup instructions and one redundant LES from the existing start-form two-Word forwarding; the indirect call replaces one direct call.

After accounting for those changes and the four-byte temporary-slot shift, every retained instruction, branch, relative global address, both code literals and the constructor class agree. The actual stock Refresh target is raw-identical over all 19 bytes; Open and Play agree over their complete 776/394-byte bodies outside 76/24 address bytes respectively (far calls, globals, code labels and far class-reference operands). Private field offsets stay included. Assertion receipt: `.scratch/reset-measure.json`; command `uv run --frozen python .scratch/check-reset.py`. Whole build and byte-match tool tests pass. No linked byte verdict is claimed. Next: type the foreign filename/receiver declarations and remove the local ABI view.

## Return the native Boolean at 14C1 (2026-11-12)

**Candidate:** `MAIN.0x000214C1`. The complete 64-byte native `24:0958` returns Boolean AL and pops twelve argument bytes. The caller conditionally plays its original sound, returns True, otherwise returns False. The source formal is now four Words plus var (same twelve caller bytes) with a Boolean return. No reconstructed caller currently names it. The foreign placeholder still declares a procedure; a local four-byte callable view carries the independently reviewed native return ABI without editing that unit or inventing a value. Its source provider remains an unrecovered placeholder, so this is a caller-level candidate under the evidenced native callee contract.

Probe `g01bool14c1-abi-view-forms` at segment 0 offset 0048 measures 64 bytes/23 instructions versus native 54/19, F1 0.809524. The local address view adds four setup instructions and four stack bytes (frame 6 instead of 2); an indirect far call replaces the direct call. After those changes are accounted for, every retained instruction and branch agrees, including argument offsets, AL consumption, result slot, sound constant and retf 12. The code-segment relocation of the callable address and far twelve-byte cleanup are checked. Whole build and matching-tool tests pass. No linked byte verdict is claimed. Next: replace the local ABI view once the foreign function declaration/body is recovered.

## Return the native Boolean at 14F7 (2026-11-12)

**Candidate:** `MAIN.0x000214F7`. The complete 83-byte native `24:0998` returns Boolean AL and pops twelve argument bytes. The caller conditionally plays its original sound, returns True, otherwise returns False. The source formal is now four Words plus var (same twelve caller bytes) with a Boolean return. No reconstructed caller currently names it. The foreign placeholder still declares a procedure; a local four-byte callable view carries the independently reviewed native return ABI without editing that unit or inventing a value. Its source provider remains an unrecovered placeholder, so this is a caller-level candidate under the evidenced native callee contract.

Probe `g01bool14f7-abi-view-forms` at segment 0 offset 0048 measures 64 bytes/23 instructions versus native 54/19, F1 0.809524. The local address view adds four setup instructions and four stack bytes (frame 6 instead of 2); an indirect far call replaces the direct call. After those changes are accounted for, every retained instruction and branch agrees, including argument offsets, AL consumption, result slot, sound constant and retf 12. The code-segment relocation of the callable address and far twelve-byte cleanup are checked. Whole build and matching-tool tests pass. No linked byte verdict is claimed. Next: replace the local ABI view once the foreign function declaration/body is recovered.

## Use the actor pointer returned by the lookup (2026-11-12)

**Candidate:** `MAIN.0x00021129`. The complete 108-byte native SCHLUSS 13:2591 walks the linked list at 6F0C/6F0E, compares the unsigned Word selector to each signed node ID, follows the pointer at node+360 and returns the matching pointer or nil in DX:AX, popping two bytes. This is a pointer return, not a numeric counter. A local callable view supplies that evidenced return contract over the foreign placeholder declaration. Preserve the original unguarded Word increment at result+354, tile value 12, change callback, unsigned Word scale at Sel10Board+CC, low-byte truncation into G5510, and both redraw calls. Record types are address views and make no allocation-size claim.

Probe `g01pointer1129-abi-view-forms`, segment 0 offset 0066: **174 bytes/57 instructions versus native 164/53**, F1 **0.927273**. The local far address adds four setup instructions/four stack bytes; the indirect call saves two instruction bytes against a direct far call. After accounting for those changes, all 53 retained instructions agree, including argument order, DX:AX capture in the original bp-4 pointer slot, field offsets, arithmetic, return cleanup and all relative globals. Receipt `.scratch/pointer-measure.json`; assertion command `uv run --frozen python .scratch/check-pointer.py`. Whole build and matching-tool tests pass. The foreign source callee remains a placeholder; this verifies the caller under its native contract, not whole-game behavior or a linked byte verdict. Next: type/recover that callee and remove the local ABI view.

## Apply the native record charge (2026-11-13)

**Candidate:** `MAIN.0x00021931`. The complete 86-byte ABRECHNE 1:0660 consumes two unsigned Bytes and returns LongInt DX:AX: `(127 - second byte) * L64C2 * LongInt table entry at G736E[first byte * 16] / 1000`, with the native wrapped arithmetic. Preserve all four price evaluations, their order relative to the funds reader, the negative charge, player-1 counter/effect calls, and final Byte store 7F at receiver+7. The receiver has unsigned bytes at 0/7 and a LongInt at 3; names remain physical. The complete funds/charge/counter/effect/message callees were reviewed as recorded above.

Three local four-byte callable views express the reviewed native price, charge and effect ABIs over existing foreign placeholders. They introduce no global, allocation, replacement provider or invented return value. Their assigned code addresses, far relocations, argument cleanups 4/6/8 and invocation order are checked. The foreign price implementation remains a placeholder; this is a caller-level reconstruction under its native contract. The var-plus-Byte formal retains six caller bytes and has no reconstructed source callers.

Probe `g01cost1931-order-forms`, segment 0 offset 0073: **213 bytes/85 instructions versus native 192/74**, shape F1 **0.742138**. The three addresses cost twelve setup instructions/twelve stack bytes (frame 10 hex versus 4), six indirect far calls replace direct calls, and their shorter encodings let one conditional become a short JL instead of JGE plus JMP. After accounting for exactly those changes and the hidden receiver-slot shift, every retained operation and branch agrees. Cost calls remain in their original four positions. A rejecting comparison-spelling control evaluated funds before cost; the retained spelling preserves native cost-before-funds evaluation. Receipt `.scratch/cost-measure.json`; command `uv run --frozen python .scratch/check-cost.py`. Whole build and byte-match tool tests pass. No linked byte verdict is claimed. Next: type the foreign declarations and remove the local callable views.

## Lane completion audit (2026-11-13)

### Claim and confidence

The initial 79 empty definitions in DATEN, THINTERG and TDUMMYFO now reconcile as **52 recovered caller/procedure bodies, three stock-library identities, three native empty routines, and 21 concrete blockers**. There are no remaining TDUMMYFO stubs. Of the 52 recovered bodies, 37 have complete probe agreement outside the explicitly documented address operands; 15 retain measured codegen/ABI differences. These are source candidates, not stored linked EXACT/RELOC verdicts. Callers with local callable views rely on the independently reviewed native callee contracts; several foreign source providers remain placeholders.

### Inputs

- Reference: original/holiday.exe, SHA-256 `dfdfe07f7cc34cc1717c1a1419f2ab773a13d074e8bbcb0d33659c3e6575dd07`.
- Generator and source: tools/gen_tree.py plus src/main/DATEN.PAS, THINTERG.PAS and TDUMMYFO.PAS on work/hd-g01. Complete native inventory extents are listed below; inline code literals are not claimed as executable instructions.
- Compiler: pinned Rebrew 6.32.1 / rebrew/delphi:1.0-win16, configured project switches and explicit `-$S-` for isolated probes. All Python/tool commands use `uv run --frozen`.

### Evidence

The read-only iteration-record check consumes all **11,641 encoded bytes** in zero-based segment 34 (NE flags 3417, iteration bit set), across **257 records**, producing **19,074 logical bytes**. The current generated DataVal header still advertises 23 chunks/11,641 bytes. Encoded offsets therefore are not logical storage identities. The checked logical cells 0062, 0067, 00A0, 1320, 1334, 133C, 147A and 14E0 differ from their same-offset encoded bytes. More strongly, logical 0062, 00A0 and 1334 originate from payload bytes shared by 12, 11 and 10 independently expanded logical bytes respectively: aliasing an encoded payload cannot preserve independent mutable state. Receipts: `.scratch/lane-logical-data-review.json` and `.scratch/logical-cell-map.json`; the `uv run --frozen python` read-only checks use the existing Image loader plus the NE repeat-count/size records. No loader or DataVal file was changed.

The shared block-I/O, flag/receiver helpers and relevant foreign return callees were read before classifying this frontier. Their argument/return contracts are resolved where used; the blockers below are the missing correct logical storage owner/extent, rather than an uninvestigated callee signature. Supplying another allocation or mapping independent logical cells onto shared encoded bytes would change native behavior. Repairing the loader/data generator is owned outside this unit lane.

| Native identity | Inventory bytes | Concrete blocker |
| --- | ---: | --- |
| `0:0043` | 512 | Program startup: module setup, Application title/CreateForm/Run. Entry ownership belongs in HOLIDAY.DPR; duplicating it as a form-unit root would misrepresent startup. |
| `0:0C6A` | 2364 | Logical DS 0067, 009E, 0054 and later serialized cells; correct expanded DataVal owner/type view unavailable in this lane. |
| `0:17BC` | 1759 | Logical DS 0062 Byte flag; correct expanded DataVal owner/type view unavailable in this lane. |
| `0:2241` | 19 | Logical DS 00A0 Byte guard; correct expanded DataVal owner/type view unavailable in this lane. |
| `0:2254` | 103 | Logical DS 1320 Byte guard/reset; correct expanded DataVal owner/type view unavailable in this lane. |
| `0:2466` | 5330 | Logical DS 1330/1332 LongInt; 0065/006E/1478/1479 flags; correct expanded DataVal owner/type view unavailable in this lane. |
| `2:0414` | 566 | Logical DS [DI+147A] Word table; correct expanded DataVal owner/type view unavailable in this lane. |
| `2:08D7` | 555 | Logical DS [DI+148E] Byte mask table; correct expanded DataVal owner/type view unavailable in this lane. |
| `2:0B02` | 586 | Logical DS 133C/1478/1479/1334 serialized spans; correct expanded DataVal owner/type view unavailable in this lane. |
| `2:0D4C` | 586 | Logical DS 133C/1478/1479/1334 serialized spans; correct expanded DataVal owner/type view unavailable in this lane. |
| `2:0F96` | 20 | Logical DS 1334/133C/133E Byte stores; correct expanded DataVal owner/type view unavailable in this lane. |
| `2:0FAA` | 383 | Logical DS 133C Byte guard; 008C Word mode; correct expanded DataVal owner/type view unavailable in this lane. |
| `2:129E` | 404 | Logical DS [DI+13B8] Byte mask table; correct expanded DataVal owner/type view unavailable in this lane. |
| `2:1AE2` | 420 | Logical DS [DI+1418] Byte mask table; correct expanded DataVal owner/type view unavailable in this lane. |
| `2:2493` | 186 | Logical DS [DI+1341] and [DI+134C] Byte tables; correct expanded DataVal owner/type view unavailable in this lane. |
| `2:254D` | 122 | Logical DS 007C and 133E Byte stores; correct expanded DataVal owner/type view unavailable in this lane. |
| `2:26FA` | 294 | Logical DS 005B/0072 Byte guards; correct expanded DataVal owner/type view unavailable in this lane. |
| `2:2820` | 336 | Logical DS 005B/0072 Byte guards; correct expanded DataVal owner/type view unavailable in this lane. |
| `2:2B4C` | 20 | Logical DS [DI+14E0] Byte table; correct expanded DataVal owner/type view unavailable in this lane. |
| `2:2BE1` | 63 | Logical DS [DI+14F2] Byte table; correct expanded DataVal owner/type view unavailable in this lane. |
| `2:3084` | 1652 | Logical DS 0065 and independent 0086/0087/0088 flags; correct expanded DataVal owner/type view unavailable in this lane. |

The three deliberately empty routines are 0:1E9B (5 bytes), 0:3AFF (7) and 0:3B06 (7). An isolated program retains all three through explicit calls; the actual call targets have all **19 raw bytes identical** to those native bodies, including no-argument versus four-byte cleanup. Probe: `g01nativeempties-direct-forms`; no application root was added and no linked verdict is recorded.

The final source/metadata audit asserts that every remaining empty definition is either one of those three native empties or one of the 21 entries above. Receipt `.scratch/lane-final-audit.json` reconciles 59→15 DATEN, 19→9 THINTERG and 1→0 TDUMMYFO empty definitions. All 21 blockers were written through `rebrew blocker set`, using the locked metadata owner; receipts are in `.scratch/lane-blocker-writes.log`.

### Interpretation and next action

The code-segment VMTs for pause/options/start forms and the foreign Pointer/Boolean/LongInt returns were resolved and their callers committed; they are not data-loader blockers. Expand and regenerate the canonical logical data owner in its owning lane, then resume the twenty data-dependent rows. Handle 0:0043 with the program entry source. Keep the three native empty bodies empty. Do not promote probe agreements, callable-view comparisons or library origin into raw linked game progress.

### Final validation receipt (2026-11-13)

The latest whole build produced bin/main/HOLIDAY.EXE through the locked regeneration/build/NE-comparison flow. The full file remains different from the reference. An import audit using the existing NE loader and relocation APIs finds 224 rebuilt ordinal imports versus 241 native, **no extra imports**, and seventeen missing imports from the incomplete program (`.scratch/final-import-audit.json`). This is an import-set comparison, not byte equality.

With STATUS artifacts regenerated locally, `make check` runs **133 tests**, with **seven failures and one skip**. An exact comparison of failure identifiers against the unchanged baseline receipt confirms all seven are pre-existing: the build-menu keyboard helper; TKompassform.FormKeyDown; TFernseher.FormHide; flag refresh 2:2ADE and 2:2AF5; and sound 20:2453 and 20:254F. No new failure remains. Receipt `.scratch/g01-final-check-verified.log` is compared with `.scratch/baseline-native.log`. The status regression also exposed a missing scope label when no build measurement exists; that label now renders in both branches and its regression passes.

Ruff, all six project tests, metadata freshness (1304 identities), form freshness (23 layouts), documentation checks (27 pages) and whitespace checks pass. The procedure-specific byte-match tool tests and assertion receipts are recorded per body above. STATUS.md/status.json are restored before the final commit as requested; their integration regeneration remains deliberate. Gameplay and raw linked per-function equality were not verified.

`uv run --frozen python tools/byte_match.py --target 24:0x04ed --source
.scratch/probe04ed.pas --tag g04-04ed --call 'Run(nil,B);'`: complete candidate
101 bytes, 37/37 normalized instructions, shape F1 1.00, raw prefix 10/101.
Call operands differ; no raw-equality claim. Whole build and fifteen
patch-generator tests pass. Metadata refreshed through its writer. Same
reference SHA-256 as preceding receipts.

### State-dependent square transfer, 24:05d6

**Candidate, measured:** complete 144-byte extent, 52/52 normalized instructions
(shape F1 1.00), raw prefix 10/144 in the Forms -$S- probe. Command:
`uv run --frozen python tools/byte_match.py --target 24:0x05d6 --source
.scratch/probe05D6.pas --tag g04-05d6 --call 'Run(nil,B);'`.
The byte at +10f selects bitmap-reference pointers at +114 or +110, then the
same VCL accessors and GDI BitBlt established for 011d/04ed are used.
The native pushes +6 twice for width and height; source retains this square
extent rather than substituting the +4 field. A packed local absolute view
keeps its offsets, no storage allocation, and the far retf8 ABI. Whole build
succeeds; fifteen patch-generator tests pass; metadata refreshed. Call operands
remain different, so this is not raw equality. Same reference hash as above.

### State-dependent rectangular transfer, 24:08cb

**Candidate, measured:** same stock VCL/GDI call family as 05d6, but byte +0b
selects bitmap-reference pointers +10/+0c, and transfer dimensions are +4/+6.
The packed local absolute view keeps those distinct layouts separate. Native
and candidate complete extents are 141 bytes / 52 normalized instructions;
shape F1 1.00, raw prefix 10/141, Forms -$S-. Command: `uv run --frozen python
tools/byte_match.py --target 24:0x08cb --source .scratch/probe08CB.pas --tag
g04-08cb --call 'Run(nil,B);'`. Call operand differences remain; not raw equality.
Whole build and fifteen patch-generator tests pass; metadata refreshed. Same
reference SHA-256 as prior receipts.

### Two-layer percentage transfer, 24:01dc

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

### Context forwarding hook, 24:19c0

**Candidate, measured:** complete native/candidate extent 23 bytes, ten
normalized instructions, shape F1 1.00, raw prefix 15/23. `uv run --frozen
python tools/byte_match.py --target 24:0x19c0 --source .scratch/probe19c0.pas
--tag g04-19c0 --call 'Run(nil,B);'`. The native fixup resolves the direct call
to 24:0116, whose complete seven-byte no-op body and retf8 were inspected.
Both declarations now express one Pointer context followed by an untyped var
receiver; the receiver forwards with LES/push ES/push DI. No other source
callers use the old four-Word declaration. Retains the call even though the
callee does nothing. Only the direct-call operand differs in the probe.
Whole build and fifteen patch-generator tests pass; metadata refreshed. No raw
or linked verdict is claimed. Same reference hash as the preceding receipts.

### Auction string-pool disposal, 5:24f1

**Candidate, measured:** the native allocation/free pair is 5:2449 GetMem($174)
and 5:24f1 FreeMem($174). Allocation writes twelve string[30] cells at stride
$1f through DS:65b0, including cell nine read by Timer3. Runtime 33:019c was
read through its pointer/size stack loads and retf6: actual FreeMem, not object
Free. S5 is a zero-storage local absolute view of MAP.Pad653E, with Texts at
+72 (DS:65b0); its type is pointer to twelve string[30] cells. No duplicate
global or allocation is added. Native does not clear the freed pointer.

`.scratch/auction-24f1-r4.log`, generated with `uv run --frozen python
.scratch/auction-byte_match.py --target 5:0x24f1 --source
.scratch/auction-24f1.pas --tag 24f1-r4 --call Run --dcc-args='-$S-'`, records
complete 21-byte native/candidate bodies, 8/8 normalized instructions, raw
prefix 5/21. Independent `.scratch/auction-check-probes.py` compares the whole
bound extent and masks only the evidenced DS displacement and direct call
operand; no remaining byte differs. These are isolated call/data layout
exclusions, not raw equality or a main-link placement claim. Whole build and
fifteen patch-generator tests pass; managed metadata refreshed. Same reference
hash as the shared-loader receipt.

### Complete-chain census regression update

The complete map exposes 969 of the same 1973 native chains, versus 773 with
the old map. Unknown sibling classifications fall from 203 to 23 and strict
split pairs from 40 to 20. Updated only the stale census expectations in
`test_emit_chains.py`; emission code and its independent word/offset assertions
are unchanged. All three focused tests pass (139.574s). The 134-test broad run
before this expectation refresh had the seven native baseline failures, expected
status-freshness failure, and this stale-census failure; the latter is now
resolved by the focused run. No byte assertion was removed or widened.

### Whole-object enable dispatch, 24:00ba

**Candidate, measured:** complete 42-byte native/free candidate bodies, 17
instructions. The receiver itself has four signed rectangle words and Enabled
at +8, followed by its near VMT word at +9. Calling a nested object at +9 was
wrong. A local absolute `TNative24View` over the existing untyped var receiver
now invokes slot +14 with only context plus the whole Self, then canonical
004d sets Enabled. The actual VMT/callee signatures were read from expanded
logical DGROUP tables and their target bodies; the five common slots are
+08(), +0c(context), +10(context,var bitmap), +14(context), +18(context,var bitmap).

Delphi 1 rejects abstract virtual methods on old objects. The compiler view
therefore has concrete, addressless forwarding support implementations pointing
to existing canonical free entries, and is explicitly never instantiated.
It creates no storage or new native identity. Its support methods and VMT are
smart-linked away in a view-only probe: 57 emitted bytes are exactly the
15-byte flag setter plus 42-byte enable body. No duplicate native body is emitted.
This limit must be revisited before any construction of that support type.

`.scratch/g04-object-abstract/concrete-results.json` and the same-invocation map/probe source
record the complete comparison; `.scratch/seg24-object-probe.md` records all
commands and layouts. The only excluded bytes are the direct flag-call operand;
no field, indirect-call slot, stack argument, branch displacement or return byte
is masked. A control changing flag offset +8 to +9 fails the same comparison.
Whole build and fifteen patch-generator tests pass; metadata refreshed.
No raw or main-link equality is claimed. Same reference hash as prior receipts.

### Sabotage window bitmap disposal, 5:35ee

**Candidate, measured:** the actual published `TSabowin.FormHide` now calls
sound command $0e and frees the TBitmap references at DS:65c4 and DS:65cc.
Their constructors at 5:34f7/3535, stored AX:DX words, Canvas readers in
33d0/2c62 and this native destructor chain independently fix object type and
four-byte extents. The local C5 alias uses existing MAP.Pad65C0 storage;
TObject.Free is the inspected 33:20c4 nil-guard/destructor dispatch, not FreeMem.
Unused Sender and Self retain the existing event ABI and retf8.

Isolated `.scratch/auction-35ee-r4.log`: complete 36-byte bodies, 14/14
normalized instructions, raw prefix 6/36. `.scratch/auction-check-probes.py`
confirms every byte outside direct call operands and named DS displacements;
no fields/branches/cleanup are excluded. Main build and fifteen patch-generator
tests pass; metadata marks the published handler as candidate. No raw equality
or complete-gameplay claim. Same reference hash as preceding receipts.

### Whole-object disable dispatch, 24:00e4

**Candidate, measured:** complete 50-byte native/free body, 21 instructions,
all bytes agree outside the direct call operand in the isolated object probe
(`.scratch/g04-object/measure.py`, native 24:00e4 versus bound DisableBody).
Context is one Pointer; backing bitmap is a var TBitmap; receiver is an untyped
var viewed as the complete object, not its +9 subobject. If Enabled is nonzero,
slot +18 receives context, bitmap address and whole Self exactly once; canonical
005c then clears Enabled unconditionally. No field or indirect operand was
masked. The addressless Slot10 forwarding support now calls the canonical typed
entry, replacing its old word-splitting bridge. No other source caller used the
old all-Word declaration. Whole build and fifteen patch-generator tests pass;
metadata refreshed. No raw/main-link equality is claimed. Same reference hash
as prior receipts; support object remains a non-instantiated view.

### Auction allocation cleanup, 5:38f8

**Candidate, measured:** five actual FreeMem calls: DS:7356/735a/735e each
$100 bytes, existing G65BC $13c2 bytes, and DS:65d2 $2a bytes. Their allocator
sites in 5:361f and subsequent stride-$232/string-$15 users establish the same
extents; the three $100 cells alias MAP.Pad734E, and DS:65d2 aliases Pad65C0.
No new global owns their bytes and no pointer is zeroed after free.

`.scratch/auction-38f8-r4.log` and `.scratch/auction-check-probes.py` establish
complete native/candidate 84-byte bodies, 24/24 normalized instructions, raw
prefix 5/84, with only bound DS addresses and direct call operands excluded in
the strict byte check. Runtime 33:019c is the inspected FreeMem helper.
Whole build and fifteen patch-generator tests pass; metadata refreshed. No raw
or linked equality is claimed. Same reference SHA-256 as preceding receipts.

### Compiler string insertion protocol, 24:1cc1

**Candidate corrected:** the previous body called empty ordinary Far16E9 and
Far1716B wrappers and did not perform insertion. Read actual System callees:
33:16e9 writes a length-one string to the supplied temporary, then `retf 2`
consumes only the character, deliberately leaving the four-byte temporary
address on the stack. 33:1716 is Insert: source at bp+e, destination at bp+a,
maximum length at bp+8, position at bp+6, retf12. Ordinary wrappers with their
previous declarations cannot preserve that implicit cross-call stack protocol.

The canonical body now uses `Insert(Char(A0), R.S, R.Cursor)` after the native
length/capacity guard and cursor increment. Local R is a packed absolute view of
the existing var receiver: string at +11, cursor +111, capacity +112. The
compiler creates the one implicit 256-byte char-to-string temporary. Both
unused empty far wrappers were removed from SEG24; GFX's separate legacy
wrappers were left to its owner.

`uv run --frozen python tools/byte_match.py --target 24:0x1cc1 --source
.scratch/probe1cc1.pas --tag g04-1cc1 --call 'Run(65,B);'`: 24/24 normalized
instructions, shape F1 1.00, raw prefix 34/70. The inventory has 69 physical
bytes; the final retf6 immediate extends one byte into the declared zero-filled
segment tail, so the complete instruction comparison is **70 bytes** on both
sides. Far-call operands differ; no raw equality is claimed. Whole build and
fifteen patch-generator tests pass. Same reference hash as preceding receipts.
This repairs an existing candidate needed by the pending keyboard handler; it
is not counted as another initially empty stub.

### Guarded toggle reset, 24:06fe

**Candidate, measured:** native 39 bytes / 14
instructions; isolated candidate 40 bytes / 13
instructions, bound by its same-invocation detailed map at 0:02f2.
The complete suffix is raw-identical. The only difference is ENTER reserving four unused frame bytes instead of PUSH BP/MOV BP,SP; not a byte match.

Source and assertions: `.scratch/g04-next/SEG24.PAS`, `NEXTPRB.DPR`,
`results.json`, `measure.py`, `validate.py`; DCC `-B -$S- -GD`, probe SHA-256
`1c949b784027da591e94e99b79fc2951b843a7ac4938abd5875b9336149d4e8c`.
Validation checks complete extents and cleanup, actual canonical 006B/005C
direct-callee bindings, rejects a wrong-slot control, and verifies no support
method/VMT code is emitted. Native receiver-family fields and virtual slots
were independently read from their own callees and expanded DGROUP tables.
Only non-instantiated typed views and canonical native entries are used; no
new allocation, storage owner, guessed callee or main-program root is added.
Whole build and fifteen patch-generator tests pass; metadata refreshed.
No main-link equality or managed EXACT/RELOC verdict is claimed.
Same reference SHA-256 as the preceding shared-loader receipt.

### Toggle activation, 24:06c7

**Candidate, measured:** native 55 bytes / 22
instructions; isolated candidate 55 bytes / 22
instructions, bound by its same-invocation detailed map at 0:02bb.
All 55 raw body bytes agree in the isolated probe; no operands excluded.

Source and assertions: `.scratch/g04-next/SEG24.PAS`, `NEXTPRB.DPR`,
`results.json`, `measure.py`, `validate.py`; DCC `-B -$S- -GD`, probe SHA-256
`1c949b784027da591e94e99b79fc2951b843a7ac4938abd5875b9336149d4e8c`.
Validation checks complete extents and cleanup, actual canonical 006B/005C
direct-callee bindings, rejects a wrong-slot control, and verifies no support
method/VMT code is emitted. Native receiver-family fields and virtual slots
were independently read from their own callees and expanded DGROUP tables.
Only non-instantiated typed views and canonical native entries are used; no
new allocation, storage owner, guessed callee or main-program root is added.
Whole build and fifteen patch-generator tests pass; metadata refreshed.
No main-link equality or managed EXACT/RELOC verdict is claimed.
Same reference SHA-256 as the preceding shared-loader receipt.

### Button press, 24:0958

**Candidate, measured:** native 64 bytes / 23
instructions; isolated candidate 64 bytes / 23
instructions, bound by its same-invocation detailed map at 0:03be.
Every byte outside the explicitly recorded direct far-call operands agrees; no fields, virtual slots, stack arguments or branches are excluded.

Source and assertions: `.scratch/g04-next/SEG24.PAS`, `NEXTPRB.DPR`,
`results.json`, `measure.py`, `validate.py`; DCC `-B -$S- -GD`, probe SHA-256
`1c949b784027da591e94e99b79fc2951b843a7ac4938abd5875b9336149d4e8c`.
Validation checks complete extents and cleanup, actual canonical 006B/005C
direct-callee bindings, rejects a wrong-slot control, and verifies no support
method/VMT code is emitted. Native receiver-family fields and virtual slots
were independently read from their own callees and expanded DGROUP tables.
Only non-instantiated typed views and canonical native entries are used; no
new allocation, storage owner, guessed callee or main-program root is added.
Whole build and fifteen patch-generator tests pass; metadata refreshed.
No main-link equality or managed EXACT/RELOC verdict is claimed.
Same reference SHA-256 as the preceding shared-loader receipt.

### Toggle inversion, 24:07fa

**Candidate, measured:** native 65 bytes / 26
instructions; isolated candidate 65 bytes / 26
instructions, bound by its same-invocation detailed map at 0:037d.
All 65 raw body bytes agree in the isolated probe; no operands excluded.

Source and assertions: `.scratch/g04-next/SEG24.PAS`, `NEXTPRB.DPR`,
`results.json`, `measure.py`, `validate.py`; DCC `-B -$S- -GD`, probe SHA-256
`1c949b784027da591e94e99b79fc2951b843a7ac4938abd5875b9336149d4e8c`.
Validation checks complete extents and cleanup, actual canonical 006B/005C
direct-callee bindings, rejects a wrong-slot control, and verifies no support
method/VMT code is emitted. Native receiver-family fields and virtual slots
were independently read from their own callees and expanded DGROUP tables.
Only non-instantiated typed views and canonical native entries are used; no
new allocation, storage owner, guessed callee or main-program root is added.
Whole build and fifteen patch-generator tests pass; metadata refreshed.
No main-link equality or managed EXACT/RELOC verdict is claimed.
Same reference SHA-256 as the preceding shared-loader receipt.

### Button release, 24:0998

**Candidate, measured:** native 83 bytes / 30
instructions; isolated candidate 83 bytes / 30
instructions, bound by its same-invocation detailed map at 0:03fe.
Every byte outside the explicitly recorded direct far-call operands agrees; no fields, virtual slots, stack arguments or branches are excluded.

Source and assertions: `.scratch/g04-next/SEG24.PAS`, `NEXTPRB.DPR`,
`results.json`, `measure.py`, `validate.py`; DCC `-B -$S- -GD`, probe SHA-256
`1c949b784027da591e94e99b79fc2951b843a7ac4938abd5875b9336149d4e8c`.
Validation checks complete extents and cleanup, actual canonical 006B/005C
direct-callee bindings, rejects a wrong-slot control, and verifies no support
method/VMT code is emitted. Native receiver-family fields and virtual slots
were independently read from their own callees and expanded DGROUP tables.
Only non-instantiated typed views and canonical native entries are used; no
new allocation, storage owner, guessed callee or main-program root is added.
Whole build and fifteen patch-generator tests pass; metadata refreshed.
No main-link equality or managed EXACT/RELOC verdict is claimed.
Same reference SHA-256 as the preceding shared-loader receipt.

### Guarded toggle hit, 24:0666

**Candidate, measured:** native 97 bytes / 35
instructions; isolated candidate 103 bytes / 37
instructions, bound by its same-invocation detailed map at 0:0254.
The candidate adds two LES reloads of the immutable by-value receiver; other operations and projected branch targets agree. Pointer ABI is retained; not a byte match.

Source and assertions: `.scratch/g04-next/SEG24.PAS`, `NEXTPRB.DPR`,
`results.json`, `measure.py`, `validate.py`; DCC `-B -$S- -GD`, probe SHA-256
`1c949b784027da591e94e99b79fc2951b843a7ac4938abd5875b9336149d4e8c`.
Validation checks complete extents and cleanup, actual canonical 006B/005C
direct-callee bindings, rejects a wrong-slot control, and verifies no support
method/VMT code is emitted. Native receiver-family fields and virtual slots
were independently read from their own callees and expanded DGROUP tables.
Only non-instantiated typed views and canonical native entries are used; no
new allocation, storage owner, guessed callee or main-program root is added.
Whole build and fifteen patch-generator tests pass; metadata refreshed.
No main-link equality or managed EXACT/RELOC verdict is claimed.
Same reference SHA-256 as the preceding shared-loader receipt.

### Toggle hit, 24:0797

**Candidate, measured:** native 99 bytes / 37
instructions; isolated candidate 99 bytes / 37
instructions, bound by its same-invocation detailed map at 0:031a.
Every byte outside the explicitly recorded direct far-call operands agrees; no fields, virtual slots, stack arguments or branches are excluded.

Source and assertions: `.scratch/g04-next/SEG24.PAS`, `NEXTPRB.DPR`,
`results.json`, `measure.py`, `validate.py`; DCC `-B -$S- -GD`, probe SHA-256
`1c949b784027da591e94e99b79fc2951b843a7ac4938abd5875b9336149d4e8c`.
Validation checks complete extents and cleanup, actual canonical 006B/005C
direct-callee bindings, rejects a wrong-slot control, and verifies no support
method/VMT code is emitted. Native receiver-family fields and virtual slots
were independently read from their own callees and expanded DGROUP tables.
Only non-instantiated typed views and canonical native entries are used; no
new allocation, storage owner, guessed callee or main-program root is added.
Whole build and fifteen patch-generator tests pass; metadata refreshed.
No main-link equality or managed EXACT/RELOC verdict is claimed. This replaces an existing constant-zero candidate and is not counted as a newly filled initial stub.
Same reference SHA-256 as the preceding shared-loader receipt.

### Input activation, 24:1c1b

**Candidate, measured:** native 166 bytes / 61
instructions; isolated candidate 166 bytes / 61
instructions, bound by its same-invocation detailed map at 0:0613.
Every byte outside the explicitly recorded direct far-call operands agrees; no fields, virtual slots, stack arguments or branches are excluded.

Source and assertions: `.scratch/g04-next/SEG24.PAS`, `NEXTPRB.DPR`,
`results.json`, `measure.py`, `validate.py`; DCC `-B -$S- -GD`, probe SHA-256
`1c949b784027da591e94e99b79fc2951b843a7ac4938abd5875b9336149d4e8c`.
Validation checks complete extents and cleanup, actual canonical 006B/005C
direct-callee bindings, rejects a wrong-slot control, and verifies no support
method/VMT code is emitted. Native receiver-family fields and virtual slots
were independently read from their own callees and expanded DGROUP tables.
Only non-instantiated typed views and canonical native entries are used; no
new allocation, storage owner, guessed callee or main-program root is added.
Whole build and fifteen patch-generator tests pass; metadata refreshed.
No main-link equality or managed EXACT/RELOC verdict is claimed.
Same reference SHA-256 as the preceding shared-loader receipt.

### List input, 24:0431

**Candidate, measured:** native 188 bytes / 68
instructions; isolated candidate 188 bytes / 68
instructions, bound by its same-invocation detailed map at 0:0198.
Every byte outside the explicitly recorded direct far-call operands agrees; no fields, virtual slots, stack arguments or branches are excluded.

Source and assertions: `.scratch/g04-next/SEG24.PAS`, `NEXTPRB.DPR`,
`results.json`, `measure.py`, `validate.py`; DCC `-B -$S- -GD`, probe SHA-256
`1c949b784027da591e94e99b79fc2951b843a7ac4938abd5875b9336149d4e8c`.
Validation checks complete extents and cleanup, actual canonical 006B/005C
direct-callee bindings, rejects a wrong-slot control, and verifies no support
method/VMT code is emitted. Native receiver-family fields and virtual slots
were independently read from their own callees and expanded DGROUP tables.
Only non-instantiated typed views and canonical native entries are used; no
new allocation, storage owner, guessed callee or main-program root is added.
Whole build and fifteen patch-generator tests pass; metadata refreshed.
No main-link equality or managed EXACT/RELOC verdict is claimed.
Same reference SHA-256 as the preceding shared-loader receipt.

### Slider step release, 24:0f10

**Candidate, measured:** native 211 bytes / 66
instructions; isolated candidate 211 bytes / 66
instructions, bound by its same-invocation detailed map at 0:0540.
All 211 raw body bytes agree in the isolated probe; no operands excluded.

Source and assertions: `.scratch/g04-next/SEG24.PAS`, `NEXTPRB.DPR`,
`results.json`, `measure.py`, `validate.py`; DCC `-B -$S- -GD`, probe SHA-256
`1c949b784027da591e94e99b79fc2951b843a7ac4938abd5875b9336149d4e8c`.
Validation checks complete extents and cleanup, actual canonical 006B/005C
direct-callee bindings, rejects a wrong-slot control, and verifies no support
method/VMT code is emitted. Native receiver-family fields and virtual slots
were independently read from their own callees and expanded DGROUP tables.
Only non-instantiated typed views and canonical native entries are used; no
new allocation, storage owner, guessed callee or main-program root is added.
Whole build and fifteen patch-generator tests pass; metadata refreshed.
No main-link equality or managed EXACT/RELOC verdict is claimed.
Same reference SHA-256 as the preceding shared-loader receipt.

### Slider page activation, 24:0e21

**Candidate, measured:** native 239 bytes / 76
instructions; isolated candidate 239 bytes / 76
instructions, bound by its same-invocation detailed map at 0:0451.
All 239 raw body bytes agree in the isolated probe; no operands excluded.

Source and assertions: `.scratch/g04-next/SEG24.PAS`, `NEXTPRB.DPR`,
`results.json`, `measure.py`, `validate.py`; DCC `-B -$S- -GD`, probe SHA-256
`1c949b784027da591e94e99b79fc2951b843a7ac4938abd5875b9336149d4e8c`.
Validation checks complete extents and cleanup, actual canonical 006B/005C
direct-callee bindings, rejects a wrong-slot control, and verifies no support
method/VMT code is emitted. Native receiver-family fields and virtual slots
were independently read from their own callees and expanded DGROUP tables.
Only non-instantiated typed views and canonical native entries are used; no
new allocation, storage owner, guessed callee or main-program root is added.
Whole build and fifteen patch-generator tests pass; metadata refreshed.
No main-link equality or managed EXACT/RELOC verdict is claimed.
Same reference SHA-256 as the preceding shared-loader receipt.

### GFX string-result declaration, 6:11A0

**Declaration only; body remains a stub.** Native disassembly from
`uv run --frozen python tools/show_body.py 6:11A0` is 570 bytes,
205 instructions and 34 calls, with a 406-byte frame. This exceeds the
authorized small-body exception. Value is a LongInt at BP+6/+8; the caller
passes its hidden string-result address at BP+A; cleanup is `retf 4`.
The old two-Word procedure declaration loses this result address.

A controlled signature fixture, `.scratch/gfx11a0/GFXABI.PAS`, compiled with
its caller and same-invocation `ABIPRB.MAP`, proves the two input words,
`les di,[bp+A]` result access and `retf 4`; assertions and disassembly are in
`.scratch/gfx11a0/abi-receipt.txt`. This fixture is not a formatter body
and was not executed. The production empty function remains unmatched
against the 570-byte native body. Native callees 6:0764 and 6:0FDD require
separate recovery by their owner; no other GFX entry is changed.

Whole build and fifteen patch-generator tests pass after the declaration
change. Metadata is refreshed; no body-recovery or byte-match verdict is
claimed. Reference SHA-256:
`dfdfe07f7cc34cc1717c1a1419f2ab773a13d074e8bbcb0d33659c3e6575dd07`.

### Slider drawing, 24:0aec

**Candidate, measured:** complete native and isolated DCC bodies are both
821 bytes / 290 instructions. Every byte
agrees outside direct far-call operands; stack slots, field offsets, indirect
slots, arithmetic, literal values, branches and return cleanup are included.
The complete group of five large bodies has 87 excluded direct call/import
edges, all checked against actual resolved targets, including stock Canvas
accessors, BitBlt ordinal 34, System long arithmetic/Delete and canonical
006B/0E21/0F10/1CC1. No placeholder callee is introduced.

Reproduce: `uv run --frozen python .scratch/g04-large/validate.py`. Inputs:
`.scratch/g04-large/SEG24.PAS`, `LARGEPRB.DPR`, `results.json`,
`call-bindings.json`, `measure.py`; DCC `-B -$S- -GD`, same-invocation
detailed MAP binds this body at 0:00e4. Probe SHA-256:
`b196b1479a981139555b4ed149574be74d1a0c06d9e4fa42c06d0279f3f339aa`.
Assertions include complete extents/returns and rejecting a wrong virtual
slot. Source geometry, signedness and receiver storage match native evidence;
non-instantiated views add no allocation or backing storage.
Whole build, fifteen patch-generator tests and docs checks pass.
No runtime execution, main-link equality or stored byte verdict is claimed.
Reference SHA-256 is unchanged from the preceding GFX receipt.

### Slider press, 24:0fe3

**Candidate, measured:** complete native and isolated DCC bodies are both
973 bytes / 364 instructions. Every byte
agrees outside direct far-call operands; stack slots, field offsets, indirect
slots, arithmetic, literal values, branches and return cleanup are included.
The complete group of five large bodies has 87 excluded direct call/import
edges, all checked against actual resolved targets, including stock Canvas
accessors, BitBlt ordinal 34, System long arithmetic/Delete and canonical
006B/0E21/0F10/1CC1. No placeholder callee is introduced.

Reproduce: `uv run --frozen python .scratch/g04-large/validate.py`. Inputs:
`.scratch/g04-large/SEG24.PAS`, `LARGEPRB.DPR`, `results.json`,
`call-bindings.json`, `measure.py`; DCC `-B -$S- -GD`, same-invocation
detailed MAP binds this body at 0:05db. Probe SHA-256:
`b196b1479a981139555b4ed149574be74d1a0c06d9e4fa42c06d0279f3f339aa`.
Assertions include complete extents/returns and rejecting a wrong virtual
slot. Source geometry, signedness and receiver storage match native evidence;
non-instantiated views add no allocation or backing storage.
Whole build, fifteen patch-generator tests and docs checks pass.
No runtime execution, main-link equality or stored byte verdict is claimed.
Reference SHA-256 is unchanged from the preceding GFX receipt.

### Slider drag, 24:13b0

**Candidate, measured:** complete native and isolated DCC bodies are both
583 bytes / 215 instructions. Every byte
agrees outside direct far-call operands; stack slots, field offsets, indirect
slots, arithmetic, literal values, branches and return cleanup are included.
The complete group of five large bodies has 87 excluded direct call/import
edges, all checked against actual resolved targets, including stock Canvas
accessors, BitBlt ordinal 34, System long arithmetic/Delete and canonical
006B/0E21/0F10/1CC1. No placeholder callee is introduced.

Reproduce: `uv run --frozen python .scratch/g04-large/validate.py`. Inputs:
`.scratch/g04-large/SEG24.PAS`, `LARGEPRB.DPR`, `results.json`,
`call-bindings.json`, `measure.py`; DCC `-B -$S- -GD`, same-invocation
detailed MAP binds this body at 0:09a8. Probe SHA-256:
`b196b1479a981139555b4ed149574be74d1a0c06d9e4fa42c06d0279f3f339aa`.
Assertions include complete extents/returns and rejecting a wrong virtual
slot. Source geometry, signedness and receiver storage match native evidence;
non-instantiated views add no allocation or backing storage.
Whole build, fifteen patch-generator tests and docs checks pass.
No runtime execution, main-link equality or stored byte verdict is claimed.
Reference SHA-256 is unchanged from the preceding GFX receipt.

### Slider release, 24:15f7

**Candidate, measured:** complete native and isolated DCC bodies are both
804 bytes / 299 instructions. Every byte
agrees outside direct far-call operands; stack slots, field offsets, indirect
slots, arithmetic, literal values, branches and return cleanup are included.
The complete group of five large bodies has 87 excluded direct call/import
edges, all checked against actual resolved targets, including stock Canvas
accessors, BitBlt ordinal 34, System long arithmetic/Delete and canonical
006B/0E21/0F10/1CC1. No placeholder callee is introduced.

Reproduce: `uv run --frozen python .scratch/g04-large/validate.py`. Inputs:
`.scratch/g04-large/SEG24.PAS`, `LARGEPRB.DPR`, `results.json`,
`call-bindings.json`, `measure.py`; DCC `-B -$S- -GD`, same-invocation
detailed MAP binds this body at 0:0bef. Probe SHA-256:
`b196b1479a981139555b4ed149574be74d1a0c06d9e4fa42c06d0279f3f339aa`.
Assertions include complete extents/returns and rejecting a wrong virtual
slot. Source geometry, signedness and receiver storage match native evidence;
non-instantiated views add no allocation or backing storage.
Whole build, fifteen patch-generator tests and docs checks pass.
No runtime execution, main-link equality or stored byte verdict is claimed.
Reference SHA-256 is unchanged from the preceding GFX receipt.

### Text input keys, 24:19d7

**Candidate, measured:** complete native and isolated DCC bodies are both
580 bytes / 215 instructions. Every byte
agrees outside direct far-call operands; stack slots, field offsets, indirect
slots, arithmetic, literal values, branches and return cleanup are included.
The complete group of five large bodies has 87 excluded direct call/import
edges, all checked against actual resolved targets, including stock Canvas
accessors, BitBlt ordinal 34, System long arithmetic/Delete and canonical
006B/0E21/0F10/1CC1. No placeholder callee is introduced.

Reproduce: `uv run --frozen python .scratch/g04-large/validate.py`. Inputs:
`.scratch/g04-large/SEG24.PAS`, `LARGEPRB.DPR`, `results.json`,
`call-bindings.json`, `measure.py`; DCC `-B -$S- -GD`, same-invocation
detailed MAP binds this body at 0:0f13. Probe SHA-256:
`b196b1479a981139555b4ed149574be74d1a0c06d9e4fa42c06d0279f3f339aa`.
Assertions include complete extents/returns and rejecting a wrong virtual
slot. Source geometry, signedness and receiver storage match native evidence;
non-instantiated views add no allocation or backing storage.
Whole build, fifteen patch-generator tests and docs checks pass.
No runtime execution, main-link equality or stored byte verdict is claimed.
Reference SHA-256 is unchanged from the preceding GFX receipt.

### Auction amount selection, 5:08ac

**Candidate, measured:** native and isolated DCC bodies are both
59 bytes / 19 instructions. Every instruction byte
agrees after excluding direct call operands and DS absolute/table-base
displacements. Stack slots, field widths, signed index extension, branches
and near/far cleanup are checked. Native storage/callee evidence is in the
preceding auction receipts; no new backing allocation or placeholder
callee is introduced. Bounds tables now come from expanded logical DGROUP,
with signed eight-byte rows at DS:1654 and DS:16B8. Separate views
cover all seven auction rows and all fifteen sabotage rows.
`.scratch/auction-small-next/table-content-receipt.json` verifies the
complete512-byte generated source chunk against logical native data, both
complete table extents, and eight signed coordinate sample rows.

Reproduce: `uv run --frozen python .scratch/auction-check-probes.py`.
Source `.scratch/auction-08ac.pas`, compiler log
`.scratch/auction-08ac-r4.log`, candidate `.scratch/auction-build/`
`bmatch-08ac-r4-s0.exe`, map-bound entry 0:0042, SHA-256
`d0b54325d23f97d98437342d1799a2bf0f6753ed8435e669a2360532e06d8bc2`. Detailed exclusions and zero residual differences are recorded in
`.scratch/auction-strict-results.json`. Calls use actual recovered
GFX.Proc6_1517 or stock TTimer.Enabled; aliases refer to existing MAP pads.
Whole build, fifteen patch-generator tests and docs checks pass.
No runtime execution, linked byte equality or managed match verdict
is claimed. Reference SHA-256 remains unchanged.

### Auction bounds test, 5:01d4

**Candidate, measured:** native and isolated DCC bodies are both
77 bytes / 28 instructions. Every instruction byte
agrees after excluding direct call operands and DS absolute/table-base
displacements. Stack slots, field widths, signed index extension, branches
and near/far cleanup are checked. Native storage/callee evidence is in the
preceding auction receipts; no new backing allocation or placeholder
callee is introduced. Bounds tables now come from expanded logical DGROUP,
with signed eight-byte rows at DS:1654 and DS:16B8. Separate views
cover all seven auction rows and all fifteen sabotage rows.
`.scratch/auction-small-next/table-content-receipt.json` verifies the
complete512-byte generated source chunk against logical native data, both
complete table extents, and eight signed coordinate sample rows.

Reproduce: `uv run --frozen python .scratch/auction-check-probes.py`.
Source `.scratch/auction-01d4.pas`, compiler log
`.scratch/auction-01d4-r4.log`, candidate `.scratch/auction-build/`
`bmatch-01d4-r4-s0.exe`, map-bound entry 0:006f, SHA-256
`40ca74ee22d7d2114df61495104ab1a5fc0732aad0ba5ea304d6e4c49cf14d2d`. Detailed exclusions and zero residual differences are recorded in
`.scratch/auction-strict-results.json`. Calls use actual recovered
GFX.Proc6_1517 or stock TTimer.Enabled; aliases refer to existing MAP pads.
Whole build, fifteen patch-generator tests and docs checks pass.
No runtime execution, linked byte equality or managed match verdict
is claimed. Reference SHA-256 remains unchanged.

### Sabotage bounds test, 5:2ad7

**Candidate, measured:** native and isolated DCC bodies are both
77 bytes / 28 instructions. Every instruction byte
agrees after excluding direct call operands and DS absolute/table-base
displacements. Stack slots, field widths, signed index extension, branches
and near/far cleanup are checked. Native storage/callee evidence is in the
preceding auction receipts; no new backing allocation or placeholder
callee is introduced. Bounds tables now come from expanded logical DGROUP,
with signed eight-byte rows at DS:1654 and DS:16B8. Separate views
cover all seven auction rows and all fifteen sabotage rows.
`.scratch/auction-small-next/table-content-receipt.json` verifies the
complete512-byte generated source chunk against logical native data, both
complete table extents, and eight signed coordinate sample rows.

Reproduce: `uv run --frozen python .scratch/auction-check-probes.py`.
Source `.scratch/auction-2ad7.pas`, compiler log
`.scratch/auction-2ad7-r4.log`, candidate `.scratch/auction-build/`
`bmatch-2ad7-r4-s0.exe`, map-bound entry 0:006f, SHA-256
`8d606410211f7566675ac6f356325fbfce64299fe146a3726fb1742b00f3eeda`. Detailed exclusions and zero residual differences are recorded in
`.scratch/auction-strict-results.json`. Calls use actual recovered
GFX.Proc6_1517 or stock TTimer.Enabled; aliases refer to existing MAP pads.
Whole build, fifteen patch-generator tests and docs checks pass.
No runtime execution, linked byte equality or managed match verdict
is claimed. Reference SHA-256 remains unchanged.

### Qualified Pascal native source bindings

**Tooling repair; no function byte verdict.** The previous metadata planner
searched only for a Proc suffix, dropping old-object owners and allowing an
addressless compatibility wrapper to reclaim a canonical method's VA. The
planner now preserves complete qualified declarations, keeps the existing
Proc display labels, and uses reviewed metadata Symbol as the sole authority
for semantic override names. Binding history prevents retired or replaced
free claims from being rediscovered by their suffix. Duplicate qualified
definitions are rejected. No second native-to-method store is introduced.

`uv run --frozen python -m unittest discover -s tools
-p test_qualified_bindings.py` passes three focused regressions, each shown
to fail with the old reader in the isolated pre-edit check. They exercise
qualified constructors, metadata-owned overrides, legacy free wrappers,
retired claims and duplicate definitions without writing managed metadata.
`gen_rebrew_functions.py --check` preserves all1304 current native rows;
the existing full-symbol project binding assertion passes unchanged.

Actual ownership transitions still require individual reviewed
`rebrew.metadata.binding_history.change_source_binding` previews, input
hashes and expected digests. This reader changes no claim by itself and
copies no verdict across a changed claim. Constructor/virtual body proof is
recorded separately, with compatibility support kept addressless.

### Auction close, 5:0476

**Candidate, measured:** complete native code body and isolated DCC
candidate are both 299 bytes / 101
instructions, with exact agreement after excluding call operands and DS/CS
addresses. No stack, field, branch, literal value, instruction width or
return cleanup is excluded. The same-invocation Detailed MAP source
begin/end lines 259..280 bound the
candidate at 0:02E6..0:0411; this is not a best-window
search. Complete masks and byte differences are frozen in
`.scratch/auction-ready-evidence.json`; the shared probe SHA-256 is
`0528fcca6804431de51cdbfc162f65844cfa4eb13e1526cc86316075545d357d` and its map SHA-256 is
`aa00469e4c4f050a354e9867c15b95d11ba602f0c0481cadba7fccc3c746f622`.

Native storage views reuse MAP.Pad653E (126 bytes), Pad65C0 (22 bytes),
Pad734E (20 bytes), and the existing DATAVAL chunks/buffer heads. They
allocate no bytes. Full auction state covers all nine LongInt amounts,
bitmap references/handles, timer counters, flags and the string-pool
pointer. Heap string/record views retain evidenced strides; their existing
allocation owners remain unchanged. The seven/fifteen-row coordinate views
are rooted at Data1600; names at Buf0902 and actor mapping at Pair0070.
No other unit's callee declaration is changed. Actual native targets and
stock VCL/RTL signatures come from the preceding reader/writer and callee
receipts. Whole regeneration/build/NE comparison, fifteen patch-generator
tests and docs checks pass. No runtime, raw-link equality or stored byte
verdict is claimed. Reference SHA-256 remains unchanged.

### Auction animation refresh, 5:0221

**Candidate, measured:** complete native code body and isolated DCC
candidate are both 597 bytes / 204
instructions, with exact agreement after excluding call operands and DS/CS
addresses. No stack, field, branch, literal value, instruction width or
return cleanup is excluded. The same-invocation Detailed MAP source
begin/end lines 223..252 bound the
candidate at 0:0091..0:02E6; this is not a best-window
search. Complete masks and byte differences are frozen in
`.scratch/auction-ready-evidence.json`; the shared probe SHA-256 is
`0528fcca6804431de51cdbfc162f65844cfa4eb13e1526cc86316075545d357d` and its map SHA-256 is
`aa00469e4c4f050a354e9867c15b95d11ba602f0c0481cadba7fccc3c746f622`.

Native storage views reuse MAP.Pad653E (126 bytes), Pad65C0 (22 bytes),
Pad734E (20 bytes), and the existing DATAVAL chunks/buffer heads. They
allocate no bytes. Full auction state covers all nine LongInt amounts,
bitmap references/handles, timer counters, flags and the string-pool
pointer. Heap string/record views retain evidenced strides; their existing
allocation owners remain unchanged. The seven/fifteen-row coordinate views
are rooted at Data1600; names at Buf0902 and actor mapping at Pair0070.
No other unit's callee declaration is changed. Actual native targets and
stock VCL/RTL signatures come from the preceding reader/writer and callee
receipts. Whole regeneration/build/NE comparison, fifteen patch-generator
tests and docs checks pass. No runtime, raw-link equality or stored byte
verdict is claimed. Reference SHA-256 remains unchanged.

### Auction bid display, 5:05a3

**Candidate, measured:** complete native code body and isolated DCC
candidate are both 777 bytes / 264
instructions, with exact agreement after excluding call operands and DS/CS
addresses. No stack, field, branch, literal value, instruction width or
return cleanup is excluded. The same-invocation Detailed MAP source
begin/end lines 289..314 bound the
candidate at 0:0413..0:071C; this is not a best-window
search. Complete masks and byte differences are frozen in
`.scratch/auction-ready-evidence.json`; the shared probe SHA-256 is
`0528fcca6804431de51cdbfc162f65844cfa4eb13e1526cc86316075545d357d` and its map SHA-256 is
`aa00469e4c4f050a354e9867c15b95d11ba602f0c0481cadba7fccc3c746f622`.

Native storage views reuse MAP.Pad653E (126 bytes), Pad65C0 (22 bytes),
Pad734E (20 bytes), and the existing DATAVAL chunks/buffer heads. They
allocate no bytes. Full auction state covers all nine LongInt amounts,
bitmap references/handles, timer counters, flags and the string-pool
pointer. Heap string/record views retain evidenced strides; their existing
allocation owners remain unchanged. The seven/fifteen-row coordinate views
are rooted at Data1600; names at Buf0902 and actor mapping at Pair0070.
No other unit's callee declaration is changed. Actual native targets and
stock VCL/RTL signatures come from the preceding reader/writer and callee
receipts. Whole regeneration/build/NE comparison, fifteen patch-generator
tests and docs checks pass. No runtime, raw-link equality or stored byte
verdict is claimed. Reference SHA-256 remains unchanged.

### Auction bid animation, 5:15ef

**Candidate, measured:** complete native code body and isolated DCC
candidate are both 798 bytes / 276
instructions, with exact agreement after excluding call operands and DS/CS
addresses. No stack, field, branch, literal value, instruction width or
return cleanup is excluded. The same-invocation Detailed MAP source
begin/end lines 554..594 bound the
candidate at 0:145F..0:177D; this is not a best-window
search. Complete masks and byte differences are frozen in
`.scratch/auction-ready-evidence.json`; the shared probe SHA-256 is
`0528fcca6804431de51cdbfc162f65844cfa4eb13e1526cc86316075545d357d` and its map SHA-256 is
`aa00469e4c4f050a354e9867c15b95d11ba602f0c0481cadba7fccc3c746f622`.

Native storage views reuse MAP.Pad653E (126 bytes), Pad65C0 (22 bytes),
Pad734E (20 bytes), and the existing DATAVAL chunks/buffer heads. They
allocate no bytes. Full auction state covers all nine LongInt amounts,
bitmap references/handles, timer counters, flags and the string-pool
pointer. Heap string/record views retain evidenced strides; their existing
allocation owners remain unchanged. The seven/fifteen-row coordinate views
are rooted at Data1600; names at Buf0902 and actor mapping at Pair0070.
No other unit's callee declaration is changed. Actual native targets and
stock VCL/RTL signatures come from the preceding reader/writer and callee
receipts. Whole regeneration/build/NE comparison, fifteen patch-generator
tests and docs checks pass. No runtime, raw-link equality or stored byte
verdict is claimed. Reference SHA-256 remains unchanged.

### Sabotage actor point dispatch, 5:3c90

**Candidate, measured:** complete native code body and isolated DCC
candidate are both 33 bytes / 12
instructions, with exact agreement after excluding call operands and DS/CS
addresses. No stack, field, branch, literal value, instruction width or
return cleanup is excluded. The same-invocation Detailed MAP source
begin/end lines 879..882 bound the
candidate at 0:1F68..0:1F89; this is not a best-window
search. Complete masks and byte differences are frozen in
`.scratch/auction-follow/evidence.json`; the shared probe SHA-256 is
`0528fcca6804431de51cdbfc162f65844cfa4eb13e1526cc86316075545d357d` and its map SHA-256 is
`aa00469e4c4f050a354e9867c15b95d11ba602f0c0481cadba7fccc3c746f622`.

Native storage views reuse MAP.Pad653E (126 bytes), Pad65C0 (22 bytes),
Pad734E (20 bytes), and the existing DATAVAL chunks/buffer heads. They
allocate no bytes. Full auction state covers all nine LongInt amounts,
bitmap references/handles, timer counters, flags and the string-pool
pointer. Heap string/record views retain evidenced strides; their existing
allocation owners remain unchanged. The seven/fifteen-row coordinate views
are rooted at Data1600; names at Buf0902 and actor mapping at Pair0070.
No other unit's callee declaration is changed. Actual native targets and
stock VCL/RTL signatures come from the preceding reader/writer and callee
receipts. Whole regeneration/build/NE comparison, fifteen patch-generator
tests and docs checks pass. No runtime, raw-link equality or stored byte
verdict is claimed. Reference SHA-256 remains unchanged.

### Auction text loading, 5:2449

**Candidate, measured:** complete native code body and isolated DCC
candidate are both 168 bytes / 62
instructions, with exact agreement after excluding call operands and DS/CS
addresses. No stack, field, branch, literal value, instruction width or
return cleanup is excluded. The same-invocation Detailed MAP source
begin/end lines 637..650 bound the
candidate at 0:1789..0:1831; this is not a best-window
search. Complete masks and byte differences are frozen in
`.scratch/auction-follow/evidence.json`; the shared probe SHA-256 is
`0528fcca6804431de51cdbfc162f65844cfa4eb13e1526cc86316075545d357d` and its map SHA-256 is
`aa00469e4c4f050a354e9867c15b95d11ba602f0c0481cadba7fccc3c746f622`.

Native storage views reuse MAP.Pad653E (126 bytes), Pad65C0 (22 bytes),
Pad734E (20 bytes), and the existing DATAVAL chunks/buffer heads. They
allocate no bytes. Full auction state covers all nine LongInt amounts,
bitmap references/handles, timer counters, flags and the string-pool
pointer. Heap string/record views retain evidenced strides; their existing
allocation owners remain unchanged. The seven/fifteen-row coordinate views
are rooted at Data1600; names at Buf0902 and actor mapping at Pair0070.
No other unit's callee declaration is changed. Actual native targets and
stock VCL/RTL signatures come from the preceding reader/writer and callee
receipts. Whole regeneration/build/NE comparison, fifteen patch-generator
tests and docs checks pass. No runtime, raw-link equality or stored byte
verdict is claimed. Reference SHA-256 remains unchanged.

### Auction save loading, 5:2506

**Candidate, measured:** complete native code body and isolated DCC
candidate are both 238 bytes / 125
instructions, with exact agreement after excluding call operands and DS/CS
addresses. No stack, field, branch, literal value, instruction width or
return cleanup is excluded. The same-invocation Detailed MAP source
begin/end lines 664..676 bound the
candidate at 0:1831..0:191F; this is not a best-window
search. Complete masks and byte differences are frozen in
`.scratch/auction-follow/evidence.json`; the shared probe SHA-256 is
`0528fcca6804431de51cdbfc162f65844cfa4eb13e1526cc86316075545d357d` and its map SHA-256 is
`aa00469e4c4f050a354e9867c15b95d11ba602f0c0481cadba7fccc3c746f622`.

Native storage views reuse MAP.Pad653E (126 bytes), Pad65C0 (22 bytes),
Pad734E (20 bytes), and the existing DATAVAL chunks/buffer heads. They
allocate no bytes. Full auction state covers all nine LongInt amounts,
bitmap references/handles, timer counters, flags and the string-pool
pointer. Heap string/record views retain evidenced strides; their existing
allocation owners remain unchanged. The seven/fifteen-row coordinate views
are rooted at Data1600; names at Buf0902 and actor mapping at Pair0070.
No other unit's callee declaration is changed. Actual native targets and
stock VCL/RTL signatures come from the preceding reader/writer and callee
receipts. Whole regeneration/build/NE comparison, fifteen patch-generator
tests and docs checks pass. No runtime, raw-link equality or stored byte
verdict is claimed. Reference SHA-256 remains unchanged.

### Auction save writing, 5:25f4

**Candidate, measured:** complete native code body and isolated DCC
candidate are both 238 bytes / 125
instructions, with exact agreement after excluding call operands and DS/CS
addresses. No stack, field, branch, literal value, instruction width or
return cleanup is excluded. The same-invocation Detailed MAP source
begin/end lines 683..695 bound the
candidate at 0:191F..0:1A0D; this is not a best-window
search. Complete masks and byte differences are frozen in
`.scratch/auction-follow/evidence.json`; the shared probe SHA-256 is
`0528fcca6804431de51cdbfc162f65844cfa4eb13e1526cc86316075545d357d` and its map SHA-256 is
`aa00469e4c4f050a354e9867c15b95d11ba602f0c0481cadba7fccc3c746f622`.

Native storage views reuse MAP.Pad653E (126 bytes), Pad65C0 (22 bytes),
Pad734E (20 bytes), and the existing DATAVAL chunks/buffer heads. They
allocate no bytes. Full auction state covers all nine LongInt amounts,
bitmap references/handles, timer counters, flags and the string-pool
pointer. Heap string/record views retain evidenced strides; their existing
allocation owners remain unchanged. The seven/fifteen-row coordinate views
are rooted at Data1600; names at Buf0902 and actor mapping at Pair0070.
No other unit's callee declaration is changed. Actual native targets and
stock VCL/RTL signatures come from the preceding reader/writer and callee
receipts. Whole regeneration/build/NE comparison, fifteen patch-generator
tests and docs checks pass. No runtime, raw-link equality or stored byte
verdict is claimed. Reference SHA-256 remains unchanged.

### Sabotage text loading, 5:361f

**Candidate, measured:** complete native code body and isolated DCC
candidate are both 729 bytes / 258
instructions, with exact agreement after excluding call operands and DS/CS
addresses. No stack, field, branch, literal value, instruction width or
return cleanup is excluded. The same-invocation Detailed MAP source
begin/end lines 772..800 bound the
candidate at 0:1A67..0:1D40; this is not a best-window
search. Complete masks and byte differences are frozen in
`.scratch/auction-follow/evidence.json`; the shared probe SHA-256 is
`0528fcca6804431de51cdbfc162f65844cfa4eb13e1526cc86316075545d357d` and its map SHA-256 is
`aa00469e4c4f050a354e9867c15b95d11ba602f0c0481cadba7fccc3c746f622`.

Native storage views reuse MAP.Pad653E (126 bytes), Pad65C0 (22 bytes),
Pad734E (20 bytes), and the existing DATAVAL chunks/buffer heads. They
allocate no bytes. Full auction state covers all nine LongInt amounts,
bitmap references/handles, timer counters, flags and the string-pool
pointer. Heap string/record views retain evidenced strides; their existing
allocation owners remain unchanged. The seven/fifteen-row coordinate views
are rooted at Data1600; names at Buf0902 and actor mapping at Pair0070.
No other unit's callee declaration is changed. Actual native targets and
stock VCL/RTL signatures come from the preceding reader/writer and callee
receipts. Whole regeneration/build/NE comparison, fifteen patch-generator
tests and docs checks pass. No runtime, raw-link equality or stored byte
verdict is claimed. Reference SHA-256 remains unchanged.

### Auction timer animation, 5:1973

**Candidate, measured:** complete native code body and isolated DCC
candidate are both 516 bytes / 170
instructions, with exact agreement after excluding call operands and DS/CS
addresses. No stack, field, branch, literal value, instruction width or
return cleanup is excluded. The same-invocation Detailed MAP source
begin/end lines 1062..1105 bound the
candidate at 0:2178..0:237C; this is not a best-window
search. Complete masks and byte differences are frozen in
`.scratch/auction-follow/evidence.json`; the shared probe SHA-256 is
`0528fcca6804431de51cdbfc162f65844cfa4eb13e1526cc86316075545d357d` and its map SHA-256 is
`aa00469e4c4f050a354e9867c15b95d11ba602f0c0481cadba7fccc3c746f622`.

Native storage views reuse MAP.Pad653E (126 bytes), Pad65C0 (22 bytes),
Pad734E (20 bytes), and the existing DATAVAL chunks/buffer heads. They
allocate no bytes. Full auction state covers all nine LongInt amounts,
bitmap references/handles, timer counters, flags and the string-pool
pointer. Heap string/record views retain evidenced strides; their existing
allocation owners remain unchanged. The seven/fifteen-row coordinate views
are rooted at Data1600; names at Buf0902 and actor mapping at Pair0070.
No other unit's callee declaration is changed. Actual native targets and
stock VCL/RTL signatures come from the preceding reader/writer and callee
receipts. Whole regeneration/build/NE comparison, fifteen patch-generator
tests and docs checks pass. No runtime, raw-link equality or stored byte
verdict is claimed. Reference SHA-256 remains unchanged.

### Auction window dragging, 5:1c4d

**Candidate, measured:** complete native code body and isolated DCC
candidate are both 134 bytes / 56
instructions, with exact agreement after excluding call operands and DS/CS
addresses. No stack, field, branch, literal value, instruction width or
return cleanup is excluded. The same-invocation Detailed MAP source
begin/end lines 1135..1145 bound the
candidate at 0:2452..0:24D8; this is not a best-window
search. Complete masks and byte differences are frozen in
`.scratch/auction-follow/evidence.json`; the shared probe SHA-256 is
`0528fcca6804431de51cdbfc162f65844cfa4eb13e1526cc86316075545d357d` and its map SHA-256 is
`aa00469e4c4f050a354e9867c15b95d11ba602f0c0481cadba7fccc3c746f622`.

Native storage views reuse MAP.Pad653E (126 bytes), Pad65C0 (22 bytes),
Pad734E (20 bytes), and the existing DATAVAL chunks/buffer heads. They
allocate no bytes. Full auction state covers all nine LongInt amounts,
bitmap references/handles, timer counters, flags and the string-pool
pointer. Heap string/record views retain evidenced strides; their existing
allocation owners remain unchanged. The seven/fifteen-row coordinate views
are rooted at Data1600; names at Buf0902 and actor mapping at Pair0070.
No other unit's callee declaration is changed. Actual native targets and
stock VCL/RTL signatures come from the preceding reader/writer and callee
receipts. Whole regeneration/build/NE comparison, fifteen patch-generator
tests and docs checks pass. No runtime, raw-link equality or stored byte
verdict is claimed. Reference SHA-256 remains unchanged.

### Sabotage window dragging, 5:2ecc

**Candidate, measured:** complete native code body and isolated DCC
candidate are both 130 bytes / 56
instructions, with exact agreement after excluding call operands and DS/CS
addresses. No stack, field, branch, literal value, instruction width or
return cleanup is excluded. The same-invocation Detailed MAP source
begin/end lines 1343..1353 bound the
candidate at 0:3127..0:31A9; this is not a best-window
search. Complete masks and byte differences are frozen in
`.scratch/auction-follow/evidence.json`; the shared probe SHA-256 is
`0528fcca6804431de51cdbfc162f65844cfa4eb13e1526cc86316075545d357d` and its map SHA-256 is
`aa00469e4c4f050a354e9867c15b95d11ba602f0c0481cadba7fccc3c746f622`.

Native storage views reuse MAP.Pad653E (126 bytes), Pad65C0 (22 bytes),
Pad734E (20 bytes), and the existing DATAVAL chunks/buffer heads. They
allocate no bytes. Full auction state covers all nine LongInt amounts,
bitmap references/handles, timer counters, flags and the string-pool
pointer. Heap string/record views retain evidenced strides; their existing
allocation owners remain unchanged. The seven/fifteen-row coordinate views
are rooted at Data1600; names at Buf0902 and actor mapping at Pair0070.
No other unit's callee declaration is changed. Actual native targets and
stock VCL/RTL signatures come from the preceding reader/writer and callee
receipts. Whole regeneration/build/NE comparison, fifteen patch-generator
tests and docs checks pass. No runtime, raw-link equality or stored byte
verdict is claimed. Reference SHA-256 remains unchanged.

### Auction title release, 5:1ce0

**Candidate, measured:** complete native code body and isolated DCC
candidate are both 308 bytes / 109
instructions, with exact agreement after excluding call operands and DS/CS
addresses. No stack, field, branch, literal value, instruction width or
return cleanup is excluded. The same-invocation Detailed MAP source
begin/end lines 1151..1164 bound the
candidate at 0:24E5..0:2619; this is not a best-window
search. Complete masks and byte differences are frozen in
`.scratch/auction-follow/evidence.json`; the shared probe SHA-256 is
`0528fcca6804431de51cdbfc162f65844cfa4eb13e1526cc86316075545d357d` and its map SHA-256 is
`aa00469e4c4f050a354e9867c15b95d11ba602f0c0481cadba7fccc3c746f622`.

Native storage views reuse MAP.Pad653E (126 bytes), Pad65C0 (22 bytes),
Pad734E (20 bytes), and the existing DATAVAL chunks/buffer heads. They
allocate no bytes. Full auction state covers all nine LongInt amounts,
bitmap references/handles, timer counters, flags and the string-pool
pointer. Heap string/record views retain evidenced strides; their existing
allocation owners remain unchanged. The seven/fifteen-row coordinate views
are rooted at Data1600; names at Buf0902 and actor mapping at Pair0070.
No other unit's callee declaration is changed. Actual native targets and
stock VCL/RTL signatures come from the preceding reader/writer and callee
receipts. Whole regeneration/build/NE comparison, fifteen patch-generator
tests and docs checks pass. No runtime, raw-link equality or stored byte
verdict is claimed. Reference SHA-256 remains unchanged.

### Auction button release, 5:2208

**Candidate, measured:** complete native code body and isolated DCC
candidate are both 565 bytes / 191
instructions, with exact agreement after excluding call operands and DS/CS
addresses. No stack, field, branch, literal value, instruction width or
return cleanup is excluded. The same-invocation Detailed MAP source
begin/end lines 1221..1241 bound the
candidate at 0:2A0D..0:2C42; this is not a best-window
search. Complete masks and byte differences are frozen in
`.scratch/auction-follow/evidence.json`; the shared probe SHA-256 is
`0528fcca6804431de51cdbfc162f65844cfa4eb13e1526cc86316075545d357d` and its map SHA-256 is
`aa00469e4c4f050a354e9867c15b95d11ba602f0c0481cadba7fccc3c746f622`.

Native storage views reuse MAP.Pad653E (126 bytes), Pad65C0 (22 bytes),
Pad734E (20 bytes), and the existing DATAVAL chunks/buffer heads. They
allocate no bytes. Full auction state covers all nine LongInt amounts,
bitmap references/handles, timer counters, flags and the string-pool
pointer. Heap string/record views retain evidenced strides; their existing
allocation owners remain unchanged. The seven/fifteen-row coordinate views
are rooted at Data1600; names at Buf0902 and actor mapping at Pair0070.
No other unit's callee declaration is changed. Actual native targets and
stock VCL/RTL signatures come from the preceding reader/writer and callee
receipts. Whole regeneration/build/NE comparison, fifteen patch-generator
tests and docs checks pass. No runtime, raw-link equality or stored byte
verdict is claimed. Reference SHA-256 remains unchanged.

### Sabotage button background, 5:33d0

**Candidate, measured:** complete native code body and isolated DCC
candidate are both 188 bytes / 73
instructions, with exact agreement after excluding call operands and DS/CS
addresses. No stack, field, branch, literal value, instruction width or
return cleanup is excluded. The same-invocation Detailed MAP source
begin/end lines 1413..1419 bound the
candidate at 0:3410..0:34CC; this is not a best-window
search. Complete masks and byte differences are frozen in
`.scratch/auction-follow/evidence.json`; the shared probe SHA-256 is
`0528fcca6804431de51cdbfc162f65844cfa4eb13e1526cc86316075545d357d` and its map SHA-256 is
`aa00469e4c4f050a354e9867c15b95d11ba602f0c0481cadba7fccc3c746f622`.

Native storage views reuse MAP.Pad653E (126 bytes), Pad65C0 (22 bytes),
Pad734E (20 bytes), and the existing DATAVAL chunks/buffer heads. They
allocate no bytes. Full auction state covers all nine LongInt amounts,
bitmap references/handles, timer counters, flags and the string-pool
pointer. Heap string/record views retain evidenced strides; their existing
allocation owners remain unchanged. The seven/fifteen-row coordinate views
are rooted at Data1600; names at Buf0902 and actor mapping at Pair0070.
No other unit's callee declaration is changed. Actual native targets and
stock VCL/RTL signatures come from the preceding reader/writer and callee
receipts. Whole regeneration/build/NE comparison, fifteen patch-generator
tests and docs checks pass. No runtime, raw-link equality or stored byte
verdict is claimed. Reference SHA-256 remains unchanged.

### Sabotage raised button text, 5:2b9f

**Candidate, measured:** complete native code body and isolated DCC
candidate are both 121 bytes / 52
instructions, with exact agreement after excluding call operands and DS/CS
addresses. No stack, field, branch, literal value, instruction width or
return cleanup is excluded. The same-invocation Detailed MAP source
begin/end lines 1392..1395 bound the
candidate at 0:334D..0:33C6; this is not a best-window
search. Complete masks and byte differences are frozen in
`.scratch/auction-follow/evidence.json`; the shared probe SHA-256 is
`0528fcca6804431de51cdbfc162f65844cfa4eb13e1526cc86316075545d357d` and its map SHA-256 is
`aa00469e4c4f050a354e9867c15b95d11ba602f0c0481cadba7fccc3c746f622`.

Native storage views reuse MAP.Pad653E (126 bytes), Pad65C0 (22 bytes),
Pad734E (20 bytes), and the existing DATAVAL chunks/buffer heads. They
allocate no bytes. Full auction state covers all nine LongInt amounts,
bitmap references/handles, timer counters, flags and the string-pool
pointer. Heap string/record views retain evidenced strides; their existing
allocation owners remain unchanged. The seven/fifteen-row coordinate views
are rooted at Data1600; names at Buf0902 and actor mapping at Pair0070.
No other unit's callee declaration is changed. Actual native targets and
stock VCL/RTL signatures come from the preceding reader/writer and callee
receipts. Whole regeneration/build/NE comparison, fifteen patch-generator
tests and docs checks pass. No runtime, raw-link equality or stored byte
verdict is claimed. Reference SHA-256 remains unchanged.

### Sabotage pressed button text, 5:2b24

**Candidate, measured:** complete native code body and isolated DCC
candidate are both 123 bytes / 52
instructions, with exact agreement after excluding call operands and DS/CS
addresses. No stack, field, branch, literal value, instruction width or
return cleanup is excluded. The same-invocation Detailed MAP source
begin/end lines 1384..1387 bound the
candidate at 0:32D2..0:334D; this is not a best-window
search. Complete masks and byte differences are frozen in
`.scratch/auction-follow/evidence.json`; the shared probe SHA-256 is
`0528fcca6804431de51cdbfc162f65844cfa4eb13e1526cc86316075545d357d` and its map SHA-256 is
`aa00469e4c4f050a354e9867c15b95d11ba602f0c0481cadba7fccc3c746f622`.

Native storage views reuse MAP.Pad653E (126 bytes), Pad65C0 (22 bytes),
Pad734E (20 bytes), and the existing DATAVAL chunks/buffer heads. They
allocate no bytes. Full auction state covers all nine LongInt amounts,
bitmap references/handles, timer counters, flags and the string-pool
pointer. Heap string/record views retain evidenced strides; their existing
allocation owners remain unchanged. The seven/fifteen-row coordinate views
are rooted at Data1600; names at Buf0902 and actor mapping at Pair0070.
No other unit's callee declaration is changed. Actual native targets and
stock VCL/RTL signatures come from the preceding reader/writer and callee
receipts. Whole regeneration/build/NE comparison, fifteen patch-generator
tests and docs checks pass. No runtime, raw-link equality or stored byte
verdict is claimed. Reference SHA-256 remains unchanged.

### Sabotage button release drawing, 5:2c18

**Candidate, measured:** complete native code body and isolated DCC
candidate are both 74 bytes / 34
instructions, with exact agreement after excluding call operands and DS/CS
addresses. No stack, field, branch, literal value, instruction width or
return cleanup is excluded. The same-invocation Detailed MAP source
begin/end lines 1400..1406 bound the
candidate at 0:33C6..0:3410; this is not a best-window
search. Complete masks and byte differences are frozen in
`.scratch/auction-follow/evidence.json`; the shared probe SHA-256 is
`0528fcca6804431de51cdbfc162f65844cfa4eb13e1526cc86316075545d357d` and its map SHA-256 is
`aa00469e4c4f050a354e9867c15b95d11ba602f0c0481cadba7fccc3c746f622`.

Native storage views reuse MAP.Pad653E (126 bytes), Pad65C0 (22 bytes),
Pad734E (20 bytes), and the existing DATAVAL chunks/buffer heads. They
allocate no bytes. Full auction state covers all nine LongInt amounts,
bitmap references/handles, timer counters, flags and the string-pool
pointer. Heap string/record views retain evidenced strides; their existing
allocation owners remain unchanged. The seven/fifteen-row coordinate views
are rooted at Data1600; names at Buf0902 and actor mapping at Pair0070.
No other unit's callee declaration is changed. Actual native targets and
stock VCL/RTL signatures come from the preceding reader/writer and callee
receipts. Whole regeneration/build/NE comparison, fifteen patch-generator
tests and docs checks pass. No runtime, raw-link equality or stored byte
verdict is claimed. Reference SHA-256 remains unchanged.

### Sabotage button press drawing, 5:2c62

**Candidate, measured:** complete native code body and isolated DCC
candidate are both 261 bytes / 107
instructions, with exact agreement after excluding call operands and DS/CS
addresses. No stack, field, branch, literal value, instruction width or
return cleanup is excluded. The same-invocation Detailed MAP source
begin/end lines 1427..1440 bound the
candidate at 0:34CC..0:35D1; this is not a best-window
search. Complete masks and byte differences are frozen in
`.scratch/auction-follow/evidence.json`; the shared probe SHA-256 is
`0528fcca6804431de51cdbfc162f65844cfa4eb13e1526cc86316075545d357d` and its map SHA-256 is
`aa00469e4c4f050a354e9867c15b95d11ba602f0c0481cadba7fccc3c746f622`.

Native storage views reuse MAP.Pad653E (126 bytes), Pad65C0 (22 bytes),
Pad734E (20 bytes), and the existing DATAVAL chunks/buffer heads. They
allocate no bytes. Full auction state covers all nine LongInt amounts,
bitmap references/handles, timer counters, flags and the string-pool
pointer. Heap string/record views retain evidenced strides; their existing
allocation owners remain unchanged. The seven/fifteen-row coordinate views
are rooted at Data1600; names at Buf0902 and actor mapping at Pair0070.
No other unit's callee declaration is changed. Actual native targets and
stock VCL/RTL signatures come from the preceding reader/writer and callee
receipts. Whole regeneration/build/NE comparison, fifteen patch-generator
tests and docs checks pass. No runtime, raw-link equality or stored byte
verdict is claimed. Reference SHA-256 remains unchanged.

### Sabotage labels, 5:3079

**Candidate, measured:** complete native code body and isolated DCC
candidate are both 855 bytes / 303
instructions, with exact agreement after excluding call operands and DS/CS
addresses. No stack, field, branch, literal value, instruction width or
return cleanup is excluded. The same-invocation Detailed MAP source
begin/end lines 1452..1498 bound the
candidate at 0:35D3..0:392A; this is not a best-window
search. Complete masks and byte differences are frozen in
`.scratch/auction-follow/evidence.json`; the shared probe SHA-256 is
`0528fcca6804431de51cdbfc162f65844cfa4eb13e1526cc86316075545d357d` and its map SHA-256 is
`aa00469e4c4f050a354e9867c15b95d11ba602f0c0481cadba7fccc3c746f622`.

Native storage views reuse MAP.Pad653E (126 bytes), Pad65C0 (22 bytes),
Pad734E (20 bytes), and the existing DATAVAL chunks/buffer heads. They
allocate no bytes. Full auction state covers all nine LongInt amounts,
bitmap references/handles, timer counters, flags and the string-pool
pointer. Heap string/record views retain evidenced strides; their existing
allocation owners remain unchanged. The seven/fifteen-row coordinate views
are rooted at Data1600; names at Buf0902 and actor mapping at Pair0070.
No other unit's callee declaration is changed. Actual native targets and
stock VCL/RTL signatures come from the preceding reader/writer and callee
receipts. Whole regeneration/build/NE comparison, fifteen patch-generator
tests and docs checks pass. No runtime, raw-link equality or stored byte
verdict is claimed. Reference SHA-256 remains unchanged.

### Sabotage form opening, 5:34a2

**Candidate, measured:** complete native code body and isolated DCC
candidate are both 332 bytes / 122
instructions, with exact agreement after excluding call operands and DS/CS
addresses. No stack, field, branch, literal value, instruction width or
return cleanup is excluded. The same-invocation Detailed MAP source
begin/end lines 1278..1295 bound the
candidate at 0:2E76..0:2FC2; this is not a best-window
search. Complete masks and byte differences are frozen in
`.scratch/auction-follow/evidence.json`; the shared probe SHA-256 is
`0528fcca6804431de51cdbfc162f65844cfa4eb13e1526cc86316075545d357d` and its map SHA-256 is
`aa00469e4c4f050a354e9867c15b95d11ba602f0c0481cadba7fccc3c746f622`.

Native storage views reuse MAP.Pad653E (126 bytes), Pad65C0 (22 bytes),
Pad734E (20 bytes), and the existing DATAVAL chunks/buffer heads. They
allocate no bytes. Full auction state covers all nine LongInt amounts,
bitmap references/handles, timer counters, flags and the string-pool
pointer. Heap string/record views retain evidenced strides; their existing
allocation owners remain unchanged. The seven/fifteen-row coordinate views
are rooted at Data1600; names at Buf0902 and actor mapping at Pair0070.
No other unit's callee declaration is changed. Actual native targets and
stock VCL/RTL signatures come from the preceding reader/writer and callee
receipts. Whole regeneration/build/NE comparison, fifteen patch-generator
tests and docs checks pass. No runtime, raw-link equality or stored byte
verdict is claimed. Reference SHA-256 remains unchanged.

### Sabotage mouse press, 5:2d67

**Candidate, measured:** complete native code body and isolated DCC
candidate are both 357 bytes / 126
instructions, with exact agreement after excluding call operands and DS/CS
addresses. No stack, field, branch, literal value, instruction width or
return cleanup is excluded. The same-invocation Detailed MAP source
begin/end lines 1312..1336 bound the
candidate at 0:2FC2..0:3127; this is not a best-window
search. Complete masks and byte differences are frozen in
`.scratch/auction-follow/evidence.json`; the shared probe SHA-256 is
`0528fcca6804431de51cdbfc162f65844cfa4eb13e1526cc86316075545d357d` and its map SHA-256 is
`aa00469e4c4f050a354e9867c15b95d11ba602f0c0481cadba7fccc3c746f622`.

Native storage views reuse MAP.Pad653E (126 bytes), Pad65C0 (22 bytes),
Pad734E (20 bytes), and the existing DATAVAL chunks/buffer heads. They
allocate no bytes. Full auction state covers all nine LongInt amounts,
bitmap references/handles, timer counters, flags and the string-pool
pointer. Heap string/record views retain evidenced strides; their existing
allocation owners remain unchanged. The seven/fifteen-row coordinate views
are rooted at Data1600; names at Buf0902 and actor mapping at Pair0070.
No other unit's callee declaration is changed. Actual native targets and
stock VCL/RTL signatures come from the preceding reader/writer and callee
receipts. Whole regeneration/build/NE comparison, fifteen patch-generator
tests and docs checks pass. No runtime, raw-link equality or stored byte
verdict is claimed. Reference SHA-256 remains unchanged.

### Sabotage mouse release, 5:2f4e

**Candidate, measured:** complete native code body and isolated DCC
candidate are both 297 bytes / 101
instructions, with exact agreement after excluding call operands and DS/CS
addresses. No stack, field, branch, literal value, instruction width or
return cleanup is excluded. The same-invocation Detailed MAP source
begin/end lines 1359..1379 bound the
candidate at 0:31A9..0:32D2; this is not a best-window
search. Complete masks and byte differences are frozen in
`.scratch/auction-follow/evidence.json`; the shared probe SHA-256 is
`0528fcca6804431de51cdbfc162f65844cfa4eb13e1526cc86316075545d357d` and its map SHA-256 is
`aa00469e4c4f050a354e9867c15b95d11ba602f0c0481cadba7fccc3c746f622`.

Native storage views reuse MAP.Pad653E (126 bytes), Pad65C0 (22 bytes),
Pad734E (20 bytes), and the existing DATAVAL chunks/buffer heads. They
allocate no bytes. Full auction state covers all nine LongInt amounts,
bitmap references/handles, timer counters, flags and the string-pool
pointer. Heap string/record views retain evidenced strides; their existing
allocation owners remain unchanged. The seven/fifteen-row coordinate views
are rooted at Data1600; names at Buf0902 and actor mapping at Pair0070.
No other unit's callee declaration is changed. Actual native targets and
stock VCL/RTL signatures come from the preceding reader/writer and callee
receipts. Whole regeneration/build/NE comparison, fifteen patch-generator
tests and docs checks pass. No runtime, raw-link equality or stored byte
verdict is claimed. Reference SHA-256 remains unchanged.

### Sabotage keyboard input, 5:394c

**Candidate, measured:** complete native code body and isolated DCC
candidate are both 284 bytes / 97
instructions, with exact agreement after excluding call operands and DS/CS
addresses. No stack, field, branch, literal value, instruction width or
return cleanup is excluded. The same-invocation Detailed MAP source
begin/end lines 1505..1530 bound the
candidate at 0:392A..0:3A46; this is not a best-window
search. Complete masks and byte differences are frozen in
`.scratch/auction-follow/evidence.json`; the shared probe SHA-256 is
`0528fcca6804431de51cdbfc162f65844cfa4eb13e1526cc86316075545d357d` and its map SHA-256 is
`aa00469e4c4f050a354e9867c15b95d11ba602f0c0481cadba7fccc3c746f622`.

Native storage views reuse MAP.Pad653E (126 bytes), Pad65C0 (22 bytes),
Pad734E (20 bytes), and the existing DATAVAL chunks/buffer heads. They
allocate no bytes. Full auction state covers all nine LongInt amounts,
bitmap references/handles, timer counters, flags and the string-pool
pointer. Heap string/record views retain evidenced strides; their existing
allocation owners remain unchanged. The seven/fifteen-row coordinate views
are rooted at Data1600; names at Buf0902 and actor mapping at Pair0070.
No other unit's callee declaration is changed. Actual native targets and
stock VCL/RTL signatures come from the preceding reader/writer and callee
receipts. Whole regeneration/build/NE comparison, fifteen patch-generator
tests and docs checks pass. No runtime, raw-link equality or stored byte
verdict is claimed. Reference SHA-256 remains unchanged.

### Empty destructor source still has lifecycle code

**Source classification only.** The measured root destructor at 24:003E is
`destructor TControl24.Proc24_003E; begin end;`: Delphi supplies its lifecycle
protocol. Its complete native and isolated bodies are both15 bytes / six
instructions, agreeing outside the direct runtime-call operand. The retained
33-body constructor probe and `validate.py` verify this body and its six-byte
cleanup; it is not an ordinary empty procedure.

The Pascal metadata reader now treats destructor definitions as candidates,
while an ordinary empty Notify remains an empty stub. Four focused binding
regressions pass, and `gen_rebrew_functions.py --check` confirms all1304 current
rows remain unchanged before ownership migration. A reviewed binding change
and full source/compiler evidence are still required for the root destructor;
this reader grants no byte verdict. Probe inputs and complete bytes are in
`.scratch/g04-ctors-six/results.json` and `CTORS.PAS`.

### Sabotage action sound, 5:3d93

**Candidate, measured:** native code 29 bytes /
11 instructions; isolated candidate
30 bytes / 12 instructions.
**Not a byte match.** One sign-extension byte adapts the signed item byte to the current Word-declared sound callee; native reads only the original low byte. Code grows by one byte. The adjacent32-byte switch table at native3DB0 belongs to3DD0 and is not part of this29-byte code body.

Native inventory extent is61 bytes; code extent
is distinguished from trailing literals/tables. Return instructions agree:
`ret `. The same-invocation Detailed MAP binds source lines1023..1026 at 0:20B9..0:20D7. Complete instruction differences, mask sites and named DS backing checks are frozen in `.scratch/auction-last/evidence.json`.
Probe SHA-256: `c202d46238f584fdfd56010d02a84709d0642b590e871d27b248ba9dab1251b8`.

The raw-Word probe compiles against the actual locked external PAS snapshot,
whose hashes are unchanged. Only AUKTION declarations/bodies are changed.
The two Word-pair types are zero-storage aliases; high/low word ordering
follows the native little-endian LongInt call ABI. No guessed callee,
new allocation, external signature edit or helper provider is introduced.
The five exact code members and six bounded codegen gaps are kept distinct;
existing typed-callee proposals are not used as proof for this raw-Word build.
Whole regeneration/build/NE comparison, fifteen patch-generator tests and
docs checks pass. Gameplay, raw-link equality and managed byte verdicts are
not claimed. Reference SHA-256 remains unchanged.

### Sabotage placement action, 5:3cb1

**Candidate, measured:** native code 116 bytes /
41 instructions; isolated candidate
120 bytes / 43 instructions.
**Not a byte match.** Two XOR AH,AH operations widen the mode and actor bytes for the existing Word-declared placement callee. These add four code bytes; low-byte values, signed coordinates, cost word order and cleanup are unchanged.

Native inventory extent is116 bytes; code extent
is distinguished from trailing literals/tables. Return instructions agree:
`ret 2`. The same-invocation Detailed MAP binds source lines919..927 at 0:1FD3..0:204B. Complete instruction differences, mask sites and named DS backing checks are frozen in `.scratch/auction-last/evidence.json`.
Probe SHA-256: `c202d46238f584fdfd56010d02a84709d0642b590e871d27b248ba9dab1251b8`.

The raw-Word probe compiles against the actual locked external PAS snapshot,
whose hashes are unchanged. Only AUKTION declarations/bodies are changed.
The two Word-pair types are zero-storage aliases; high/low word ordering
follows the native little-endian LongInt call ABI. No guessed callee,
new allocation, external signature edit or helper provider is introduced.
The five exact code members and six bounded codegen gaps are kept distinct;
existing typed-callee proposals are not used as proof for this raw-Word build.
Whole regeneration/build/NE comparison, fifteen patch-generator tests and
docs checks pass. Gameplay, raw-link equality and managed byte verdicts are
not claimed. Reference SHA-256 remains unchanged.

### Sabotage demolition action, 5:3a68

**Candidate, measured:** native code 276 bytes /
109 instructions; isolated candidate
288 bytes / 112 instructions.
**Not a byte match.** A four-byte local Delta holds the signed negated cost for the current three-Word payment ABI. The frame grows from10 to14 bytes; argument widening and word loads add12 code bytes /three instructions. Native point/cost values, payment order and return cleanup are preserved.

Native inventory extent is276 bytes; code extent
is distinguished from trailing literals/tables. Return instructions agree:
`ret 2`. The same-invocation Detailed MAP binds source lines847..865 at 0:1D72..0:1E92. Complete instruction differences, mask sites and named DS backing checks are frozen in `.scratch/auction-last/evidence.json`.
Probe SHA-256: `c202d46238f584fdfd56010d02a84709d0642b590e871d27b248ba9dab1251b8`.

The raw-Word probe compiles against the actual locked external PAS snapshot,
whose hashes are unchanged. Only AUKTION declarations/bodies are changed.
The two Word-pair types are zero-storage aliases; high/low word ordering
follows the native little-endian LongInt call ABI. No guessed callee,
new allocation, external signature edit or helper provider is introduced.
The five exact code members and six bounded codegen gaps are kept distinct;
existing typed-callee proposals are not used as proof for this raw-Word build.
Whole regeneration/build/NE comparison, fifteen patch-generator tests and
docs checks pass. Gameplay, raw-link equality and managed byte verdicts are
not claimed. Reference SHA-256 remains unchanged.

### Sabotage removal action, 5:3b7c

**Candidate, measured:** native code 276 bytes /
109 instructions; isolated candidate
288 bytes / 112 instructions.
**Not a byte match.** A four-byte local Delta holds the signed negated cost for the current three-Word payment ABI. The frame grows from10 to14 bytes; argument widening and word loads add12 code bytes /three instructions. Native point/cost values, payment order and return cleanup are preserved.

Native inventory extent is276 bytes; code extent
is distinguished from trailing literals/tables. Return instructions agree:
`ret 2`. The same-invocation Detailed MAP binds source lines878..896 at 0:1E92..0:1FB2. Complete instruction differences, mask sites and named DS backing checks are frozen in `.scratch/auction-last/evidence.json`.
Probe SHA-256: `c202d46238f584fdfd56010d02a84709d0642b590e871d27b248ba9dab1251b8`.

The raw-Word probe compiles against the actual locked external PAS snapshot,
whose hashes are unchanged. Only AUKTION declarations/bodies are changed.
The two Word-pair types are zero-storage aliases; high/low word ordering
follows the native little-endian LongInt call ABI. No guessed callee,
new allocation, external signature edit or helper provider is introduced.
The five exact code members and six bounded codegen gaps are kept distinct;
existing typed-callee proposals are not used as proof for this raw-Word build.
Whole regeneration/build/NE comparison, fifteen patch-generator tests and
docs checks pass. Gameplay, raw-link equality and managed byte verdicts are
not claimed. Reference SHA-256 remains unchanged.

### Sabotage action dispatch, 5:3dd0

**Candidate, measured:** native code 106 bytes /
44 instructions; isolated candidate
106 bytes / 44 instructions.
All code bytes agree after excluding call operands and DS/CS addresses; field widths, stack slots, branches and return cleanup are included.

Native inventory extent is106 bytes; code extent
is distinguished from trailing literals/tables. Return instructions agree:
`retf `. The same-invocation Detailed MAP binds source lines1032..1051 at 0:20F7..0:2161. Complete instruction differences, mask sites and named DS backing checks are frozen in `.scratch/auction-last/evidence.json`.
Probe SHA-256: `c202d46238f584fdfd56010d02a84709d0642b590e871d27b248ba9dab1251b8`.

The raw-Word probe compiles against the actual locked external PAS snapshot,
whose hashes are unchanged. Only AUKTION declarations/bodies are changed.
The two Word-pair types are zero-storage aliases; high/low word ordering
follows the native little-endian LongInt call ABI. No guessed callee,
new allocation, external signature edit or helper provider is introduced.
The five exact code members and six bounded codegen gaps are kept distinct;
existing typed-callee proposals are not used as proof for this raw-Word build.
Whole regeneration/build/NE comparison, fifteen patch-generator tests and
docs checks pass. Gameplay, raw-link equality and managed byte verdicts are
not claimed. Reference SHA-256 remains unchanged.

### Auction settlement, 5:08e7

**Candidate, measured:** native code 923 bytes /
314 instructions; isolated candidate
971 bytes / 333 instructions.
**Not a byte match.** The current Word-only external ABI requires an explicit local debit value and separate word loads for the HAUS calls. This adds48 code bytes /19 instructions, including widening Byte arguments; local values and argument order remain equivalent.

Native inventory extent is923 bytes; code extent
is distinguished from trailing literals/tables. Return instructions agree:
`ret `. The same-invocation Detailed MAP binds source lines339..424 at 0:0757..0:0B22. Complete instruction differences, mask sites and named DS backing checks are frozen in `.scratch/auction-last/evidence.json`.
Probe SHA-256: `c202d46238f584fdfd56010d02a84709d0642b590e871d27b248ba9dab1251b8`.

The raw-Word probe compiles against the actual locked external PAS snapshot,
whose hashes are unchanged. Only AUKTION declarations/bodies are changed.
The two Word-pair types are zero-storage aliases; high/low word ordering
follows the native little-endian LongInt call ABI. No guessed callee,
new allocation, external signature edit or helper provider is introduced.
The five exact code members and six bounded codegen gaps are kept distinct;
existing typed-callee proposals are not used as proof for this raw-Word build.
Whole regeneration/build/NE comparison, fifteen patch-generator tests and
docs checks pass. Gameplay, raw-link equality and managed byte verdicts are
not claimed. Reference SHA-256 remains unchanged.

### Auction completion timer, 5:190d

**Candidate, measured:** native code 51 bytes /
17 instructions; isolated candidate
51 bytes / 17 instructions.
All code bytes agree after excluding call operands and DS/CS addresses; field widths, stack slots, branches and return cleanup are included.

Native inventory extent is51 bytes; code extent
is distinguished from trailing literals/tables. Return instructions agree:
`retf 8`. The two timer fixtures use the complete-return checker `.scratch/auction-check-probes.py` and r4 compiler logs; they preserve the actual published owner and Sender/Self ABI. Their own isolated executable hash follows.
Probe SHA-256: `7ef457a23db2f48f7d2a5eca252155c8e39cff93c2d271638f3fcf6209c2d411`.

The raw-Word probe compiles against the actual locked external PAS snapshot,
whose hashes are unchanged. Only AUKTION declarations/bodies are changed.
The two Word-pair types are zero-storage aliases; high/low word ordering
follows the native little-endian LongInt call ABI. No guessed callee,
new allocation, external signature edit or helper provider is introduced.
The five exact code members and six bounded codegen gaps are kept distinct;
existing typed-callee proposals are not used as proof for this raw-Word build.
Whole regeneration/build/NE comparison, fifteen patch-generator tests and
docs checks pass. Gameplay, raw-link equality and managed byte verdicts are
not claimed. Reference SHA-256 remains unchanged.

### Auction automatic bidding, 5:0c82

**Candidate, measured:** native code 281 bytes /
94 instructions; isolated candidate
283 bytes / 95 instructions.
**Not a byte match.** The only added operation is XOR AH,AH before the existing Word-declared sound call; downstream branch distances move by two bytes. The for-loop executes zero through100,101 trials, and setting N to100 exits after a successful offer.

Native inventory extent is348 bytes; code extent
is distinguished from trailing literals/tables. Return instructions agree:
`ret `. The same-invocation Detailed MAP binds source lines435..451 at 0:0B22..0:0C3D. Complete instruction differences, mask sites and named DS backing checks are frozen in `.scratch/auction-last/evidence.json`.
Probe SHA-256: `c202d46238f584fdfd56010d02a84709d0642b590e871d27b248ba9dab1251b8`.

The raw-Word probe compiles against the actual locked external PAS snapshot,
whose hashes are unchanged. Only AUKTION declarations/bodies are changed.
The two Word-pair types are zero-storage aliases; high/low word ordering
follows the native little-endian LongInt call ABI. No guessed callee,
new allocation, external signature edit or helper provider is introduced.
The five exact code members and six bounded codegen gaps are kept distinct;
existing typed-callee proposals are not used as proof for this raw-Word build.
Whole regeneration/build/NE comparison, fifteen patch-generator tests and
docs checks pass. Gameplay, raw-link equality and managed byte verdicts are
not claimed. Reference SHA-256 remains unchanged.

### Auction window setup, 5:0dde

**Candidate, measured:** native code 2065 bytes /
739 instructions; isolated candidate
2065 bytes / 739 instructions.
All code bytes agree after excluding call operands and DS/CS addresses; field widths, stack slots, branches and return cleanup are included.

Native inventory extent is2065 bytes; code extent
is distinguished from trailing literals/tables. Return instructions agree:
`ret 8`. The same-invocation Detailed MAP binds source lines464..562 at 0:0C80..0:1491. Complete instruction differences, mask sites and named DS backing checks are frozen in `.scratch/auction-last/evidence.json`.
Probe SHA-256: `c202d46238f584fdfd56010d02a84709d0642b590e871d27b248ba9dab1251b8`.

The raw-Word probe compiles against the actual locked external PAS snapshot,
whose hashes are unchanged. Only AUKTION declarations/bodies are changed.
The two Word-pair types are zero-storage aliases; high/low word ordering
follows the native little-endian LongInt call ABI. No guessed callee,
new allocation, external signature edit or helper provider is introduced.
The five exact code members and six bounded codegen gaps are kept distinct;
existing typed-callee proposals are not used as proof for this raw-Word build.
Whole regeneration/build/NE comparison, fifteen patch-generator tests and
docs checks pass. Gameplay, raw-link equality and managed byte verdicts are
not claimed. Reference SHA-256 remains unchanged.

### Auction setup timer, 5:1940

**Candidate, measured:** native code 49 bytes /
19 instructions; isolated candidate
49 bytes / 19 instructions.
All code bytes agree after excluding call operands and DS/CS addresses; field widths, stack slots, branches and return cleanup are included.

Native inventory extent is49 bytes; code extent
is distinguished from trailing literals/tables. Return instructions agree:
`retf 8`. The two timer fixtures use the complete-return checker `.scratch/auction-check-probes.py` and r4 compiler logs; they preserve the actual published owner and Sender/Self ABI. Their own isolated executable hash follows.
Probe SHA-256: `f8de935fcfc48283b122b4e41f91c6c43e297b3adb043d70e925f2b27a1b36b5`.

The raw-Word probe compiles against the actual locked external PAS snapshot,
whose hashes are unchanged. Only AUKTION declarations/bodies are changed.
The two Word-pair types are zero-storage aliases; high/low word ordering
follows the native little-endian LongInt call ABI. No guessed callee,
new allocation, external signature edit or helper provider is introduced.
The five exact code members and six bounded codegen gaps are kept distinct;
existing typed-callee proposals are not used as proof for this raw-Word build.
Whole regeneration/build/NE comparison, fifteen patch-generator tests and
docs checks pass. Gameplay, raw-link equality and managed byte verdicts are
not claimed. Reference SHA-256 remains unchanged.

### Auction title press, 5:1b77

**Candidate, measured:** native code 214 bytes /
78 instructions; isolated candidate
214 bytes / 78 instructions.
All code bytes agree after excluding call operands and DS/CS addresses; field widths, stack slots, branches and return cleanup are included.

Native inventory extent is214 bytes; code extent
is distinguished from trailing literals/tables. Return instructions agree:
`retf 0x10`. The same-invocation Detailed MAP binds source lines1137..1154 at 0:23CB..0:24A1. Complete instruction differences, mask sites and named DS backing checks are frozen in `.scratch/auction-last/evidence.json`.
Probe SHA-256: `c202d46238f584fdfd56010d02a84709d0642b590e871d27b248ba9dab1251b8`.

The raw-Word probe compiles against the actual locked external PAS snapshot,
whose hashes are unchanged. Only AUKTION declarations/bodies are changed.
The two Word-pair types are zero-storage aliases; high/low word ordering
follows the native little-endian LongInt call ABI. No guessed callee,
new allocation, external signature edit or helper provider is introduced.
The five exact code members and six bounded codegen gaps are kept distinct;
existing typed-callee proposals are not used as proof for this raw-Word build.
Whole regeneration/build/NE comparison, fifteen patch-generator tests and
docs checks pass. Gameplay, raw-link equality and managed byte verdicts are
not claimed. Reference SHA-256 remains unchanged.

### Auction keyboard input, 5:26e4

**Candidate, measured:** native code 540 bytes /
183 instructions; isolated candidate
540 bytes / 183 instructions.
All code bytes agree after excluding call operands and DS/CS addresses; field widths, stack slots, branches and return cleanup are included.

Native inventory extent is540 bytes; code extent
is distinguished from trailing literals/tables. Return instructions agree:
`retf 0xe`. The same-invocation Detailed MAP binds source lines1274..1297 at 0:2C93..0:2EAF. Complete instruction differences, mask sites and named DS backing checks are frozen in `.scratch/auction-last/evidence.json`.
Probe SHA-256: `c202d46238f584fdfd56010d02a84709d0642b590e871d27b248ba9dab1251b8`.

The raw-Word probe compiles against the actual locked external PAS snapshot,
whose hashes are unchanged. Only AUKTION declarations/bodies are changed.
The two Word-pair types are zero-storage aliases; high/low word ordering
follows the native little-endian LongInt call ABI. No guessed callee,
new allocation, external signature edit or helper provider is introduced.
The five exact code members and six bounded codegen gaps are kept distinct;
existing typed-callee proposals are not used as proof for this raw-Word build.
Whole regeneration/build/NE comparison, fifteen patch-generator tests and
docs checks pass. Gameplay, raw-link equality and managed byte verdicts are
not claimed. Reference SHA-256 remains unchanged.

### Auction button press, 5:1e23

**Candidate, measured:** native code 995 bytes /
352 instructions; isolated candidate
995 bytes / 352 instructions.
All code bytes agree after excluding call operands and DS/CS addresses; field widths, stack slots, branches and return cleanup are included.

Native inventory extent is995 bytes; code extent
is distinguished from trailing literals/tables. Return instructions agree:
`retf 0x10`. The same-invocation Detailed MAP binds source lines1197..1240 at 0:2677..0:2A5A. Complete instruction differences, mask sites and named DS backing checks are frozen in `.scratch/auction-last/evidence.json`.
Probe SHA-256: `c202d46238f584fdfd56010d02a84709d0642b590e871d27b248ba9dab1251b8`.

The raw-Word probe compiles against the actual locked external PAS snapshot,
whose hashes are unchanged. Only AUKTION declarations/bodies are changed.
The two Word-pair types are zero-storage aliases; high/low word ordering
follows the native little-endian LongInt call ABI. No guessed callee,
new allocation, external signature edit or helper provider is introduced.
The five exact code members and six bounded codegen gaps are kept distinct;
existing typed-callee proposals are not used as proof for this raw-Word build.
Whole regeneration/build/NE comparison, fifteen patch-generator tests and
docs checks pass. Gameplay, raw-link equality and managed byte verdicts are
not claimed. Reference SHA-256 remains unchanged.

### Native owner TControl24.Slot08, 24:00B3

**Reviewed source ownership; candidate, measured.** The native display label
`Proc24_00B3` and native extent remain unchanged. Its sole source Symbol
is now `TControl24.Slot08` in SEG24.PAS. A fresh public
`change_source_binding` preview/apply used its current metadata digest plus
source, generator, original, claim, probe EXE/MAP and verification hashes.
The staged Pascal definition was unique; the managed writer preserves
binding history and clears any old verdict. Review/apply receipts are
`.scratch/owned-01-00b3-review.json` and `-applied.json`.

The complete canonical body is 7 bytes, agreeing with
native outside direct-call operands in the final measured ownership probe.
`uv run --frozen python .scratch/g04-migration-sequence/verify.py` checks
all33 native bodies, nine canonical owning VMTs, actual internal/import
edges and13 direct legacy/helper/ancestor paths; no view or bridge VMT is
retained. Empty destructor source uses the compiler lifecycle protocol;
ordinary native no-ops retain empty bodies. No redundant legacy free wrapper is retained; addressless view support uses its nonvirtual static ancestor helper where required.

Steps1..5 never construct the partial root inherited from its layout view.
Step6 detaches that staging ancestor and installs the real nine field bytes;
all five slot providers are canonical before the first owning constructor.
Every derived constructor is gated on all inherited/new native providers.
All eleven obsolete all-Word constructor/destructor free APIs have no
source consumers and disappear individually; bridges add no fields or
virtual slots and are never instantiated. Native getters/flag setters
remain canonical free definitions.

This individual stage/rebind/finish passed the full locked regeneration,
whole-program DCC build and NE comparison, fifteen anchored-patch tests,
four qualified-binding regressions and the unchanged1304-row full-symbol
binding assertion. Raw main-link identity, runtime gameplay and stored byte
verdicts are not claimed.

### Native owner TControl24.Slot0C, 24:00BA

**Reviewed source ownership; candidate, measured.** The native display label
`Proc24_00BA` and native extent remain unchanged. Its sole source Symbol
is now `TControl24.Slot0C` in SEG24.PAS. A fresh public
`change_source_binding` preview/apply used its current metadata digest plus
source, generator, original, claim, probe EXE/MAP and verification hashes.
The staged Pascal definition was unique; the managed writer preserves
binding history and clears any old verdict. Review/apply receipts are
`.scratch/owned-02-00ba-review.json` and `-applied.json`.

The complete canonical body is 42 bytes, agreeing with
native outside direct-call operands in the final measured ownership probe.
`uv run --frozen python .scratch/g04-migration-sequence/verify.py` checks
all33 native bodies, nine canonical owning VMTs, actual internal/import
edges and13 direct legacy/helper/ancestor paths; no view or bridge VMT is
retained. Empty destructor source uses the compiler lifecycle protocol;
ordinary native no-ops retain empty bodies. No redundant legacy free wrapper is retained; addressless view support uses its nonvirtual static ancestor helper where required.

Steps1..5 never construct the partial root inherited from its layout view.
Step6 detaches that staging ancestor and installs the real nine field bytes;
all five slot providers are canonical before the first owning constructor.
Every derived constructor is gated on all inherited/new native providers.
All eleven obsolete all-Word constructor/destructor free APIs have no
source consumers and disappear individually; bridges add no fields or
virtual slots and are never instantiated. Native getters/flag setters
remain canonical free definitions.

This individual stage/rebind/finish passed the full locked regeneration,
whole-program DCC build and NE comparison, fifteen anchored-patch tests,
four qualified-binding regressions and the unchanged1304-row full-symbol
binding assertion. Raw main-link identity, runtime gameplay and stored byte
verdicts are not claimed.

### Native owner TControl24.Slot10, 24:00E4

**Reviewed source ownership; candidate, measured.** The native display label
`Proc24_00E4` and native extent remain unchanged. Its sole source Symbol
is now `TControl24.Slot10` in SEG24.PAS. A fresh public
`change_source_binding` preview/apply used its current metadata digest plus
source, generator, original, claim, probe EXE/MAP and verification hashes.
The staged Pascal definition was unique; the managed writer preserves
binding history and clears any old verdict. Review/apply receipts are
`.scratch/owned-03-00e4-review.json` and `-applied.json`.

The complete canonical body is 50 bytes, agreeing with
native outside direct-call operands in the final measured ownership probe.
`uv run --frozen python .scratch/g04-migration-sequence/verify.py` checks
all33 native bodies, nine canonical owning VMTs, actual internal/import
edges and13 direct legacy/helper/ancestor paths; no view or bridge VMT is
retained. Empty destructor source uses the compiler lifecycle protocol;
ordinary native no-ops retain empty bodies. No redundant legacy free wrapper is retained; addressless view support uses its nonvirtual static ancestor helper where required.

Steps1..5 never construct the partial root inherited from its layout view.
Step6 detaches that staging ancestor and installs the real nine field bytes;
all five slot providers are canonical before the first owning constructor.
Every derived constructor is gated on all inherited/new native providers.
All eleven obsolete all-Word constructor/destructor free APIs have no
source consumers and disappear individually; bridges add no fields or
virtual slots and are never instantiated. Native getters/flag setters
remain canonical free definitions.

This individual stage/rebind/finish passed the full locked regeneration,
whole-program DCC build and NE comparison, fifteen anchored-patch tests,
four qualified-binding regressions and the unchanged1304-row full-symbol
binding assertion. Raw main-link identity, runtime gameplay and stored byte
verdicts are not claimed.

### Native owner TControl24.Slot14, 24:0116

**Reviewed source ownership; candidate, measured.** The native display label
`Proc24_0116` and native extent remain unchanged. Its sole source Symbol
is now `TControl24.Slot14` in SEG24.PAS. A fresh public
`change_source_binding` preview/apply used its current metadata digest plus
source, generator, original, claim, probe EXE/MAP and verification hashes.
The staged Pascal definition was unique; the managed writer preserves
binding history and clears any old verdict. Review/apply receipts are
`.scratch/owned-04-0116-review.json` and `-applied.json`.

The complete canonical body is 7 bytes, agreeing with
native outside direct-call operands in the final measured ownership probe.
`uv run --frozen python .scratch/g04-migration-sequence/verify.py` checks
all33 native bodies, nine canonical owning VMTs, actual internal/import
edges and13 direct legacy/helper/ancestor paths; no view or bridge VMT is
retained. Empty destructor source uses the compiler lifecycle protocol;
ordinary native no-ops retain empty bodies. The retained legacy path adds 23 wrapper bytes and 23 helper bytes in the final isolated build; both are unmatched/addressless and preserve cleanup 8.

Steps1..5 never construct the partial root inherited from its layout view.
Step6 detaches that staging ancestor and installs the real nine field bytes;
all five slot providers are canonical before the first owning constructor.
Every derived constructor is gated on all inherited/new native providers.
All eleven obsolete all-Word constructor/destructor free APIs have no
source consumers and disappear individually; bridges add no fields or
virtual slots and are never instantiated. Native getters/flag setters
remain canonical free definitions.

This individual stage/rebind/finish passed the full locked regeneration,
whole-program DCC build and NE comparison, fifteen anchored-patch tests,
four qualified-binding regressions and the unchanged1304-row full-symbol
binding assertion. Raw main-link identity, runtime gameplay and stored byte
verdicts are not claimed.

### Native owner TControl24.Slot18, 24:011D

**Reviewed source ownership; candidate, measured.** The native display label
`Proc24_011D` and native extent remain unchanged. Its sole source Symbol
is now `TControl24.Slot18` in SEG24.PAS. A fresh public
`change_source_binding` preview/apply used its current metadata digest plus
source, generator, original, claim, probe EXE/MAP and verification hashes.
The staged Pascal definition was unique; the managed writer preserves
binding history and clears any old verdict. Review/apply receipts are
`.scratch/owned-05-011d-review.json` and `-applied.json`.

The complete canonical body is 100 bytes, agreeing with
native outside direct-call operands in the final measured ownership probe.
`uv run --frozen python .scratch/g04-migration-sequence/verify.py` checks
all33 native bodies, nine canonical owning VMTs, actual internal/import
edges and13 direct legacy/helper/ancestor paths; no view or bridge VMT is
retained. Empty destructor source uses the compiler lifecycle protocol;
ordinary native no-ops retain empty bodies. No redundant legacy free wrapper is retained; addressless view support uses its nonvirtual static ancestor helper where required.

Steps1..5 never construct the partial root inherited from its layout view.
Step6 detaches that staging ancestor and installs the real nine field bytes;
all five slot providers are canonical before the first owning constructor.
Every derived constructor is gated on all inherited/new native providers.
All eleven obsolete all-Word constructor/destructor free APIs have no
source consumers and disappear individually; bridges add no fields or
virtual slots and are never instantiated. Native getters/flag setters
remain canonical free definitions.

This individual stage/rebind/finish passed the full locked regeneration,
whole-program DCC build and NE comparison, fifteen anchored-patch tests,
four qualified-binding regressions and the unchanged1304-row full-symbol
binding assertion. Raw main-link identity, runtime gameplay and stored byte
verdicts are not claimed.

### Native owner TControl24.Proc24_003E, 24:003E

**Reviewed source ownership; candidate, measured.** The native display label
`Proc24_003E` and native extent remain unchanged. Its sole source Symbol
is now `TControl24.Proc24_003E` in SEG24.PAS. A fresh public
`change_source_binding` preview/apply used its current metadata digest plus
source, generator, original, claim, probe EXE/MAP and verification hashes.
The staged Pascal definition was unique; the managed writer preserves
binding history and clears any old verdict. Review/apply receipts are
`.scratch/owned-06-003e-review.json` and `-applied.json`.

The complete canonical body is 15 bytes, agreeing with
native outside direct-call operands in the final measured ownership probe.
`uv run --frozen python .scratch/g04-migration-sequence/verify.py` checks
all33 native bodies, nine canonical owning VMTs, actual internal/import
edges and13 direct legacy/helper/ancestor paths; no view or bridge VMT is
retained. Empty destructor source uses the compiler lifecycle protocol;
ordinary native no-ops retain empty bodies. No redundant legacy free wrapper is retained; addressless view support uses its nonvirtual static ancestor helper where required.

Steps1..5 never construct the partial root inherited from its layout view.
Step6 detaches that staging ancestor and installs the real nine field bytes;
all five slot providers are canonical before the first owning constructor.
Every derived constructor is gated on all inherited/new native providers.
All eleven obsolete all-Word constructor/destructor free APIs have no
source consumers and disappear individually; bridges add no fields or
virtual slots and are never instantiated. Native getters/flag setters
remain canonical free definitions.

This individual stage/rebind/finish passed the full locked regeneration,
whole-program DCC build and NE comparison, fifteen anchored-patch tests,
four qualified-binding regressions and the unchanged1304-row full-symbol
binding assertion. Raw main-link identity, runtime gameplay and stored byte
verdicts are not claimed.

### Native owner TControl24.Proc24_0002, 24:0002

**Reviewed source ownership; candidate, measured.** The native display label
`Proc24_0002` and native extent remain unchanged. Its sole source Symbol
is now `TControl24.Proc24_0002` in SEG24.PAS. A fresh public
`change_source_binding` preview/apply used its current metadata digest plus
source, generator, original, claim, probe EXE/MAP and verification hashes.
The staged Pascal definition was unique; the managed writer preserves
binding history and clears any old verdict. Review/apply receipts are
`.scratch/owned-07-0002-review.json` and `-applied.json`.

The complete canonical body is 60 bytes, agreeing with
native outside direct-call operands in the final measured ownership probe.
`uv run --frozen python .scratch/g04-migration-sequence/verify.py` checks
all33 native bodies, nine canonical owning VMTs, actual internal/import
edges and13 direct legacy/helper/ancestor paths; no view or bridge VMT is
retained. Empty destructor source uses the compiler lifecycle protocol;
ordinary native no-ops retain empty bodies. No redundant legacy free wrapper is retained; addressless view support uses its nonvirtual static ancestor helper where required.

Steps1..5 never construct the partial root inherited from its layout view.
Step6 detaches that staging ancestor and installs the real nine field bytes;
all five slot providers are canonical before the first owning constructor.
Every derived constructor is gated on all inherited/new native providers.
All eleven obsolete all-Word constructor/destructor free APIs have no
source consumers and disappear individually; bridges add no fields or
virtual slots and are never instantiated. Native getters/flag setters
remain canonical free definitions.

This individual stage/rebind/finish passed the full locked regeneration,
whole-program DCC build and NE comparison, fifteen anchored-patch tests,
four qualified-binding regressions and the unchanged1304-row full-symbol
binding assertion. Raw main-link identity, runtime gameplay and stored byte
verdicts are not claimed.

### Native owner TLabel24.Proc24_02A2, 24:02A2

**Reviewed source ownership; candidate, measured.** The native display label
`Proc24_02A2` and native extent remain unchanged. Its sole source Symbol
is now `TLabel24.Proc24_02A2` in SEG24.PAS. A fresh public
`change_source_binding` preview/apply used its current metadata digest plus
source, generator, original, claim, probe EXE/MAP and verification hashes.
The staged Pascal definition was unique; the managed writer preserves
binding history and clears any old verdict. Review/apply receipts are
`.scratch/owned-08-02a2-review.json` and `-applied.json`.

The complete canonical body is 116 bytes, agreeing with
native outside direct-call operands in the final measured ownership probe.
`uv run --frozen python .scratch/g04-migration-sequence/verify.py` checks
all33 native bodies, nine canonical owning VMTs, actual internal/import
edges and13 direct legacy/helper/ancestor paths; no view or bridge VMT is
retained. Empty destructor source uses the compiler lifecycle protocol;
ordinary native no-ops retain empty bodies. No redundant legacy free wrapper is retained; addressless view support uses its nonvirtual static ancestor helper where required.

Steps1..5 never construct the partial root inherited from its layout view.
Step6 detaches that staging ancestor and installs the real nine field bytes;
all five slot providers are canonical before the first owning constructor.
Every derived constructor is gated on all inherited/new native providers.
All eleven obsolete all-Word constructor/destructor free APIs have no
source consumers and disappear individually; bridges add no fields or
virtual slots and are never instantiated. Native getters/flag setters
remain canonical free definitions.

This individual stage/rebind/finish passed the full locked regeneration,
whole-program DCC build and NE comparison, fifteen anchored-patch tests,
four qualified-binding regressions and the unchanged1304-row full-symbol
binding assertion. Raw main-link identity, runtime gameplay and stored byte
verdicts are not claimed.

### Native owner TPercent24.Slot14, 24:01DC

**Reviewed source ownership; candidate, measured.** The native display label
`Proc24_01DC` and native extent remain unchanged. Its sole source Symbol
is now `TPercent24.Slot14` in SEG24.PAS. A fresh public
`change_source_binding` preview/apply used its current metadata digest plus
source, generator, original, claim, probe EXE/MAP and verification hashes.
The staged Pascal definition was unique; the managed writer preserves
binding history and clears any old verdict. Review/apply receipts are
`.scratch/owned-09-01dc-review.json` and `-applied.json`.

The complete canonical body is 198 bytes, agreeing with
native outside direct-call operands in the final measured ownership probe.
`uv run --frozen python .scratch/g04-migration-sequence/verify.py` checks
all33 native bodies, nine canonical owning VMTs, actual internal/import
edges and13 direct legacy/helper/ancestor paths; no view or bridge VMT is
retained. Empty destructor source uses the compiler lifecycle protocol;
ordinary native no-ops retain empty bodies. No redundant legacy free wrapper is retained; addressless view support uses its nonvirtual static ancestor helper where required.

Steps1..5 never construct the partial root inherited from its layout view.
Step6 detaches that staging ancestor and installs the real nine field bytes;
all five slot providers are canonical before the first owning constructor.
Every derived constructor is gated on all inherited/new native providers.
All eleven obsolete all-Word constructor/destructor free APIs have no
source consumers and disappear individually; bridges add no fields or
virtual slots and are never instantiated. Native getters/flag setters
remain canonical free definitions.

This individual stage/rebind/finish passed the full locked regeneration,
whole-program DCC build and NE comparison, fifteen anchored-patch tests,
four qualified-binding regressions and the unchanged1304-row full-symbol
binding assertion. Raw main-link identity, runtime gameplay and stored byte
verdicts are not claimed.

### Native owner TPercent24.Proc24_0181, 24:0181

**Reviewed source ownership; candidate, measured.** The native display label
`Proc24_0181` and native extent remain unchanged. Its sole source Symbol
is now `TPercent24.Proc24_0181` in SEG24.PAS. A fresh public
`change_source_binding` preview/apply used its current metadata digest plus
source, generator, original, claim, probe EXE/MAP and verification hashes.
The staged Pascal definition was unique; the managed writer preserves
binding history and clears any old verdict. Review/apply receipts are
`.scratch/owned-10-0181-review.json` and `-applied.json`.

The complete canonical body is 91 bytes, agreeing with
native outside direct-call operands in the final measured ownership probe.
`uv run --frozen python .scratch/g04-migration-sequence/verify.py` checks
all33 native bodies, nine canonical owning VMTs, actual internal/import
edges and13 direct legacy/helper/ancestor paths; no view or bridge VMT is
retained. Empty destructor source uses the compiler lifecycle protocol;
ordinary native no-ops retain empty bodies. No redundant legacy free wrapper is retained; addressless view support uses its nonvirtual static ancestor helper where required.

Steps1..5 never construct the partial root inherited from its layout view.
Step6 detaches that staging ancestor and installs the real nine field bytes;
all five slot providers are canonical before the first owning constructor.
Every derived constructor is gated on all inherited/new native providers.
All eleven obsolete all-Word constructor/destructor free APIs have no
source consumers and disappear individually; bridges add no fields or
virtual slots and are never instantiated. Native getters/flag setters
remain canonical free definitions.

This individual stage/rebind/finish passed the full locked regeneration,
whole-program DCC build and NE comparison, fifteen anchored-patch tests,
four qualified-binding regressions and the unchanged1304-row full-symbol
binding assertion. Raw main-link identity, runtime gameplay and stored byte
verdicts are not claimed.

### Native owner TToggle24.Slot14, 24:05D6

**Reviewed source ownership; candidate, measured.** The native display label
`Proc24_05D6` and native extent remain unchanged. Its sole source Symbol
is now `TToggle24.Slot14` in SEG24.PAS. A fresh public
`change_source_binding` preview/apply used its current metadata digest plus
source, generator, original, claim, probe EXE/MAP and verification hashes.
The staged Pascal definition was unique; the managed writer preserves
binding history and clears any old verdict. Review/apply receipts are
`.scratch/owned-11-05d6-review.json` and `-applied.json`.

The complete canonical body is 144 bytes, agreeing with
native outside direct-call operands in the final measured ownership probe.
`uv run --frozen python .scratch/g04-migration-sequence/verify.py` checks
all33 native bodies, nine canonical owning VMTs, actual internal/import
edges and13 direct legacy/helper/ancestor paths; no view or bridge VMT is
retained. Empty destructor source uses the compiler lifecycle protocol;
ordinary native no-ops retain empty bodies. The retained legacy path adds 23 wrapper bytes and 23 helper bytes in the final isolated build; both are unmatched/addressless and preserve cleanup 8.

Steps1..5 never construct the partial root inherited from its layout view.
Step6 detaches that staging ancestor and installs the real nine field bytes;
all five slot providers are canonical before the first owning constructor.
Every derived constructor is gated on all inherited/new native providers.
All eleven obsolete all-Word constructor/destructor free APIs have no
source consumers and disappear individually; bridges add no fields or
virtual slots and are never instantiated. Native getters/flag setters
remain canonical free definitions.

This individual stage/rebind/finish passed the full locked regeneration,
whole-program DCC build and NE comparison, fifteen anchored-patch tests,
four qualified-binding regressions and the unchanged1304-row full-symbol
binding assertion. Raw main-link identity, runtime gameplay and stored byte
verdicts are not claimed.

### Native owner TToggle24.Slot1C, 24:0725

**Reviewed source ownership; candidate, measured.** The native display label
`Proc24_0725` and native extent remain unchanged. Its sole source Symbol
is now `TToggle24.Slot1C` in SEG24.PAS. A fresh public
`change_source_binding` preview/apply used its current metadata digest plus
source, generator, original, claim, probe EXE/MAP and verification hashes.
The staged Pascal definition was unique; the managed writer preserves
binding history and clears any old verdict. Review/apply receipts are
`.scratch/owned-12-0725-review.json` and `-applied.json`.

The complete canonical body is 7 bytes, agreeing with
native outside direct-call operands in the final measured ownership probe.
`uv run --frozen python .scratch/g04-migration-sequence/verify.py` checks
all33 native bodies, nine canonical owning VMTs, actual internal/import
edges and13 direct legacy/helper/ancestor paths; no view or bridge VMT is
retained. Empty destructor source uses the compiler lifecycle protocol;
ordinary native no-ops retain empty bodies. The retained legacy path adds 24 wrapper bytes and 17 helper bytes in the final isolated build; both are unmatched/addressless and preserve cleanup 4.

Steps1..5 never construct the partial root inherited from its layout view.
Step6 detaches that staging ancestor and installs the real nine field bytes;
all five slot providers are canonical before the first owning constructor.
Every derived constructor is gated on all inherited/new native providers.
All eleven obsolete all-Word constructor/destructor free APIs have no
source consumers and disappear individually; bridges add no fields or
virtual slots and are never instantiated. Native getters/flag setters
remain canonical free definitions.

This individual stage/rebind/finish passed the full locked regeneration,
whole-program DCC build and NE comparison, fifteen anchored-patch tests,
four qualified-binding regressions and the unchanged1304-row full-symbol
binding assertion. Raw main-link identity, runtime gameplay and stored byte
verdicts are not claimed.

### Native owner TToggle24.Proc24_0559, 24:0559

**Reviewed source ownership; candidate, measured.** The native display label
`Proc24_0559` and native extent remain unchanged. Its sole source Symbol
is now `TToggle24.Proc24_0559` in SEG24.PAS. A fresh public
`change_source_binding` preview/apply used its current metadata digest plus
source, generator, original, claim, probe EXE/MAP and verification hashes.
The staged Pascal definition was unique; the managed writer preserves
binding history and clears any old verdict. Review/apply receipts are
`.scratch/owned-13-0559-review.json` and `-applied.json`.

The complete canonical body is 125 bytes, agreeing with
native outside direct-call operands in the final measured ownership probe.
`uv run --frozen python .scratch/g04-migration-sequence/verify.py` checks
all33 native bodies, nine canonical owning VMTs, actual internal/import
edges and13 direct legacy/helper/ancestor paths; no view or bridge VMT is
retained. Empty destructor source uses the compiler lifecycle protocol;
ordinary native no-ops retain empty bodies. No redundant legacy free wrapper is retained; addressless view support uses its nonvirtual static ancestor helper where required.

Steps1..5 never construct the partial root inherited from its layout view.
Step6 detaches that staging ancestor and installs the real nine field bytes;
all five slot providers are canonical before the first owning constructor.
Every derived constructor is gated on all inherited/new native providers.
All eleven obsolete all-Word constructor/destructor free APIs have no
source consumers and disappear individually; bridges add no fields or
virtual slots and are never instantiated. Native getters/flag setters
remain canonical free definitions.

This individual stage/rebind/finish passed the full locked regeneration,
whole-program DCC build and NE comparison, fifteen anchored-patch tests,
four qualified-binding regressions and the unchanged1304-row full-symbol
binding assertion. Raw main-link identity, runtime gameplay and stored byte
verdicts are not claimed.

### Native owner TExtendedToggle24.Proc24_072C, 24:072C

**Reviewed source ownership; candidate, measured.** The native display label
`Proc24_072C` and native extent remain unchanged. Its sole source Symbol
is now `TExtendedToggle24.Proc24_072C` in SEG24.PAS. A fresh public
`change_source_binding` preview/apply used its current metadata digest plus
source, generator, original, claim, probe EXE/MAP and verification hashes.
The staged Pascal definition was unique; the managed writer preserves
binding history and clears any old verdict. Review/apply receipts are
`.scratch/owned-14-072c-review.json` and `-applied.json`.

The complete canonical body is 107 bytes, agreeing with
native outside direct-call operands in the final measured ownership probe.
`uv run --frozen python .scratch/g04-migration-sequence/verify.py` checks
all33 native bodies, nine canonical owning VMTs, actual internal/import
edges and13 direct legacy/helper/ancestor paths; no view or bridge VMT is
retained. Empty destructor source uses the compiler lifecycle protocol;
ordinary native no-ops retain empty bodies. No redundant legacy free wrapper is retained; addressless view support uses its nonvirtual static ancestor helper where required.

Steps1..5 never construct the partial root inherited from its layout view.
Step6 detaches that staging ancestor and installs the real nine field bytes;
all five slot providers are canonical before the first owning constructor.
Every derived constructor is gated on all inherited/new native providers.
All eleven obsolete all-Word constructor/destructor free APIs have no
source consumers and disappear individually; bridges add no fields or
virtual slots and are never instantiated. Native getters/flag setters
remain canonical free definitions.

This individual stage/rebind/finish passed the full locked regeneration,
whole-program DCC build and NE comparison, fifteen anchored-patch tests,
four qualified-binding regressions and the unchanged1304-row full-symbol
binding assertion. Raw main-link identity, runtime gameplay and stored byte
verdicts are not claimed.

### Native owner TText24.Slot14, 24:19C0

**Reviewed source ownership; candidate, measured.** The native display label
`Proc24_19C0` and native extent remain unchanged. Its sole source Symbol
is now `TText24.Slot14` in SEG24.PAS. A fresh public
`change_source_binding` preview/apply used its current metadata digest plus
source, generator, original, claim, probe EXE/MAP and verification hashes.
The staged Pascal definition was unique; the managed writer preserves
binding history and clears any old verdict. Review/apply receipts are
`.scratch/owned-15-19c0-review.json` and `-applied.json`.

The complete canonical body is 23 bytes, agreeing with
native outside direct-call operands in the final measured ownership probe.
`uv run --frozen python .scratch/g04-migration-sequence/verify.py` checks
all33 native bodies, nine canonical owning VMTs, actual internal/import
edges and13 direct legacy/helper/ancestor paths; no view or bridge VMT is
retained. Empty destructor source uses the compiler lifecycle protocol;
ordinary native no-ops retain empty bodies. The retained legacy path adds 23 wrapper bytes and 23 helper bytes in the final isolated build; both are unmatched/addressless and preserve cleanup 8.

Steps1..5 never construct the partial root inherited from its layout view.
Step6 detaches that staging ancestor and installs the real nine field bytes;
all five slot providers are canonical before the first owning constructor.
Every derived constructor is gated on all inherited/new native providers.
All eleven obsolete all-Word constructor/destructor free APIs have no
source consumers and disappear individually; bridges add no fields or
virtual slots and are never instantiated. Native getters/flag setters
remain canonical free definitions.

This individual stage/rebind/finish passed the full locked regeneration,
whole-program DCC build and NE comparison, fifteen anchored-patch tests,
four qualified-binding regressions and the unchanged1304-row full-symbol
binding assertion. Raw main-link identity, runtime gameplay and stored byte
verdicts are not claimed.

### Native owner TText24.Proc24_1930, 24:1930

**Reviewed source ownership; candidate, measured.** The native display label
`Proc24_1930` and native extent remain unchanged. Its sole source Symbol
is now `TText24.Proc24_1930` in SEG24.PAS. A fresh public
`change_source_binding` preview/apply used its current metadata digest plus
source, generator, original, claim, probe EXE/MAP and verification hashes.
The staged Pascal definition was unique; the managed writer preserves
binding history and clears any old verdict. Review/apply receipts are
`.scratch/owned-16-1930-review.json` and `-applied.json`.

The complete canonical body is 144 bytes, agreeing with
native outside direct-call operands in the final measured ownership probe.
`uv run --frozen python .scratch/g04-migration-sequence/verify.py` checks
all33 native bodies, nine canonical owning VMTs, actual internal/import
edges and13 direct legacy/helper/ancestor paths; no view or bridge VMT is
retained. Empty destructor source uses the compiler lifecycle protocol;
ordinary native no-ops retain empty bodies. No redundant legacy free wrapper is retained; addressless view support uses its nonvirtual static ancestor helper where required.

Steps1..5 never construct the partial root inherited from its layout view.
Step6 detaches that staging ancestor and installs the real nine field bytes;
all five slot providers are canonical before the first owning constructor.
Every derived constructor is gated on all inherited/new native providers.
All eleven obsolete all-Word constructor/destructor free APIs have no
source consumers and disappear individually; bridges add no fields or
virtual slots and are never instantiated. Native getters/flag setters
remain canonical free definitions.

This individual stage/rebind/finish passed the full locked regeneration,
whole-program DCC build and NE comparison, fifteen anchored-patch tests,
four qualified-binding regressions and the unchanged1304-row full-symbol
binding assertion. Raw main-link identity, runtime gameplay and stored byte
verdicts are not claimed.

### Native owner TButton24.Slot14, 24:08CB

**Reviewed source ownership; candidate, measured.** The native display label
`Proc24_08CB` and native extent remain unchanged. Its sole source Symbol
is now `TButton24.Slot14` in SEG24.PAS. A fresh public
`change_source_binding` preview/apply used its current metadata digest plus
source, generator, original, claim, probe EXE/MAP and verification hashes.
The staged Pascal definition was unique; the managed writer preserves
binding history and clears any old verdict. Review/apply receipts are
`.scratch/owned-17-08cb-review.json` and `-applied.json`.

The complete canonical body is 141 bytes, agreeing with
native outside direct-call operands in the final measured ownership probe.
`uv run --frozen python .scratch/g04-migration-sequence/verify.py` checks
all33 native bodies, nine canonical owning VMTs, actual internal/import
edges and13 direct legacy/helper/ancestor paths; no view or bridge VMT is
retained. Empty destructor source uses the compiler lifecycle protocol;
ordinary native no-ops retain empty bodies. The retained legacy path adds 23 wrapper bytes and 23 helper bytes in the final isolated build; both are unmatched/addressless and preserve cleanup 8.

Steps1..5 never construct the partial root inherited from its layout view.
Step6 detaches that staging ancestor and installs the real nine field bytes;
all five slot providers are canonical before the first owning constructor.
Every derived constructor is gated on all inherited/new native providers.
All eleven obsolete all-Word constructor/destructor free APIs have no
source consumers and disappear individually; bridges add no fields or
virtual slots and are never instantiated. Native getters/flag setters
remain canonical free definitions.

This individual stage/rebind/finish passed the full locked regeneration,
whole-program DCC build and NE comparison, fifteen anchored-patch tests,
four qualified-binding regressions and the unchanged1304-row full-symbol
binding assertion. Raw main-link identity, runtime gameplay and stored byte
verdicts are not claimed.

### Native owner TButton24.Slot1C, 24:0958

**Reviewed source ownership; candidate, measured.** The native display label
`Proc24_0958` and native extent remain unchanged. Its sole source Symbol
is now `TButton24.Slot1C` in SEG24.PAS. A fresh public
`change_source_binding` preview/apply used its current metadata digest plus
source, generator, original, claim, probe EXE/MAP and verification hashes.
The staged Pascal definition was unique; the managed writer preserves
binding history and clears any old verdict. Review/apply receipts are
`.scratch/owned-18-0958-review.json` and `-applied.json`.

The complete canonical body is 64 bytes, agreeing with
native outside direct-call operands in the final measured ownership probe.
`uv run --frozen python .scratch/g04-migration-sequence/verify.py` checks
all33 native bodies, nine canonical owning VMTs, actual internal/import
edges and13 direct legacy/helper/ancestor paths; no view or bridge VMT is
retained. Empty destructor source uses the compiler lifecycle protocol;
ordinary native no-ops retain empty bodies. The retained legacy path adds 36 wrapper bytes and 36 helper bytes in the final isolated build; both are unmatched/addressless and preserve cleanup 0xc.

Steps1..5 never construct the partial root inherited from its layout view.
Step6 detaches that staging ancestor and installs the real nine field bytes;
all five slot providers are canonical before the first owning constructor.
Every derived constructor is gated on all inherited/new native providers.
All eleven obsolete all-Word constructor/destructor free APIs have no
source consumers and disappear individually; bridges add no fields or
virtual slots and are never instantiated. Native getters/flag setters
remain canonical free definitions.

This individual stage/rebind/finish passed the full locked regeneration,
whole-program DCC build and NE comparison, fifteen anchored-patch tests,
four qualified-binding regressions and the unchanged1304-row full-symbol
binding assertion. Raw main-link identity, runtime gameplay and stored byte
verdicts are not claimed.

### Native owner TButton24.Slot20, 24:0998

**Reviewed source ownership; candidate, measured.** The native display label
`Proc24_0998` and native extent remain unchanged. Its sole source Symbol
is now `TButton24.Slot20` in SEG24.PAS. A fresh public
`change_source_binding` preview/apply used its current metadata digest plus
source, generator, original, claim, probe EXE/MAP and verification hashes.
The staged Pascal definition was unique; the managed writer preserves
binding history and clears any old verdict. Review/apply receipts are
`.scratch/owned-19-0998-review.json` and `-applied.json`.

The complete canonical body is 83 bytes, agreeing with
native outside direct-call operands in the final measured ownership probe.
`uv run --frozen python .scratch/g04-migration-sequence/verify.py` checks
all33 native bodies, nine canonical owning VMTs, actual internal/import
edges and13 direct legacy/helper/ancestor paths; no view or bridge VMT is
retained. Empty destructor source uses the compiler lifecycle protocol;
ordinary native no-ops retain empty bodies. The retained legacy path adds 36 wrapper bytes and 36 helper bytes in the final isolated build; both are unmatched/addressless and preserve cleanup 0xc.

Steps1..5 never construct the partial root inherited from its layout view.
Step6 detaches that staging ancestor and installs the real nine field bytes;
all five slot providers are canonical before the first owning constructor.
Every derived constructor is gated on all inherited/new native providers.
All eleven obsolete all-Word constructor/destructor free APIs have no
source consumers and disappear individually; bridges add no fields or
virtual slots and are never instantiated. Native getters/flag setters
remain canonical free definitions.

This individual stage/rebind/finish passed the full locked regeneration,
whole-program DCC build and NE comparison, fifteen anchored-patch tests,
four qualified-binding regressions and the unchanged1304-row full-symbol
binding assertion. Raw main-link identity, runtime gameplay and stored byte
verdicts are not claimed.

### Native owner TButton24.Proc24_083B, 24:083B

**Reviewed source ownership; candidate, measured.** The native display label
`Proc24_083B` and native extent remain unchanged. Its sole source Symbol
is now `TButton24.Proc24_083B` in SEG24.PAS. A fresh public
`change_source_binding` preview/apply used its current metadata digest plus
source, generator, original, claim, probe EXE/MAP and verification hashes.
The staged Pascal definition was unique; the managed writer preserves
binding history and clears any old verdict. Review/apply receipts are
`.scratch/owned-20-083b-review.json` and `-applied.json`.

The complete canonical body is 144 bytes, agreeing with
native outside direct-call operands in the final measured ownership probe.
`uv run --frozen python .scratch/g04-migration-sequence/verify.py` checks
all33 native bodies, nine canonical owning VMTs, actual internal/import
edges and13 direct legacy/helper/ancestor paths; no view or bridge VMT is
retained. Empty destructor source uses the compiler lifecycle protocol;
ordinary native no-ops retain empty bodies. No redundant legacy free wrapper is retained; addressless view support uses its nonvirtual static ancestor helper where required.

Steps1..5 never construct the partial root inherited from its layout view.
Step6 detaches that staging ancestor and installs the real nine field bytes;
all five slot providers are canonical before the first owning constructor.
Every derived constructor is gated on all inherited/new native providers.
All eleven obsolete all-Word constructor/destructor free APIs have no
source consumers and disappear individually; bridges add no fields or
virtual slots and are never instantiated. Native getters/flag setters
remain canonical free definitions.

This individual stage/rebind/finish passed the full locked regeneration,
whole-program DCC build and NE comparison, fifteen anchored-patch tests,
four qualified-binding regressions and the unchanged1304-row full-symbol
binding assertion. Raw main-link identity, runtime gameplay and stored byte
verdicts are not claimed.

### Native owner TSlider24.Slot14, 24:0AEC

**Reviewed source ownership; candidate, measured.** The native display label
`Proc24_0AEC` and native extent remain unchanged. Its sole source Symbol
is now `TSlider24.Slot14` in SEG24.PAS. A fresh public
`change_source_binding` preview/apply used its current metadata digest plus
source, generator, original, claim, probe EXE/MAP and verification hashes.
The staged Pascal definition was unique; the managed writer preserves
binding history and clears any old verdict. Review/apply receipts are
`.scratch/owned-21-0aec-review.json` and `-applied.json`.

The complete canonical body is 821 bytes, agreeing with
native outside direct-call operands in the final measured ownership probe.
`uv run --frozen python .scratch/g04-migration-sequence/verify.py` checks
all33 native bodies, nine canonical owning VMTs, actual internal/import
edges and13 direct legacy/helper/ancestor paths; no view or bridge VMT is
retained. Empty destructor source uses the compiler lifecycle protocol;
ordinary native no-ops retain empty bodies. No redundant legacy free wrapper is retained; addressless view support uses its nonvirtual static ancestor helper where required.

Steps1..5 never construct the partial root inherited from its layout view.
Step6 detaches that staging ancestor and installs the real nine field bytes;
all five slot providers are canonical before the first owning constructor.
Every derived constructor is gated on all inherited/new native providers.
All eleven obsolete all-Word constructor/destructor free APIs have no
source consumers and disappear individually; bridges add no fields or
virtual slots and are never instantiated. Native getters/flag setters
remain canonical free definitions.

This individual stage/rebind/finish passed the full locked regeneration,
whole-program DCC build and NE comparison, fifteen anchored-patch tests,
four qualified-binding regressions and the unchanged1304-row full-symbol
binding assertion. Raw main-link identity, runtime gameplay and stored byte
verdicts are not claimed.

### Native owner TSlider24.Slot1C, 24:191B

**Reviewed source ownership; candidate, measured.** The native display label
`Proc24_191B` and native extent remain unchanged. Its sole source Symbol
is now `TSlider24.Slot1C` in SEG24.PAS. A fresh public
`change_source_binding` preview/apply used its current metadata digest plus
source, generator, original, claim, probe EXE/MAP and verification hashes.
The staged Pascal definition was unique; the managed writer preserves
binding history and clears any old verdict. Review/apply receipts are
`.scratch/owned-22-191b-review.json` and `-applied.json`.

The complete canonical body is 7 bytes, agreeing with
native outside direct-call operands in the final measured ownership probe.
`uv run --frozen python .scratch/g04-migration-sequence/verify.py` checks
all33 native bodies, nine canonical owning VMTs, actual internal/import
edges and13 direct legacy/helper/ancestor paths; no view or bridge VMT is
retained. Empty destructor source uses the compiler lifecycle protocol;
ordinary native no-ops retain empty bodies. The retained legacy path adds 24 wrapper bytes and 17 helper bytes in the final isolated build; both are unmatched/addressless and preserve cleanup 4.

Steps1..5 never construct the partial root inherited from its layout view.
Step6 detaches that staging ancestor and installs the real nine field bytes;
all five slot providers are canonical before the first owning constructor.
Every derived constructor is gated on all inherited/new native providers.
All eleven obsolete all-Word constructor/destructor free APIs have no
source consumers and disappear individually; bridges add no fields or
virtual slots and are never instantiated. Native getters/flag setters
remain canonical free definitions.

This individual stage/rebind/finish passed the full locked regeneration,
whole-program DCC build and NE comparison, fifteen anchored-patch tests,
four qualified-binding regressions and the unchanged1304-row full-symbol
binding assertion. Raw main-link identity, runtime gameplay and stored byte
verdicts are not claimed.

### Native owner TSlider24.Slot20, 24:1922

**Reviewed source ownership; candidate, measured.** The native display label
`Proc24_1922` and native extent remain unchanged. Its sole source Symbol
is now `TSlider24.Slot20` in SEG24.PAS. A fresh public
`change_source_binding` preview/apply used its current metadata digest plus
source, generator, original, claim, probe EXE/MAP and verification hashes.
The staged Pascal definition was unique; the managed writer preserves
binding history and clears any old verdict. Review/apply receipts are
`.scratch/owned-23-1922-review.json` and `-applied.json`.

The complete canonical body is 7 bytes, agreeing with
native outside direct-call operands in the final measured ownership probe.
`uv run --frozen python .scratch/g04-migration-sequence/verify.py` checks
all33 native bodies, nine canonical owning VMTs, actual internal/import
edges and13 direct legacy/helper/ancestor paths; no view or bridge VMT is
retained. Empty destructor source uses the compiler lifecycle protocol;
ordinary native no-ops retain empty bodies. The retained legacy path adds 24 wrapper bytes and 17 helper bytes in the final isolated build; both are unmatched/addressless and preserve cleanup 4.

Steps1..5 never construct the partial root inherited from its layout view.
Step6 detaches that staging ancestor and installs the real nine field bytes;
all five slot providers are canonical before the first owning constructor.
Every derived constructor is gated on all inherited/new native providers.
All eleven obsolete all-Word constructor/destructor free APIs have no
source consumers and disappear individually; bridges add no fields or
virtual slots and are never instantiated. Native getters/flag setters
remain canonical free definitions.

This individual stage/rebind/finish passed the full locked regeneration,
whole-program DCC build and NE comparison, fifteen anchored-patch tests,
four qualified-binding regressions and the unchanged1304-row full-symbol
binding assertion. Raw main-link identity, runtime gameplay and stored byte
verdicts are not claimed.

### Native owner TSlider24.Slot24, 24:1929

**Reviewed source ownership; candidate, measured.** The native display label
`Proc24_1929` and native extent remain unchanged. Its sole source Symbol
is now `TSlider24.Slot24` in SEG24.PAS. A fresh public
`change_source_binding` preview/apply used its current metadata digest plus
source, generator, original, claim, probe EXE/MAP and verification hashes.
The staged Pascal definition was unique; the managed writer preserves
binding history and clears any old verdict. Review/apply receipts are
`.scratch/owned-24-1929-review.json` and `-applied.json`.

The complete canonical body is 7 bytes, agreeing with
native outside direct-call operands in the final measured ownership probe.
`uv run --frozen python .scratch/g04-migration-sequence/verify.py` checks
all33 native bodies, nine canonical owning VMTs, actual internal/import
edges and13 direct legacy/helper/ancestor paths; no view or bridge VMT is
retained. Empty destructor source uses the compiler lifecycle protocol;
ordinary native no-ops retain empty bodies. The retained legacy path adds 24 wrapper bytes and 17 helper bytes in the final isolated build; both are unmatched/addressless and preserve cleanup 4.

Steps1..5 never construct the partial root inherited from its layout view.
Step6 detaches that staging ancestor and installs the real nine field bytes;
all five slot providers are canonical before the first owning constructor.
Every derived constructor is gated on all inherited/new native providers.
All eleven obsolete all-Word constructor/destructor free APIs have no
source consumers and disappear individually; bridges add no fields or
virtual slots and are never instantiated. Native getters/flag setters
remain canonical free definitions.

This individual stage/rebind/finish passed the full locked regeneration,
whole-program DCC build and NE comparison, fifteen anchored-patch tests,
four qualified-binding regressions and the unchanged1304-row full-symbol
binding assertion. Raw main-link identity, runtime gameplay and stored byte
verdicts are not claimed.

### Native owner TSlider24.Proc24_09EB, 24:09EB

**Reviewed source ownership; candidate, measured.** The native display label
`Proc24_09EB` and native extent remain unchanged. Its sole source Symbol
is now `TSlider24.Proc24_09EB` in SEG24.PAS. A fresh public
`change_source_binding` preview/apply used its current metadata digest plus
source, generator, original, claim, probe EXE/MAP and verification hashes.
The staged Pascal definition was unique; the managed writer preserves
binding history and clears any old verdict. Review/apply receipts are
`.scratch/owned-25-09eb-review.json` and `-applied.json`.

The complete canonical body is 257 bytes, agreeing with
native outside direct-call operands in the final measured ownership probe.
`uv run --frozen python .scratch/g04-migration-sequence/verify.py` checks
all33 native bodies, nine canonical owning VMTs, actual internal/import
edges and13 direct legacy/helper/ancestor paths; no view or bridge VMT is
retained. Empty destructor source uses the compiler lifecycle protocol;
ordinary native no-ops retain empty bodies. No redundant legacy free wrapper is retained; addressless view support uses its nonvirtual static ancestor helper where required.

Steps1..5 never construct the partial root inherited from its layout view.
Step6 detaches that staging ancestor and installs the real nine field bytes;
all five slot providers are canonical before the first owning constructor.
Every derived constructor is gated on all inherited/new native providers.
All eleven obsolete all-Word constructor/destructor free APIs have no
source consumers and disappear individually; bridges add no fields or
virtual slots and are never instantiated. Native getters/flag setters
remain canonical free definitions.

This individual stage/rebind/finish passed the full locked regeneration,
whole-program DCC build and NE comparison, fifteen anchored-patch tests,
four qualified-binding regressions and the unchanged1304-row full-symbol
binding assertion. Raw main-link identity, runtime gameplay and stored byte
verdicts are not claimed.

### Native owner TList24.Slot14, 24:04ED

**Reviewed source ownership; candidate, measured.** The native display label
`Proc24_04ED` and native extent remain unchanged. Its sole source Symbol
is now `TList24.Slot14` in SEG24.PAS. A fresh public
`change_source_binding` preview/apply used its current metadata digest plus
source, generator, original, claim, probe EXE/MAP and verification hashes.
The staged Pascal definition was unique; the managed writer preserves
binding history and clears any old verdict. Review/apply receipts are
`.scratch/owned-26-04ed-review.json` and `-applied.json`.

The complete canonical body is 101 bytes, agreeing with
native outside direct-call operands in the final measured ownership probe.
`uv run --frozen python .scratch/g04-migration-sequence/verify.py` checks
all33 native bodies, nine canonical owning VMTs, actual internal/import
edges and13 direct legacy/helper/ancestor paths; no view or bridge VMT is
retained. Empty destructor source uses the compiler lifecycle protocol;
ordinary native no-ops retain empty bodies. The retained legacy path adds 23 wrapper bytes and 23 helper bytes in the final isolated build; both are unmatched/addressless and preserve cleanup 8.

Steps1..5 never construct the partial root inherited from its layout view.
Step6 detaches that staging ancestor and installs the real nine field bytes;
all five slot providers are canonical before the first owning constructor.
Every derived constructor is gated on all inherited/new native providers.
All eleven obsolete all-Word constructor/destructor free APIs have no
source consumers and disappear individually; bridges add no fields or
virtual slots and are never instantiated. Native getters/flag setters
remain canonical free definitions.

This individual stage/rebind/finish passed the full locked regeneration,
whole-program DCC build and NE comparison, fifteen anchored-patch tests,
four qualified-binding regressions and the unchanged1304-row full-symbol
binding assertion. Raw main-link identity, runtime gameplay and stored byte
verdicts are not claimed.

### Native owner TList24.Slot1C, 24:0552

**Reviewed source ownership; candidate, measured.** The native display label
`Proc24_0552` and native extent remain unchanged. Its sole source Symbol
is now `TList24.Slot1C` in SEG24.PAS. A fresh public
`change_source_binding` preview/apply used its current metadata digest plus
source, generator, original, claim, probe EXE/MAP and verification hashes.
The staged Pascal definition was unique; the managed writer preserves
binding history and clears any old verdict. Review/apply receipts are
`.scratch/owned-27-0552-review.json` and `-applied.json`.

The complete canonical body is 7 bytes, agreeing with
native outside direct-call operands in the final measured ownership probe.
`uv run --frozen python .scratch/g04-migration-sequence/verify.py` checks
all33 native bodies, nine canonical owning VMTs, actual internal/import
edges and13 direct legacy/helper/ancestor paths; no view or bridge VMT is
retained. Empty destructor source uses the compiler lifecycle protocol;
ordinary native no-ops retain empty bodies. The retained legacy path adds 24 wrapper bytes and 17 helper bytes in the final isolated build; both are unmatched/addressless and preserve cleanup 4.

Steps1..5 never construct the partial root inherited from its layout view.
Step6 detaches that staging ancestor and installs the real nine field bytes;
all five slot providers are canonical before the first owning constructor.
Every derived constructor is gated on all inherited/new native providers.
All eleven obsolete all-Word constructor/destructor free APIs have no
source consumers and disappear individually; bridges add no fields or
virtual slots and are never instantiated. Native getters/flag setters
remain canonical free definitions.

This individual stage/rebind/finish passed the full locked regeneration,
whole-program DCC build and NE comparison, fifteen anchored-patch tests,
four qualified-binding regressions and the unchanged1304-row full-symbol
binding assertion. Raw main-link identity, runtime gameplay and stored byte
verdicts are not claimed.

### Native owner TList24.Slot20, 24:0431

**Reviewed source ownership; candidate, measured.** The native display label
`Proc24_0431` and native extent remain unchanged. Its sole source Symbol
is now `TList24.Slot20` in SEG24.PAS. A fresh public
`change_source_binding` preview/apply used its current metadata digest plus
source, generator, original, claim, probe EXE/MAP and verification hashes.
The staged Pascal definition was unique; the managed writer preserves
binding history and clears any old verdict. Review/apply receipts are
`.scratch/owned-28-0431-review.json` and `-applied.json`.

The complete canonical body is 188 bytes, agreeing with
native outside direct-call operands in the final measured ownership probe.
`uv run --frozen python .scratch/g04-migration-sequence/verify.py` checks
all33 native bodies, nine canonical owning VMTs, actual internal/import
edges and13 direct legacy/helper/ancestor paths; no view or bridge VMT is
retained. Empty destructor source uses the compiler lifecycle protocol;
ordinary native no-ops retain empty bodies. The retained legacy path adds 40 wrapper bytes and 40 helper bytes in the final isolated build; both are unmatched/addressless and preserve cleanup 0xe.

Steps1..5 never construct the partial root inherited from its layout view.
Step6 detaches that staging ancestor and installs the real nine field bytes;
all five slot providers are canonical before the first owning constructor.
Every derived constructor is gated on all inherited/new native providers.
All eleven obsolete all-Word constructor/destructor free APIs have no
source consumers and disappear individually; bridges add no fields or
virtual slots and are never instantiated. Native getters/flag setters
remain canonical free definitions.

This individual stage/rebind/finish passed the full locked regeneration,
whole-program DCC build and NE comparison, fifteen anchored-patch tests,
four qualified-binding regressions and the unchanged1304-row full-symbol
binding assertion. Raw main-link identity, runtime gameplay and stored byte
verdicts are not claimed.

### Native owner TList24.Proc24_039D, 24:039D

**Reviewed source ownership; candidate, measured.** The native display label
`Proc24_039D` and native extent remain unchanged. Its sole source Symbol
is now `TList24.Proc24_039D` in SEG24.PAS. A fresh public
`change_source_binding` preview/apply used its current metadata digest plus
source, generator, original, claim, probe EXE/MAP and verification hashes.
The staged Pascal definition was unique; the managed writer preserves
binding history and clears any old verdict. Review/apply receipts are
`.scratch/owned-29-039d-review.json` and `-applied.json`.

The complete canonical body is 47 bytes, agreeing with
native outside direct-call operands in the final measured ownership probe.
`uv run --frozen python .scratch/g04-migration-sequence/verify.py` checks
all33 native bodies, nine canonical owning VMTs, actual internal/import
edges and13 direct legacy/helper/ancestor paths; no view or bridge VMT is
retained. Empty destructor source uses the compiler lifecycle protocol;
ordinary native no-ops retain empty bodies. No redundant legacy free wrapper is retained; addressless view support uses its nonvirtual static ancestor helper where required.

Steps1..5 never construct the partial root inherited from its layout view.
Step6 detaches that staging ancestor and installs the real nine field bytes;
all five slot providers are canonical before the first owning constructor.
Every derived constructor is gated on all inherited/new native providers.
All eleven obsolete all-Word constructor/destructor free APIs have no
source consumers and disappear individually; bridges add no fields or
virtual slots and are never instantiated. Native getters/flag setters
remain canonical free definitions.

This individual stage/rebind/finish passed the full locked regeneration,
whole-program DCC build and NE comparison, fifteen anchored-patch tests,
four qualified-binding regressions and the unchanged1304-row full-symbol
binding assertion. Raw main-link identity, runtime gameplay and stored byte
verdicts are not claimed.

### Native owner TList24.Proc24_0316, 24:0316

**Reviewed source ownership; candidate, measured.** The native display label
`Proc24_0316` and native extent remain unchanged. Its sole source Symbol
is now `TList24.Proc24_0316` in SEG24.PAS. A fresh public
`change_source_binding` preview/apply used its current metadata digest plus
source, generator, original, claim, probe EXE/MAP and verification hashes.
The staged Pascal definition was unique; the managed writer preserves
binding history and clears any old verdict. Review/apply receipts are
`.scratch/owned-30-0316-review.json` and `-applied.json`.

The complete canonical body is 135 bytes, agreeing with
native outside direct-call operands in the final measured ownership probe.
`uv run --frozen python .scratch/g04-migration-sequence/verify.py` checks
all33 native bodies, nine canonical owning VMTs, actual internal/import
edges and13 direct legacy/helper/ancestor paths; no view or bridge VMT is
retained. Empty destructor source uses the compiler lifecycle protocol;
ordinary native no-ops retain empty bodies. No redundant legacy free wrapper is retained; addressless view support uses its nonvirtual static ancestor helper where required.

Steps1..5 never construct the partial root inherited from its layout view.
Step6 detaches that staging ancestor and installs the real nine field bytes;
all five slot providers are canonical before the first owning constructor.
Every derived constructor is gated on all inherited/new native providers.
All eleven obsolete all-Word constructor/destructor free APIs have no
source consumers and disappear individually; bridges add no fields or
virtual slots and are never instantiated. Native getters/flag setters
remain canonical free definitions.

This individual stage/rebind/finish passed the full locked regeneration,
whole-program DCC build and NE comparison, fifteen anchored-patch tests,
four qualified-binding regressions and the unchanged1304-row full-symbol
binding assertion. Raw main-link identity, runtime gameplay and stored byte
verdicts are not claimed.

### 2026-11-12 G04 lane completion and final operand audit

**Scope complete; candidates, not whole-program byte identity.** The historical
77-entry ordinary-work list is closed. The original 90-identity census now has
81 non-no-op candidate definitions and only the nine confirmed native no-ops.
No lane procedure remains held on a global or callee-signature question. All
thirty reviewed ownership migrations are committed individually, including
all eleven constructors/destructors. Metadata remains the sole Symbol
binding authority; no support bridge receives a native identity.

The final AUKTION audit uses the exact adopted source at `d332f9c`, including
both timer handlers. Reproduce without recompiling:

```
PYTHONDONTWRITEBYTECODE=1 PATH=$HOME/.local/bin:$PATH uv run --frozen python .scratch/auction-final-assertions.py
```

Assertions pass for all forty compared procedures: thirty-five large bodies
and five additional small bodies. Large own-code extents total 14,243 native
bytes and 14,322 candidate bytes. Twenty-nine large bodies agree after the
named call/address exclusions; six retain the documented 79-byte total
code-generation gap. All return instructions and cleanup totals agree.
The 29-byte 3D93 body is separate from the 32-byte 3DD0 switch table at 3DB0;
the 281-byte 0C82 body is separate from the 67-byte 0DDE filename pool at
0D9B. These data extents are retained explicitly, not counted as own code.

Actual operand checks cover 665 sites: 606 internal calls, 44 imports and
15 virtual calls. Game targets match their linked public symbol and unit;
AUKTION targets match exact Detailed MAP source entries; imports match
module and ordinal through public NE fixup parsing. Wrong-target and
Width/Height substitution controls are rejected. Thirty-nine directly
called stock routines have matching normalized own instructions; bounded
identity evidence is kept distinct from complete library extents.
Eleven initialized content-region checks pass, including the complete
512-byte Data1600 backing, both coordinate tables, point/order tables,
actor mapping and nine player-name strings. Every state operand agrees
with its actual MAP pad base and 126/22/20-byte backing extent. All 29
external Pascal compiler inputs equal the locked audit snapshot.

**Real library-provider gap:** all fifteen virtual bitmap loads resolve
through actual VMT slot +30 to TGraphic.LoadFromFile. The native target is
28:3E42, the candidate target 3:38FC. Both contain 39 instructions and
`retf 8`, but the native file-stream open mode is `push $40` and stock is
`push 0`. Target identity is established; bytes and open-mode behavior are
not equal. No stock library or other-unit fix is included. The separately
authorized GFX 6:11A0 repair remains declaration-only; its formatter body is
still a stub outside this lane's original census.

AUKTION source SHA-256:
`b0e780a50ba50ae5af6fbde158899c2ead8e11bf057a2395e91ef58932e7f0db`.
Isolated executable SHA-256:
`b65f50ef765cef5b034ce9027ef08bc8c6492be548899fadb8b506381eea214b`.
Same-invocation Detailed MAP SHA-256:
`6ebfbab82164faea6372775e8ccc0d6e96e0e4b2e83e7a9d285cd1444bab1edd`.
The frozen manifest, complete diffs, resolved providers and content checks
are in `.scratch/auction-final-manifest.json`, `auction-final-receipt.md`
and `auction-measure/`. SEG24's independent final ownership audit checks
33 complete native bodies outside direct operands, nine actual owning VMTs,
all thirteen static compatibility routes and absence of bridge/view VMTs.
Its per-step API digests, source/MAP hashes and unchanged extents are recorded
in the preceding entries. The earlier 03E7, 06FE and 0666 compiler differences
remain documented; ownership migration does not hide them.

Final checks: `make check` passes lint and runs 138 tests. It reports exactly
the seven previously reproduced native failures plus the expected generated
status-freshness failure, with no new failures. One pre-existing test skips
because `build/HOLIDAY-empty-frame.EXE` is absent. The native failures remain
menu keyboard binding, Kompass keydown, Fernseher hide, refresh 2ADE/2AF5,
and volume/activation 2453/254F. Separate final checks confirm all 1,304
metadata rows and 23 form layouts are current. STATUS.md/status.json remain
intentionally uncommitted and stale for coordinator regeneration. Full builds
and NE comparisons ran for every procedure commit; the rebuilt file still
differs. No gameplay execution or managed EXACT/RELOC promotion is claimed.
## Logical activation flag, 0:2241 (2026-11-13)

Accepted only the two authorized shared fixes (7060484 and 1e435ed); the first had an append conflict in this file, resolved retaining G04's findings and the existing receipts. No loader-code conflict occurred. Logical-segment tests pass. The DataVal generator now exposes typed zero-allocation views with logical address and complete extent, anchored to the existing byte-pool storage. D00A0 is a one-byte view over Data0000_00A0; its initialized value is zero. The native 19-byte callback compares that byte and calls the already recovered 2:2A5A control restore only when nonzero.

The actual linked published AppOnActivate callback at rebuilt 0:3C6B agrees across all 19 bytes except its global displacement and far-call operand (offsets 5/6 and 11..14). The complete 19,074-byte logical pool occurs once in rebuilt DGROUP at 0040; the flag operand is 00E0 = pool+00A0, proving the storage binding as well as the instruction pattern. The rebuilt direct call resolves to 1:0002, the emitted control-restore body. Receipt `.scratch/activate-logical-measure.json`. Whole build, three logical-data tests and seventeen byte-match tests pass; the new generator regression proves typed views do not change or duplicate the constant pool and rejects out-of-range extents. Cleared the obsolete 0:2241 blocker through the metadata writer. No raw linked verdict is claimed.

## Reset the logical state bytes, 2:0F96 (2026-11-13)

The expanded bytes resolve DS:1334..133B as an eight-byte serialized span initialized 00,01,01,01,01,01,01,01; the native reset writes only its first byte, then clears the independent bytes at 133C and 133E. D1334 retains the full eight-byte extent without guessing a numeric representation. D133C and D133E are one-byte views. All reuse the existing initialized pool.

Delphi 1 rejects absolute array-element syntax. The generator now splits backing constants only at even view anchors and retains prior array names and complete sizes as zero-allocation aliases. Every fragment stays referenced, and a regression reconstructs all 19,074 initialized bytes from emitted constants to verify unchanged order/contents and no duplicate storage. The whole build succeeds. Probe `g01reset-logical-final-forms` emits the complete 20-byte body at 0:003A; every byte agrees except the three global displacements. Each displacement is verified as pool+1334, pool+133C or pool+133E against the complete logical pool. Receipt `.scratch/logical-reset-measure.json`. Logical-data and byte-match tests pass. The previous unsafe encoded-data candidate remains withdrawn; this replaces the empty body using the corrected logical owner and clears its blocker. No raw linked verdict is recorded.

## Logical mode translation, 2:2B4C (2026-11-13)

The expanded DS:14E6..14F6 table contains seventeen signed mode bytes indexed 6..22; its lower bound explains the native indexed displacement 14E0. The typed view retains that complete extent over the existing pool. The routine forwards its selected byte to the existing signed-byte control setter 2:2ADE. The actual linked near routine at rebuilt 1:00E3 agrees across all twenty bytes except the table displacement and far-call operand. The displacement equals the unique complete logical pool base 0040 plus 14E0; the call resolves to rebuilt 1:0086. Receipt `.scratch/mode-map-logical-measure.json`. Whole build, three logical-data tests and seventeen byte-match tests pass. No raw linked verdict is claimed.

## Logical mode visibility, 2:2BE1 (2026-11-13)

DS:14F8..1508 is the adjacent seventeen-byte signed mode table indexed 6..22; native accesses encode base 14F2. D14F8 shares the initialized pool. The recovered routine forwards the selected byte, hides the form at DS:65C0 for mode 21, and calls 3:2C71 only when the control at DS:6516 is visible. The callee's complete 46-byte body confirms its four-byte receiver ABI. The linked body is 67 bytes versus native 63: expressing the foreign receiver as Seg/Ofs adds one redundant LES, extending the conditional branch by four. Every other instruction byte agrees after excluding address operands. Both table operands equal the complete pool base plus 14F2; all three call targets are recorded in `.scratch/mode-visible-measure.json`. Whole build and logical-data/byte-match tests pass. This measured ABI forwarding gap remains; no raw linked verdict is claimed.

## First form show, 0:2254 (2026-11-13)

Logical DS:1320 is the one-byte initialized flag (value 1). FormShow hides FilmPanel and backgroundimage, sets Timer1.Interval to 1, Tag to 100 and Enabled to true, then clears the flag. Native 29:2258 is the 19-byte Hide wrapper: it pushes false to 29:1C77, whose complete 65-byte body compares/writes the visibility field at +29. Native 27:123D is the 33-byte enabled setter comparing/writing byte +1A; 27:125E sets the interval. This closes the API identities from code rather than field-name guesses.

The actual linked published callback at 0:3C7E agrees across all 103 bytes except the two DS displacements and four direct call operands. Both DS operands equal pool+1320 against the unique complete 19,074-byte logical pool. The two Hide calls resolve to rebuilt 6:2258 and the timer setters to 4:13FC and 4:13DB. Receipt `.scratch/form-show-measure.json`. Whole build and logical-data/byte-match tests pass; no raw linked verdict is claimed.

## Orientation refresh, 2:254D (2026-11-13)

Logical DS:007C is the signed orientation byte; DS:133E is the independent refresh flag. The native sequence resets animation state, saves the overview position, writes the low argument byte, updates the map coordinates, sets the flag, refreshes the map/overview and conditionally refreshes the active building menu. Complete native callee bodies resolve 17:6C8B, 23:1485, 4:074D/05A7/04B0, 17:7FB1, 23:1349 and 3:29F7. The control call 29:22C6 is Refresh wrapping virtual slot +48; use that existing VCL API.

The whole build succeeds but this routine's current callers are unlinked. An isolated root against the generated units emits the complete body at 0:0050, 130 bytes versus native 122. Two by-value pointer setups each add two bytes; the Seg/Ofs foreign receiver adds four. All other bytes agree after those explicit transformations and address exclusions, including the adjusted branch. Both logical operands bind to the unique complete 19,074-byte pool at 0040. Receipt `.scratch/orientation-measure.json`; the probe preserves the actual source providers, including their existing unrecovered bodies. Logical-data and byte-match tests pass. The forwarding differences remain and no linked match verdict is claimed.

## Category return and logical tables, 2:2493 (2026-11-13)

The native routine returns AL and pops one argument word; its placeholder procedure declaration had lost that return. It now returns Byte. The twenty-byte entry stride and signed kind at +0A are preserved. The logical category table covers indices 0..11 at 1341..134C; D1340 includes the preceding byte solely to anchor an even-address view and uses lower bound -1. The second table's accessed indices 2..10 occupy 134E..1356, giving encoded base 134C. The source keeps the category in the function result slot; a redundant explicit local had initially cost six bytes and was removed after measuring it.

The final isolated root against generated units emits all 186 native bytes with agreement outside seven data displacements. Both table operands equal the unique complete pool base 0040 plus their native encoded bases, 1341 and 134C. The entry table references retain one shared backing pointer. Receipt `.scratch/category-measure.json`. Whole build and logical-data/byte-match tests pass. This is complete probe agreement outside data operands, not a raw linked verdict.

## Transition refresh and the logical object VMT, 2:26FA (2026-11-13)

Expanded VMT 1492 has a 271-byte instance extent. Following its logical segment-word fixup chains resolves slots +08/+0C/+10/+14/+18 to 24:00B3/00BA/00E4, 2:152D and 24:011D. All five complete bodies were reviewed; +14 draws through the already recovered 69-byte 2:152D and pops eight bytes (DC pointer plus object receiver). The map object's VMT field is at +40C+9. The recovered caller reads its runtime VMT and calls the typed +14 slot; it neither installs an invented VMT nor embeds the unrelocated native selector bytes.

DS:005B (one byte, anchored in D005A's two-byte view) selects media-player Close versus Open; DS:0072 is the money toggle byte. Native +24 is Height, preserved explicitly. The complete callees close the overview, active menu, compass, money toggle, map refresh, payment, text construction and BringToFront ABIs. Native 6:0148 returns a short string through the hidden result address and pops only the cell argument; 6:228D accepts a string value and copies it locally. Local callable views preserve those reviewed ABIs without changing foreign units. Their current source declarations/providers remain imperfect, so this caller does not establish complete runtime behavior for those providers.

The whole build succeeds. An isolated root against generated units emits 350 bytes versus native 294, with 81 matching normalized instructions out of native 95 / rebuilt 109 (byte_match.shape F1 0.7941). The eight-byte callable locals, pointer forwarding and far spelling of the near VMT read account for the source/compiler differences; the complete instruction diff is in `.scratch/transition-measure.json`. Both logical operands bind to the unique complete pool at 0040. Explicit checks retain all accessed field offsets, Height and draw slot +14. Logical-data/byte-match tests pass. This is a measured candidate with forwarding gaps, not raw byte identity.

## Restart transition, 2:2820 (2026-11-13)

The restart variant restores the two LongInt volume values at DS:6330/6334 through 3:35F0 and 20:2453, rewinds then closes music when logical DS:005B is zero, and follows the same resolved overview/menu/money/map/text/draw sequence as 2:26FA. Before drawing it enables the main control, then finishes with the existing 2:29CC recovery. All additional native callee bodies were reviewed, including the 142-byte volume conversion, 105-byte sound volume setter, 208-byte MCI seek wrapper and 42-byte control enabled setter. The MCI seek wrapper is the existing Rewind API.

Whole build succeeds. The isolated generated-unit root emits 392 bytes versus native 336, retaining the same 56-byte callable/pointer/VMT forwarding differences as 2:26FA. byte_match.shape compares 92 normalized instructions across native 106 / rebuilt 120, F1 0.8142. The complete diff, explicit field-offset checks and logical flag/pool assertions are in `.scratch/restart-transition-measure.json`. Both logical operands bind to the unique complete pool at 0040. Logical-data/byte-match tests pass. Foreign source ABI/provider limitations described for 2:26FA remain; no raw linked verdict is claimed.

## Clamped score return, 2:0FAA (2026-11-13)

The native DX:AX result restores the lost LongInt function return. It averages the three individually clamped components (player total / 90000, money metric / 1800, and byte +30 of DS:6F24), clamps the average, then applies the DS:133C and DS:008C difficulty reductions. Both logical cells have canonical views. Reviewed native 1:0C6E returns LongInt with one byte argument; 14:1345 has the existing typed Byte/record signature; 6:0F19/0F53 are the complete signed LongInt maximum/minimum bodies.

DCC evaluates the sum from the other written end. Reversing the written terms preserves the native total, money, byte call order; the first probe exposed and the final full-body comparison verifies this. A local callable view retains 1:0C6E's reviewed return ABI while its foreign declaration remains a procedure. The final isolated generated-unit root emits 393 bytes versus native 383: a four-byte callable slot changes the frame, twelve bytes initialize it and its indirect call is two bytes shorter. Applying exactly those transformations gives complete byte agreement outside address operands. The score/result stack slots, all branches, calls and arithmetic bytes otherwise agree. Both logical operands equal pool+133C/008C against the unique complete pool at 0040. Receipt `.scratch/score-measure.json`. Whole build and logical-data/byte-match tests pass; no raw linked verdict is claimed.

## Random grid growth, 2:129E (2026-11-13)

The logical 32-byte set at DS:13B8 supplies the previously blocked membership test. The routine visits thirty random cells, preserves the signed scale division/remainder through the field at +CC, updates the tile/state bytes and forwards row/column arguments in native order. The two-word temporary coordinate pair and every branch remain explicit. D13B8 reuses the existing initialized pool and retains its complete set extent.

The isolated generated-unit root emits all 404 native bytes with agreement outside direct far-call and DS operands, including the set-bound helper sequence, signed IDIVs, loop, stack slots, branches and foreign argument setup. Its set operand equals pool+13B8 against the unique complete pool at 0040. Receipt `.scratch/grid-growth-measure.json` (rebuilt 0:00FC). Whole build and logical-data/byte-match tests pass; no raw linked verdict is claimed.

## LongInt growth limit, 2:1AE2 (2026-11-13)

The native six-byte argument area is a signed LongInt followed by a byte kind, and its DX:AX return is LongInt. No source caller used the former three-word procedure placeholder. The recovered function preserves all five thresholds/increments, the signed million cap, the twenty-byte kind stride and sixteen-byte value stride. The logical 32-byte membership set at DS:1418 supplies the category-dependent cap; D1418 reuses the existing pool without allocating a second set.

The isolated generated-unit root emits all 420 native bytes with agreement outside direct far-call and DS operands. This includes all signed LongInt comparisons, multiplication, branches, stack slots, argument order and result copies. The membership displacement equals pool+1418 against the unique complete pool at 0040. Receipt `.scratch/growth-limit-measure.json` (rebuilt 0:005B). Whole build and logical-data/byte-match tests pass; no raw linked verdict is claimed.

## Restore controls with the compact skip set, 2:08D7 (2026-11-13)

The native membership helper receives bound 3, so DS:148E is a three-byte set of 0..16; byte 1491 is padding before VMT 1492. D148E retains that exact extent. The six reads per control preserve their stream order, position/size setters, top clamp using max(Height,16), signed screen-width subtraction, special menu/house behavior, visibility tests and raw Boolean enabled byte. The special 16:0E92/1B24 and 9:077A bodies were reviewed completely. Four unused native stack bytes precede the saved receiver; the source preserves that slot and the complete twelve-byte frame.

Whole build succeeds. The isolated copied candidate against generated dependencies emits 571 bytes versus native 555: class-reference copying adds four, two receiver reloads add six, one pointer-value setup adds two and Seg/Ofs forwarding adds four. byte_match.shape compares 220 normalized instructions across native 226 / rebuilt 229 (F1 0.9670); complete diff and assertions are in `.scratch/control-read-measure.json`. All four set operands equal pool+148E, all four bounds remain 3, accessed control fields and near ret 4 are asserted. The full logical pool occurs uniquely at 0040. Logical-data/byte-match tests pass. No raw linked verdict is claimed.

## Native name loading and stride table, 2:0414 (2026-11-13)

Logical DS:147A..148D is the ten-word stride table. D0102 and D0902 retain complete arrays of eight and nine 256-byte short-string slots (2048 and 2304 bytes), spanning existing backing fragments without duplicate storage. The native stack proves 51 temporary string[12] names, the line buffer, counters and concat temporary: the recovered source reproduces the full 0x5A0 frame. It loads MoDatyp.txt and Namen.txt, retains the blank terminator/count behavior and selects/copies names using the native random stride and signed remainder.

The final isolated generated-unit root emits all 566 native bytes with agreement outside measured address operands (rebuilt 0:0064). Both filename literals agree in full at their relocated code addresses; every string-pool base and the indexed stride operand is checked against the unique complete logical pool at 0040. Receipt `.scratch/names-measure.json`. A first probe copied stale DataVal during regeneration and was discarded; the final probe uses the completed generated files. Whole build and logical-data/byte-match tests pass. No raw linked verdict is claimed.

## Ordered state writer, 2:0B02 (2026-11-13)

Recovered the 27 native BlockWrite spans and the trailing near call to 2:0799. D1478 exposes the two independent serialized bytes at 1478/1479; D133C and the complete eight-byte D1334 span share the logical pool. Existing canonical MAP storage supplies all other spans, including the two dereferenced allocations (200 and 364 bytes). The file parameter is a var file, preserving the four-byte argument ABI. I/O checking is disabled across the intrinsic sequence, matching one native call per transfer.

The isolated generated-unit root emits all 586 native bytes with agreement outside DS addresses, direct far operands and the final near displacement (rebuilt 0:0191, near target 0:0053). All four logical pool operands, including the odd byte 1479, are checked against the unique complete pool at 0040. Counts, order, pointer-versus-address distinction, stack and return bytes agree in full. Receipt `.scratch/serialize-0b02-measure.json`. Whole build and logical-data/byte-match tests pass; no raw linked verdict is claimed.

## Paired state reader, 2:0D4C (2026-11-13)

Recovered the same 27 native spans in BlockRead direction, followed by the now-recovered near control reader 2:08D7. The var-file ABI and I/O-check scope preserve one native call per transfer. Complete logical D133C/D1478/D1334 extents and existing MAP storage are shared with the writer; no new allocation or reordered field is introduced.

The isolated generated-unit root emits all 586 native bytes with agreement outside DS addresses, direct far operands and the final near displacement (rebuilt 0:028E, near target 0:0053). All logical operands equal pool plus their native offsets against the unique complete pool at 0040. Counts, order, dereferences, stack and return bytes agree in full. Receipt `.scratch/serialize-0d4c-measure.json`. Whole build and logical-data/byte-match tests pass. The control reader retains its separately measured 16-byte forwarding gap; no raw linked verdict is claimed.

## Timed event activation and expiry, 2:3084 (2026-11-13)

The loop establishes 41 records on a 52-byte stride. The packed view preserves five LongInts, four word-pairs, the byte at +24, four words at +28..2E and the position pair at +30. The complete jump table resolves kinds 0..6 in order. Activation/expiry preserve the signed time window, strict Boolean equality to 1, token clearing, per-kind state changes, message/restore calls and special world effects. The 456-byte 20:074D body confirms its writable four-byte coordinate argument; 20:0691 reads only the two low argument bytes. D0054 is the complete 32-byte serialized flag region containing 0065; D0086 exposes the independent flags at 0086/87/88. Both are shared views over the logical pool.

Whole build succeeds. The isolated generated-unit root emits 1840 bytes versus native 1652, with the same six-byte frame and far return. byte_match.shape compares 550 normalized instructions across native 557 / rebuilt 626 (F1 0.9298); repeated index/receiver evaluation for the existing word-based foreign declarations accounts for the forwarding expansion. All logical flag read/write multiplicities and pool-relative operands are asserted, along with record stride and strict Boolean compare. Receipt `.scratch/scheduler-measure.json` contains the complete instruction diff. Logical-data/byte-match tests pass. This remains a measured candidate with argument-setup gaps, not a raw linked verdict.

## Setup validation and logical sound flag, 0:17BC (2026-11-13)

Recovered setup.dat reading, all path choices (including the three packed 145-byte CD-path elements), the logical sound byte at DS:0062, low-quality sound flag, both native error dialogs/exits and all 22 required data/movie checks. The 40-byte native FileExists body returns Boolean AL and pops four bytes; the 41-byte MessageDlg wrapper establishes its string/type/button/help-context ABI and twelve-byte return. The explicit mtInformation/[mbOK]/zero context preserves the native constants. The two generated segment-zero units share these free bodies, so both receive the Dialogs import.

The isolated generated-unit root emits all 1759 native bytes with agreement outside address operands (rebuilt 0:0264). All 705 instructions, the full 0x1800 frame, branches, I/O-check scope, failure exits and final word clear agree. Every code string, including the German byte encoded as #228, agrees in full at its relocated literal address. Every path-buffer immediate retains one common MAP displacement of 5858 bytes; the sound flag binds independently to pool+0062 against the unique complete pool at 0040. There are 23 presence calls including setup.dat. Receipt `.scratch/config-measure.json`. Whole build and logical-data/byte-match tests pass; no raw linked verdict is claimed.

## Complete main data reader, 0:0C6A (2026-11-13)

Read all 111 native transfer groups in order, preserving direct addresses versus eleven dereferenced map allocations and every count. The first DS:0067 transfer is one byte. Canonical logical views cover the complete flag region, eight-byte player span, scalar/raw spans, both string arrays and the two independent words at 12BC/12BE (initialized 624/405). Unknown arithmetic meaning remains unspecified. Existing views retain their established types. All initialized views share the single 19,074-byte pool; MAP supplies the existing BSS and pointer owners. The var-file argument and disabled I/O checking reproduce the native ABI and one intrinsic call per transfer.

The isolated generated-unit root emits all 2364 native bytes with agreement outside DS and direct far operands (rebuilt 0:0053). All 111 calls, counts, order, pointer-versus-address distinctions, stack and return bytes agree in full. Every initialized operand is asserted as pool plus its native logical offset against the unique complete pool at 0040. Receipt `.scratch/reader-measure.json`. Whole build and logical-data/byte-match tests pass. The existing main writer is outside this empty-stub change and retains its earlier documented intrinsic/source differences; no raw linked verdict is claimed.

## Main timer state machine, 0:2466 (2026-11-13)

Recovered the complete sparse Tag dispatch, including both media completion branches, movie and bitmap paths, setup/new-game/load transitions, control state changes and final restoration. Logical D1330 retains the two separate option words; D1322 is the nine-byte Last.map literal. All flag and option references share the expanded initialized pool. Complete native providers establish bitmap loading, focus, media length/position/play and the hidden short-string argument copy. Delphi evaluates function operands from right to left here: the written Position=Length comparisons preserve native Length then Position calls.

The actual linked THintergrund.Timer1Timer callback emits 5377 bytes against native 5330, with frame 0106 versus 0102 from the local callable string view. Instruction-shape comparison agrees on 1742 instructions across native 1785 / rebuilt 1786 (F1 0.975637). All 24 ordered Tag writes, both media query orders, logical-cell operands and ordered code literal references are asserted. The complete 19,074-byte logical pool occurs uniquely at 0040. Receipt `.scratch/timer-main-measure.json` retains the full instruction diff. Whole build succeeds; this remains a measured candidate with forwarding/codegen gaps, not a raw linked verdict. Foreign providers retain their independently documented reconstruction limits.

## Native program block ownership, 0:0043 (2026-11-13)

The 512-byte native extent is the main program block, not a form-unit procedure. Its managed binding now names HOLIDAY in the generator-owned HOLIDAY.DPR, preserving the old binding and blocker in reviewed history. The public locked binding-history API applies the reviewed input digest because the CLI definition parser rejects Pascal program declarations. Source refresh and status accounting now understand the DPR owner. Both duplicate empty Proc0_0043 surrogates are removed.

The module guard reads the full HOLIDAY.EXE zero-terminated literal at logical DS:0040 and stores its word at DS:4A82. A packed zero-allocation view over MapShift22 places that word exactly 108 bytes before G4AEE. Native KERNEL ordinals 47/48 are retained. Eighteen CreateForm calls use existing MAP owners in native order, including the interior output slots; setup validation follows the background creation, then the remaining forms and Run. Five forms formerly created eagerly by the scaffold are absent from native startup. Their current dynamic callers retain the classes except TCreditform, whose creating caller remains a foreign stub; its full native layout check now compiles the current declaration in a separate unexecuted fixture instead of adding gameplay startup behavior.

The actual linked program block is 527 bytes against native 512. The sole added sequence is the three existing constant-pool touch calls (15 bytes). After those are excluded, all 227 native instructions agree byte-for-byte outside measured address operands, including branch destinations mapped across the added calls. Every created class name is resolved independently through the VMT class-name pointer and typed selector fixups. All eighteen form output addresses and the module word share the measured MAP displacement of 6156 bytes. The complete 155-byte stock CreateForm provider agrees outside address operands, including its far exception jump; title and module literal bytes agree in full. The initialized 19,074-byte pool occurs uniquely at 0040. Receipt `.scratch/program-measure.json`. No raw linked verdict is claimed.

The shared complete-tail call resolver changes native chain accounting to 1973 chains, 969 covered, 20 strict pairs and 23 sibling chains. The emitter regression now asserts those counts while retaining every independent offset/link check. Final import review finds 229 native ordinal imports, no extras, and twelve still missing in foreign providers. All 79 initial lane identities are accounted: 73 candidate bodies including this program, three stock helpers and three genuinely empty native routines; no active lane blocker remains.

Final validation: make check runs 140 tests with only the seven independently reproduced baseline native subtest failures and one existing skip. Ruff, 1304 managed bindings, 23 form layouts, documentation links and locally regenerated status freshness pass. Logical-data and byte-match regression checks pass. No native gameplay execution was performed. STATUS.md and status.json are restored before committing for coordinator regeneration.
## 2026-11-13 - ANIM 0002 logical flag owner

Applied the two authorized G04 commits; findings conflict resolved with G04's
version. Logical-segment tests pass and regenerated DataVal covers19074
initialized bytes. Read logical3C2E's five signed coordinate pairs
(1,0),(-1,0),(0,-1),(0,1),(0,0), plus flag3C42=0. Added a67B
non-owning typed view over existing512B DataVal.Data3C00; no second
allocation or replacement initial values. Proc17_0002 now clears its flag.
Probe:10B,5/5 shapes,8/10 raw bytes, only the DS displacement differs
(`.scratch/0002-probe-identity.json`). Full locked build/NE comparison and
recovered-form/logical-segment/internal-call checks pass. No raw linked
function or live animation claim. Next recover the binary serializers.

## 2026-11-13 - ANIM 8950 binary save

Recovered eight ordered BlockWrite calls: logical direction pairs20B,
slotsFA28B, table1D60B, direction rows194B, frame banksBA0B, and three
Word counters6FF4/6FEE/6FF0. Retyped the file parameter to var file,
retaining four physical bytes; no existing source callers. The194B root
is the existing Pointer view of MAP.Pad717E (native6FDE), not new storage.
Preserved native unchecked I/O with a scoped I- directive; I+ added eight
extra IOCheck calls in the rejecting probe. Final probe183B/92 shapes,
135/183 raw bytes; all other bytes agree after excluding the eight proven
calls, DS displacements and four proven DS-address immediates
(`8950-probe-identity.json`). Full locked build and59 focused checks pass.
No live file round trip or raw linked match claimed.

## 2026-11-13 - ANIM 8A07 binary load

Recovered the inverse eight BlockRead calls into the same existing owners,
including the mutable five-pair direction bank, and retained scoped I-.
The physical file parameter remains4B, now var file. Logical body183B,
92/92 instruction shapes,135/183 raw bytes equal, only proven addresses
and direct-call operands differ (`8a07-probe-identity.json`). The native
stores182 bytes; its last return-immediate high byte is the evidenced
zero-filled allocation tail. This is not a182B truncated-function match.
Locked full build and59 focused checks pass; live file round trips remain
unverified. Next implement the451B orientation projection.

## 2026-11-13 - ANIM 4C55 logical orientation projection

Added a1056B non-owning typed span over DataVal's existing contiguous
3200..361F initializer: four8-Word direction banks33F0, four16-Word
banks3430, four three-pair banks34B0, and four40-Word frame maps34E0.
Read every logical Word. The full19074B native initializer occurs uniquely
and raw-identically at offset64 in the rebuilt data segment; all four
map payloads and cross-chunk continuity are asserted in
`.scratch/animation-map-owner-identity.json`. Thus the span crosses only
artificial512B generator chunks, not another storage allocation. No copied
or zero-filled table was added. Existing loader40x47x4 byte frames and
683x22B sprite dimensions establish the heap extents.

Recovered4C55's sprite selection, signed dimension halves, remapped frame
coordinates and four terrain exceptions. Complete68B THINTERG3E0D is its
only game callee. Probe451B,147/147 shapes,385/451 raw bytes; every byte
outside proven DS absolute/indexed addresses and its direct call agrees
(`4c55-probe-identity.json`). Locked full build and59 checks pass.
No raw linked function or live projection claim. Next recover6EE7.

## 2026-11-13 - ANIM 6EE7 two-kind frame projection

Recovered kinds20/21 sprite selection and signed pixel placement through
logical33F0. Added only a typed view of the existing768B frame heap:
eight banks of sixteen six-byte records (signed X/Y and direction).
The allocation/free and loader stores establish its extent. Reused the
verified initialized map span and22B sprite dimensions; no new storage.
Probe452B,160/160 shapes,394/452 raw bytes; only proven DS absolute/indexed
operands differ (`6ee7-probe-identity.json`), with no calls to mask.
Locked full build and59 focused checks pass. Live frame placement remains
unchecked. The earlier4C55 commit was amended after correcting its MAP
Table declaration mismatch with a non-owning40x47x4 byte-grid view.

## 2026-11-13 - ANIM 6CBA three-kind frame projection

Recovered kinds22/23/24 with sprite-base133 and successive8/16 offsets,
then shared signed dimension halves and remapped frame coordinates.
Reused the exact initialized direction banks and existing768B frame heap.
Probe557B,195/195 shapes,479/557 raw bytes; every non-address byte agrees,
with no call operands to exclude (`6cba-probe-identity.json`). Locked
full build and59 focused checks pass. Live sprite movement is unchecked.

## 2026-11-13 - DATWIN 2501 initialized mouse VMTs and setup

Read logical VMT150A (32B,280B instance) and152A/154E (36B each,
278B instances), their selector fixups and all virtual providers. The
six/seven slot maps resolve to actual DATWIN, DATEN and SEG24 functions.
Emitted typed VMT constants with those procedure addresses; copied native
selector-chain Words are not used as executable pointers. The actual
constructor helper's near-VMT store at instance+9 is preserved. Retyped
the existing addressless Virt1 view to its proven Pointer argument, so
all three component attachments retain native virtual slot+C dispatch.
No synthetic VMT is installed. P7376/P737A remain unchanged.

Recovered all initializer operations, bitmap names, mouse object creation,
geometry, scrollbar ranges and final paints. The receiver is var TState4
(four physical bytes); the unused heading helper now has its corresponding
Pointer argument, with its one source fixture updated. Constructor
argument groups are proven from complete125B/144B callee bodies, with
local typed views of the actual SEG24 symbols until those external
all-Word headers converge. Their four/eight-byte arguments retain native
cleanup30/28. Other native game/provider bodies remain unrecovered.

The full-source isolated program improves883B to844B vs native826B,
316 vs308 instructions, shape F1 .9262821,238/826 aligned raw bytes.
The complete18B gap is two12B actual-symbol bindings less6B saved by three
indirect call encodings; the frame grows8B. After these explicit changes,
local-slot adjustment, three equivalent VMT push-register choices and
proven address operands, every remaining byte agrees. The audit verifies
all seven caption/filename literals and all three relocated VMT headers,
slot counts and actual callback cleanup sizes:
`.scratch/2501-accounted-identity.json`. This is accounted source agreement,
not raw function equality. Full locked build and59 focused checks pass.
No live initialization is claimed; SEG24 constructor stubs must be
recovered before runtime use of their freshly installed mouse objects.

## 2026-11-13 - ANIM 5386 neighbor route classification

Recovered the native Boolean result, occupancy guard, four ordered terrain
branches and six-Byte route-kind arguments. Restored4F4F's proven Boolean
signature (two Words and six Bytes, still16 physical bytes); its body is
next in the remaining work. No other source callers needed conversion.
Reused mutable five-pair logical3C2E and existing slot/grid storage.
Probe920B,313/313 shapes,768/920 aligned raw bytes. All twenty indexed
direction operands preserve their paired two-byte field offsets; all24
jump-table entries reach the corresponding native instruction. Every
other byte outside proven addresses/direct calls agrees
(`5386-probe-identity.json`, `5386-table-identity.json`). Locked full
build and59 focused checks pass. No live neighbor-routing claim.

## 2026-11-13 - ANIM 75DE paired-frame projection

Recovered signed LongInt parity, primary/paired sprite selection,
dimension halves and terrain-height placement, retaining both identical
native branch arms. Added only a typed16x31x6B view of existing2976B
coordinate frame banks6FE2; allocation, loader and serializers establish
that full extent. Reused initialized directions33F0/3430 and8x16x6B
frames6FC6. Complete System multiply and178B GFX height providers already
reviewed. Probe930B,320/320 shapes,794/930 raw bytes; all other bytes
outside proven data addresses and calls agree (`75de-probe-identity.json`).
Corrected a generated line over Delphi's126-character limit and rebuilt
before amending the commit. Locked full build and59 focused checks pass.
Live paired sprites remain unchecked.

## 2026-11-13 - ANIM 4F4F route predicate

Recovered both independent opposite-grid vacancy guards and all twelve
Byte comparisons, preserving repeated reads and no early exit. The
Boolean ABI has two Word indices and six Byte values,16 physical bytes;
its caller5386 already uses this proven signature. Reused mutable3C2E
pairs and existing occupancy grids, with no allocation or callees.
Probe1031B,325/325 shapes,891/1031 aligned raw bytes; every byte outside
proven DS absolute/indexed operands agrees (`4f4f-probe-identity.json`).
Locked full build and59 focused checks pass. Live route decisions unchecked.

## 2026-11-13 - ANIM 7A14 kind projection dispatch

Recovered the complete1601-slot kind dispatch, all coordinate updates and
actual OBJEKT/GFX/ANIM providers. Typed the biased31E0 read through the
coordinate cells at3380 and3356 through the six sprite Words at33C0;
Direction8 and all existing map field offsets remain unchanged. The65
coordinate reader has a3152B non-owning span at3600: its signed-orientation
and Byte-terrain address formula is exhaustively checked over all256x256
combinations,3658..424F, inside the existing initialized copy. Its second
index retains native unchecked indexing; this is a bounded DS read view,
not a new allocation or a claim that the whole span is one semantic table.

Grouped the existing X/Y words into one LongInt argument through a local
typed view of actual GFX154C, whose normal arguments and var result occupy
the same8 bytes. This removes five redundant40-byte-slot recomputations:
1281B becomes1233B vs native1231B. The remaining2B gap is12B actual-symbol
binding less10B saved by five indirect calls; frame grows4B. All direct
branch targets and all74 jump-table entries reach corresponding native
instructions. After this explicit bridge re-encoding and proven address
operands, all other bytes agree (`7a14-accounted-identity.json`). Source
70AB's private empty definition also needed its already-declared Word
formal to preserve the native near ret2; its body remains the next task.
Locked full build and59 focused checks pass. No raw or live dispatch claim.

## 2026-11-13 - ANIM 70AB paired sprite mapping

Recovered all kind7/8/9 branches, special frame banks10/13 at the proven
six-byte-record offsets748/976, and general bank/frame lookup. Reused the
logical8-direction map and existing2976B coordinate heap; no storage or
callee added. The private Word argument retains native near ret2.
Probe1331B,463/463 shapes,1155/1331 aligned raw bytes; every byte outside
proven DS absolute/indexed addresses agrees (`70ab-probe-identity.json`).
Locked full build and59 focused checks pass. Live sprite mapping unchecked.

## 2026-11-13 - ANIM 80A7 text data loader

Recovered all five text passes, EOF Halt guards, fixed-width conversions,
frame terminators and ordered closes with scoped I-. Added non-owning typed
views for the existing683x11 Integer sprite heap,101x4 Byte rows and signed
initialized frame counts at3620/3622. Audited all five filename literals,
72 actual call operands and every heap extent against their existing owners.
Probe1509B,571/571 shapes,1177/1509 aligned raw bytes; every byte outside
proven addresses agrees (`80a7-probe-identity.json`). Locked full build and
59 focused checks pass. Live text loading and external providers unchecked.

## 2026-11-13 - ANIM 5F3E terrain restoration

Recovered both vacancy-selected grids and four explicit direction arms,
using the existing101x4 Byte heap and mutable logical3C2E coordinate pairs.
Preserved repeated signed terrain calls and the native order that clears
both current occupancy cells before the final two comparisons. Probe2091B,
663/663 shapes,1743/2091 aligned raw bytes; only proven DS/call operands
differ (`5f3e-probe-identity.json`). Locked full build and59 focused checks
pass. Live terrain restoration unchecked.

## 2026-11-13 - DATWIN 1E9B main animation timer

Recovered all three focus/hit/hint paths, exact signed timer periods,
calendar update, scrolling dispatch, random shaking and redraw order.
The92B menu bounds at12C0 and hint-byte views at1626/1627/163C borrow the
existing verified19074B logical initializer. The existing TileAnchorB
contains the hint root at+FC; no new global storage. Money/overview image,
rectangle, busy and mode offsets are checked against complete callees.
P7376/P737A unchanged.

Full linked body1615B vs1541,554 vs528 instructions, shape F1 .957486;
74B gap remains (`timer-full-identity.json`, `timer-measure.log`). Typed
actual tooltip binding adds4B frame; pointer caches emit extra loads.
The25B native8:3EAD hide helper is inlined because HIGHSCOR.TObj8.Probe
passes its object by value to an unresolved setter wrapper. The date
formatter's current var-result procedure pops8 vs native string-function
4, requiring an explicit result-buffer repush. Empty status is a typed
DS constant rather than a CS literal. All are source/codegen gaps, not
raw identity claims; no guessed callee is installed. BAUFEN394E's proven
Byte result is captured from AL after the existing actual provider call.
Locked full build and59 focused checks pass. External provider bodies
and live timer/gameplay remain unchecked.

## 2026-11-13 - ANIM 3A19 sprite and occlusion renderer

Recovered all five source modes, both distinct occlusion/clipping passes,
kind1 text output and exact signed projection/read order. The four30-row
maps at37A2 are960B of the verified logical initializer, not another
allocation. Reused existing image, DC, tile, pattern and sprite owners;
corrected coordinate signedness and the two Byte selectors while retaining
14 physical argument bytes. Updated the earlier signature fixture.

Full linked4295B vs4285,1401 vs1397 instructions, shape F1 .997856.
The entire10B gap is the12B actual GFX11A0 formatter binding less2B for
its indirect call; frame grows4B. After this explicit bridge adjustment,
all other bytes agree outside verified addresses. All109 direct branches
and60 jump-table entries reach corresponding native instructions
(`3a19-accounted-identity.json`). Locked full build and59 focused checks
pass. External formatter body and live rendering remain unchecked.

## 2026-11-13 - ANIM 0324 complete spawn dispatcher

Recovered normal-slot allocation, all79 kind cases, paired vehicle/shadow
allocation, all sound branches and native high-water updates. The62-Word
lookup at3BB2, counts3620/3622, coordinate maps and terrain deltas reuse
existing logical storage. Native vehicle indexing multiplies by18 bytes,
not10:36A0/36AA are the two coordinate views in an18-byte row. Twelve
initialized rows have alternating25/31 kinds; the typed DS read span
33D0..45CF preserves every Byte terrain index including native unchecked
out-of-domain reads. It is a view of DGROUP, not a new allocation or a
claim that all256 indexed rows are valid vehicle entries.

Moved the unchanged private near0025 initializer before its first source
caller. Four local typed views bind actual GFX154C, THINTERG3E51,
OBJEKT00EF and ANIM000C; grouping existing coordinate words removes16
redundant slot-base computations. Full linked10410B vs10464,3561 vs3545
instructions, shape F1 .983394. The complete minus54B gap is48B bindings
less102B saved by51 indirect calls; frame grows16B. After this explicit
bridge adjustment and proven address operands, every other byte agrees.
All153 direct branches,129 jump-table entries and39 near initializer
calls verified (`0324-accounted-identity.json`). Locked full build and59
focused checks pass. External providers and live spawning remain unchecked.

## 2026-11-13 - completed logical-owner recovery checkpoint

All17 previously blocked DATWIN/ANIM bodies are now committed individually.
Twelve agree outside proven address operands; four have fully accounted
typed-provider bridge differences. The timer retains its measured74B gap.
The lane has six verified native no-ops and zero unclassified empty native
bodies (`g03-lane-completed-audit.json`); old owner-blocker notes are superseded.

Final locked image SHA256:
4129e6e2191c72ed303bc5bfd2cf62f535aa2b4b641ba05f21b5068f79536b62.
Full make check:169 tests,8 failures,1 skip. All eight failure identities
match the saved baseline after excluding its archive-only git fixture and
the now-corrected loader-chain expectation. Seven are existing native
integration failures; the eighth is deliberately frozen status freshness.
Ruff, metadata freshness,23 form layouts and documentation checks pass.
The59 focused checks pass after every recovered body. All224 baseline
import pairs and12 module entries remain unchanged;17 reference imports
are still absent, with none added. P7376/P737A remain unchanged. No live
gameplay or raw whole-image identity claim is made.

2026-11-13: DATWIN4:3A78 (395F mouse release) loads LES DI,[6EEE], PUSH ES, PUSH DI before3A7E->13:0F52: offset Word6EEE, segment Word6EF0. Compiling the actual MAP declarations proves Pad1751=G6EE8+2 and G6F04-Pad1751=26, so index5 selected6EEF; corrected to4. Linked body remains348B vs334,123 vs118 instructions (same existing adapter gap); exactly two LES operands decrease by1, and their new address is22B before the actual main timer's G6F04 root. Locked build and59 focused checks pass (`pointer-395f-verified.json`).

2026-11-13: DATWIN4:3D9F (3D30 keyboard) has the same LES DI,[6EEE], PUSH ES, PUSH DI before3DA5->13:0F52; corrected its Pad1751 index5 to4 too. Linked149B vs135,52 vs47 instructions: only the two LES operands decrease by1; offset/segment now select6EEE/6EF0, with unchanged existing14B adapter gap. Locked build and59 focused checks pass (`pointer-3d30-verified.json`); both sites use the same cell as ABRECHNE, not separate6EEF storage.
