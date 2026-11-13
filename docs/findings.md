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
## G05 screen setup wrapper and NE decoder (2026-11-12)

**Candidate:** GFX `6:2E89`, complete native extent 11 bytes, calls the
unit-private near entries `2D80` then `2E48`. The generated Pascal now preserves
that order and the near return; both callees remain empty scaffolds.
`uv run --frozen python tools/byte_match.py --target 6:0x2e89 --source
.scratch/g05-2e89.pas --tag g05-2e89` measured 11 bytes / 6 instructions,
6/6 shape agreement, F1 1.00, 4/11 common byte prefix and zero exact occurrences.
The isolated probe excludes near-call placement from shape comparison; it does
not establish callee implementation or raw linked equality. The full locked
regenerate/build/compare succeeds and reports differing images. The 32 tests
selected by `tools/run_tests.py byte_match patch_gen_tree` pass.

`kuna disassemble original/holiday.exe 0x62e89 --addr --count 6` rejects the
NE file as an unrecognized object format ("Unknown MS-DOS file"). This is a
container-format limitation; no Kuna decompilation result is used. Continue
with the project's NE loader and 16-bit disassembler. The next bounded work is
recovering the two near callees before treating the wrapper as operational.

## G05 constant drawing forwarder (2026-11-12)

**Candidate:** GFX `6:1DAA`, complete extent 28 bytes / 12 instructions,
forwards two Integer words and a LongInt to the existing private near `1AE9`
with trailing LongInt 3 and Byte 0. The eight-byte argument frame is unchanged;
there are no callers in generated Pascal requiring conversion. The callee is
still a scaffold. `uv run --frozen python tools/byte_match.py --target
6:0x1daa --source .scratch/g05-1daa.pas --tag g05-1daa` measures 12/12 instruction
shapes, F1 1.00, 22/28 common byte prefix, zero exact occurrences. The near-call
displacement is excluded by the shape comparison; this is not raw equality.
The locked full build succeeds and whole-image comparison reports differences.

## G05 remaining empty-body triage (2026-11-12)

**Triage observations, not established blockers or match verdicts.** Callee bytes must
be inspected before any row is treated as blocked. Reviewed the native inventory bodies with
`decompile.Image`, `discover`, `procedure_body` and `internal_call_address_targets`
(the same NE APIs used by `tools/show_body.py`). The scratch receipt is
`.scratch/g05-audit.json`; it contains per-body extents, calls and fields, not a
second metadata store. Reference SHA-256: `dfdfe07f7cc34cc1717c1a1419f2ab773a13d074e8bbcb0d33659c3e6575dd07`.
Compiler: pinned Delphi 1.0 image, configured switches plus `-$S-`, whole-program rebuild.
Current symbols are in `src/main/GFX.PAS`, `GELD.PAS`, and `EREIGN.PAS`, generated
by `tools/gen_tree.py`. A missing relocation target below means this strict
NE target map has no identity at that site; it does not prove the callee cannot
be identified. Resolve the segment-word chain and check its terminal fixup, then
check the complete target body and formal frame before replacing the stub.
For record blockers, establish the named view, complete extent and formal kind
against the caller pushes before compiling a candidate. Synthetic helpers have
no independently bound native body and must not acquire an invented identity.

| Native identity | Extent | Necessary integration |
| --- | ---: | --- |
| `14:04D3` | 845 | At0715/07D5, needs the same G04-owned String formatter declaration. |
| `14:16B7` | 1262 | At1A4F/1AA4/1AE3, needs the same G04-owned String formatter declaration. |
| `14:210A` | 1293 | Needs LongInt returns from SEG15.Proc15_057A/014C and ABRECHNE.Proc1_0C6E; their current declarations are procedures. |
| `14:28D3` | 485 | Needs the shared mutable DATWIN-owned pointer at DS737A, allocated/fed as35 String[30] slots. A private GELD copy would disconnect its writer. |
| `14:2E6C` | 2662 | At31A7, consumes the LongInt returned by SEG15.Proc15_057A, currently declared as a procedure. |
| `18:0014` | 4667 | At008B and three other sites, consumes Boolean AL from MENU.Proc16_2831, currently a procedure. |
| `18:2373` | 2220 | At2B41, consumes Boolean AL from DARSTELL.Proc10_245B, currently a procedure. |
| `18:2CE5` | 9498 | At3203 and five other sites, consumes packed coordinate AX:DX from OBJEKT.Proc19_00EF, currently a procedure. |
| `18:5293` | 3851 | At578F and eleven other sites, consumes Boolean AL from ANIM.Proc17_5386, currently a procedure. |

This table was refreshed on2026-11-13 after resolving the original callee
questions. Twelve remaining G05 bodies need declarations or shared mutable
storage owned by other lanes; GFX11A0 is separately and explicitly G04's.
The native callees behind these dependencies have been inspected, as
recorded below. These are known ABI/ownership dependencies, not unresolved
callee names. `14:0AD5` is already an empty native body (8-byte inventory
extent), so it remains unchanged without a new byte verdict. The misleading
GFX canvas placeholders have been removed in favor of stock SDK calls;
published credit mouse handlers already have their measured bodies.

### Native regression control

Built `.scratch/baseline/HOLIDAY.DPR` from current local generated inputs with
GFX restored from commit `af155c0`, using `rebrew build delphi` and `-$S-`.
Ran `test_native_recovery` against that independent executable and against
our rebuild: both report the same seven failures across five tests. Besides
build-menu keyboard, failures cover both key/hide subcases, flag-refresh
offsets $2ADE/$2AF5, and volume/activation offsets $2453/$254F. The data-operand
drift and missing raw windows therefore predate these edits; they were not
fixed or counted as passing. Receipts: `.scratch/baseline-native-tests.txt`
and `.scratch/g05-native-tests.txt`.

## G05 GELD flag forwarder (2026-11-12)

**Candidate:** GELD `14:20E7`, complete 35-byte body / 14 instructions. The Byte
formal is stored at receiver +$188; NE fixups at $20F7/$2101 prove the targets
14:1EEB and 14:1F79. The existing TRec300.F188 view supplies that byte; the
second call uses an address cast to the existing pointer formal without moving
storage. `uv run --frozen python tools/byte_match.py --target 14:0x20e7 --source
.scratch/g05-20e7.pas --tag g05-20e7` measures all 14 instruction shapes in a
35-byte probe, F1 1.00, 17/35 common byte prefix, zero exact occurrences. Far-call
operands are excluded from that shape claim; their identities are separately
supported by the NE records. The locked full build succeeds and ne-compare
reports differing files. 1F79 remains empty, so the complete behavior is still
blocked by that callee; this is not a runnable-game or raw-byte claim.

### G05 final check receipt

`PATH="$HOME/.local/bin:$PATH" make check` passes frozen environment sync and
Ruff, then stops at the unittest gate: 130 tests in 138.304 seconds, eight
failures and one skip. Seven failures are reproduced by the untouched native
baseline above; the eighth is the expected status source-fingerprint failure,
since STATUS.md/status.json are deliberately left for integration. No other
new failures were reported. The earlier 32 targeted byte_match/patch_gen_tree
tests passed. This is a failed full check, not a successful publishing gate.

## G05 fixed buffer allocation (2026-11-12)

**Candidate:** GFX `6:0AD2`, complete 32-byte / 11-instruction body, allocates
$100 bytes through a var far pointer and clears the first byte. Reviewed
33:0182's wrapper and its 021F heap allocator: allocation returns AX:DX, the
free-list block path returns the address in AX:DX, and the wrapper pops one
size word. This supports GetMem rather than an invented target helper.
`tools/byte_match.py --target 6:0x0ad2 --source .scratch/g05-0ad2.pas --tag
g05-0ad2` under `uv run --frozen` measures 32 bytes, 11/11 shapes, F1 1.00,
7/32 common prefix and zero exact occurrences; the far-call operand differs.
The full locked build succeeds; ne-compare reports differences. All 38 selected
byte_match, patch_gen_tree, record_layout and synthetic_callers tests pass.
The earlier operand table is triage, not a list of established blockers:
callee bodies still need investigation before entries may be declared blocked.

## G05 fixed buffer release (2026-11-12)

**Candidate:** GFX `6:0C29`, complete 25 bytes / 9 instructions. Reviewed
33:019C and its 033C free-list routine: the wrapper reads size, offset and
selector from its three stack words and returns with `retf 6`; the helper
checks the heap signature $5054, coalesces free blocks and updates free space.
The caller now uses `FreeMem(P, $100)` through the native var pointer frame.
`uv run --frozen python tools/byte_match.py --target 6:0x0c29 --source
.scratch/g05-0c29.pas --tag g05-0c29` measures 9/9 shapes, F1 1.00,
17/25 prefix and zero exact occurrences. A strict scratch assertion using the
same NE loader checks all 21 non-call-operand bytes equal (the four far-call
operand bytes alone are excluded). The same assertion checks 28/32 bytes for
0AD2. Full locked rebuild succeeds; whole-image comparison still differs.

## G05 recover fixed buffer write (2026-11-12)

**Candidate:** GFX `6:0C42`, complete 32-byte / 16-instruction
body. The file formal is a var File and the buffer is a var far pointer. Callee 33:0CBE dispatches DOS AH=$40, scales count by the file record size, and returns with retf $E. Alternative 31:0CBE returns retf 8 and 32:0CBE returns near ret 8, rejecting those signatures. The local I-minus switch preserves the native unchecked I/O path.
`uv run --frozen python tools/byte_match.py --target 6:0x0c42
--source .scratch/g05-0c42.pas --tag g05-0c42-io` measures 16/16
instruction shapes, F1 1.00, 24/32 common prefix and zero exact
occurrences. The scratch strict-byte assertion checks every byte except the
native call operand bytes; no constants, fields, frame slots or cleanup bytes
are excluded. Receipt: `.scratch/0c42-measure-io.txt`. The full locked regenerate/build/compare
succeeds and reports differing files (`.scratch/0c42-build-io.txt`). Targeted byte_match and
record_layout tests pass. Generator SHA-256: `266c0239722194df646f4c16c97b7d311d6fbb38d9c997023ce725f7c352875f`.
This is a candidate body, not raw linked equality.

## G05 recover fixed buffer read (2026-11-12)

**Candidate:** GFX `6:0C62`, complete 32-byte / 16-instruction
body. Callee 33:0CB7 selects DOS AH=$3F and shares the inspected file-transfer body with 33:0CBE, returning with retf $E. The var File and var buffer pointer preserve the two far-address parameters; the local I-minus switch preserves the native unchecked transfer path.
`uv run --frozen python tools/byte_match.py --target 6:0x0c62
--source .scratch/g05-0c62.pas --tag g05-0c62` measures 16/16
instruction shapes, F1 1.00, 24/32 common prefix and zero exact
occurrences. The scratch strict-byte assertion checks every byte except the
native call operand bytes; no constants, fields, frame slots or cleanup bytes
are excluded. Receipt: `.scratch/0c62-measure.txt`. The full locked regenerate/build/compare
succeeds and reports differing files (`.scratch/0c62-build.txt`). Targeted byte_match and
record_layout tests pass. Generator SHA-256: `2107e138dfe40be45ac84b6165693ad7905643a60e7f188c25d401029055bf0b`.
This is a candidate body, not raw linked equality.

### G05 data-loader dependency and callback aliases

The coordinator reports an iterated-NE DGROUP decoding issue under investigation
in the owning lane. Heap/file wrapper evidence above comes from native code,
stack frames and runtime instructions, not raw segment-34 data offsets. Do not
use raw segment-34 bytes to infer VMTs or initial global values until that fix
is validated. The $5536/$5538 coordinate-grid observation is from instructions;
its complete initialized data view remains triage.

The empty published callback aliases share the identities already listed for
6:3EC4/3F22 and 14:04D3/0820/08E0/096D/09F7/0ADD/39BF. Their method receiver
frames still need reconciliation with the free-procedure candidates; they do
not represent additional native progress. GELD's empty BildimageMouseDown at
14:0300 shares an identity with the existing nonempty Proc14_0300 candidate;
its generic pointer/byte/word/record formals do not yet establish a safe method
forwarder. Inspect the original receiver's dispatch fields and VMT with the
correct logical data before connecting those definitions. MenuImageMouseMove
14:0AD5 already preserves its empty native body and reserved two-byte frame.

## G05 recover three buffer allocation (2026-11-12)

**Candidate:** GFX `6:0C82`, complete 45-byte / 18-instruction
body. The receiver is the existing TThree6 pointer record. Three allocation calls receive its fields at offsets 0, 4 and 8 in native order; PPByte6 views preserve their addresses without adding storage or changing field widths. The allocation callee body was inspected and recovered first.
`uv run --frozen python tools/byte_match.py --target 6:0x0c82
--source .scratch/g05-0c82.pas --tag g05-0c82` measures 18/18
instruction shapes, F1 1.00, 9/45 common prefix and zero exact
occurrences. The scratch strict-byte assertion checks every byte except the
native call operand bytes; no constants, fields, frame slots or cleanup bytes
are excluded. Receipt: `.scratch/0c82-measure.txt`. The full locked regenerate/build/compare
succeeds and reports differing files (`.scratch/0c82-build.txt`). Targeted byte_match and
record_layout tests pass. Generator SHA-256: `8cbdceab168b54f4233b4f6e5a549d4d4d01b89c8ada839ab6bf7938595f16fe`.
This is a candidate body, not raw linked equality.

## G05 direct-head segment chains (2026-11-12)

**Reproduced:** `internal_call_address_targets` resolves a direct relocation
head, then skips that record's chained walk. Thus the earlier strict-map triage
table describes an incomplete projection, not missing native target evidence.
The binary-specific `.scratch/g05-resolve-chains.py` composes the public
`relocation_records` and `chained_head_call_sites` APIs for every internal,
non-additive atype-2 record, including direct heads. It checks that no result
contradicts a direct identity before adding it. No shared tooling is changed.

For example, walking the chain from the relocation covering 6:2E4B proves all
12 calls in 6:2E48 target segment 9, preserving each call's own offset.
6:0C59 resolves to 33:0CBE; 6:0C79 resolves to 33:0CB7; 6:2BBC resolves to
6:03C1 and 6:2BD3 to 6:0413. The prior ambiguous-CBE analysis is now backed by
native relocation evidence in addition to rejecting return-convention controls.
Receipt: `.scratch/g05-chain-targets.json`. Continue inspecting callee bodies;
do not treat the earlier table as established blockers.

The library signature check `uv run --frozen rebrew library scan-signatures
--va 0x00060c42 --json` reports no signatures loaded (no local FLIRT signature
checkout). This is inconclusive. The runtime attribution above instead uses
native segment-chain identities, inspected complete callee stack/return
conventions, heap operations and DOS transfer opcodes. It does not assign an
unverified archive provider or count runtime bodies as recovered game code.

## G05 recover three buffer release (2026-11-12)

**Candidate:** GFX `6:0E42`, complete 45-byte / 18-instruction
body. The receiver is the existing TThree6 pointer record. Three calls release fields at offsets 0, 4 and 8 in native order through the inspected fixed-buffer free routine. No pointer is cleared afterward because the native body does not do so.
`uv run --frozen python tools/byte_match.py --target 6:0x0e42
--source .scratch/g05-0e42.pas --tag g05-0e42` measures 18/18
instruction shapes, F1 1.00, 9/45 common prefix and zero exact
occurrences. The scratch strict-byte assertion checks every byte except the
native call operand bytes; no constants, fields, frame slots or cleanup bytes
are excluded. Receipt: `.scratch/0e42-measure.txt`. The full locked regenerate/build/compare
succeeds and reports differing files (`.scratch/0e42-build.txt`). Targeted byte_match and
record_layout tests pass. Generator SHA-256: `a5106de23ce399b27d411298752e510307e024e4dc5ed2b8f9341ba9f4be4767`.
This is a candidate body, not raw linked equality.

## G05 recover three buffer write (2026-11-12)

**Candidate:** GFX `6:0E6F`, complete 60-byte / 27-instruction
body. The native file argument is forwarded three times, paired in order with pointer fields at offsets 0, 4 and 8 of TThree6. Each call uses the recovered 0C42 fixed-size transfer; the complete near/far frame and return cleanup match without masking those bytes.
`uv run --frozen python tools/byte_match.py --target 6:0x0e6f
--source .scratch/g05-0e6f.pas --tag g05-0e6f` measures 27/27
instruction shapes, F1 1.00, 14/60 common prefix and zero exact
occurrences. The scratch strict-byte assertion checks every byte except the
native call operand bytes; no constants, fields, frame slots or cleanup bytes
are excluded. Receipt: `.scratch/0e6f-measure.txt`. The full locked regenerate/build/compare
succeeds and reports differing files (`.scratch/0e6f-build.txt`). Targeted byte_match and
record_layout tests pass. Generator SHA-256: `faa97c50c3728eff4c0d398edba4ec448cc19b7d57aab175189b9bc271cfe280`.
This is a candidate body, not raw linked equality.

## G05 recover three buffer read (2026-11-12)

**Candidate:** GFX `6:0EAB`, complete 60-byte / 27-instruction
body. The native file argument is forwarded three times with pointer fields at offsets 0, 4 and 8 of TThree6. Each call uses the recovered 0C62 fixed-size read. Field addresses and the eight-byte argument frame are reproduced without introducing storage.
`uv run --frozen python tools/byte_match.py --target 6:0x0eab
--source .scratch/g05-0eab.pas --tag g05-0eab` measures 27/27
instruction shapes, F1 1.00, 14/60 common prefix and zero exact
occurrences. The scratch strict-byte assertion checks every byte except the
native call operand bytes; no constants, fields, frame slots or cleanup bytes
are excluded. Receipt: `.scratch/0eab-measure.txt`. The full locked regenerate/build/compare
succeeds and reports differing files (`.scratch/0eab-build.txt`). Targeted byte_match and
record_layout tests pass. Generator SHA-256: `7f58ab17d269b7191299d67e1eb1068d1fb27d4b4bbaf0e27f9c3073fa12d06d`.
This is a candidate body, not raw linked equality.

## G05 recover cursor field write (2026-11-12)

**Candidate:** GFX `6:03C1`, complete 82-byte / 40-instruction
body. The two Byte fields at receiver offsets 4 and 5 are written separately, followed by the Word at offset 6. The inspected runtime write takes the var file, field address, count and nil result pointer. Local I-minus preserves the native unchecked I/O path.
`uv run --frozen python tools/byte_match.py --target 6:0x03c1
--source .scratch/g05-03c1.pas --tag g05-03c1` measures 40/40
instruction shapes, F1 1.00, 24/82 common prefix and zero exact
occurrences. The scratch strict-byte assertion checks every byte except the
native call operand bytes; no constants, fields, frame slots or cleanup bytes
are excluded. Receipt: `.scratch/03c1-measure.txt`. The full locked regenerate/build/compare
succeeds and reports differing files (`.scratch/03c1-build.txt`). Targeted byte_match and
record_layout tests pass. Generator SHA-256: `b967321dcf2c715adb237b417e8058565805a0afb2117d190141bd86281a7bcd`.
This is a candidate body, not raw linked equality.

## G05 recover cursor field read (2026-11-12)

**Candidate:** GFX `6:0413`, complete 82-byte / 40-instruction
body. The two Byte fields at receiver offsets 4 and 5 are read separately, followed by the Word at offset 6. All field addresses, transfer widths and unchecked I/O behavior are preserved using the existing TCur6 view and the inspected runtime read routine.
`uv run --frozen python tools/byte_match.py --target 6:0x0413
--source .scratch/g05-0413.pas --tag g05-0413` measures 40/40
instruction shapes, F1 1.00, 24/82 common prefix and zero exact
occurrences. The scratch strict-byte assertion checks every byte except the
native call operand bytes; no constants, fields, frame slots or cleanup bytes
are excluded. Receipt: `.scratch/0413-measure.txt`. The full locked regenerate/build/compare
succeeds and reports differing files (`.scratch/0413-build.txt`). Targeted byte_match and
record_layout tests pass. Generator SHA-256: `ef63676937494b41576a6de7a4b8d16fbd289f4909146a43531cdcf7f365c7b5`.
This is a candidate body, not raw linked equality.

## G05 recover long integer square (2026-11-12)

**Candidate:** GFX `6:0F8D`, complete 37-byte / 12-instruction
body. Native AX:DX and CX:BX receive the same LongInt before calling 33:14A4. That inspected callee multiplies the two 32-bit operands on both its 386 and 16-bit paths. The body is therefore a LongInt square function with a four-byte result slot and retf 4, preserving low-32-bit multiplication behavior.
`uv run --frozen python tools/byte_match.py --target 6:0x0f8d
--source .scratch/g05-0f8d.pas --tag g05-0f8d` measures 12/12
instruction shapes, F1 1.00, 17/37 common prefix and zero exact
occurrences. The scratch strict-byte assertion checks every byte except the native call operand bytes; no constants, fields, frame slots or cleanup bytes are excluded. Receipt: `.scratch/0f8d-measure.txt`. The full locked regenerate/build/compare
succeeds and reports differing files (`.scratch/0f8d-build.txt`). Targeted byte_match and
record_layout tests pass. Generator SHA-256: `27e473923c6f297278c9c167a9976bbe4daaf21e7e9e96f3c3dcb342c282cfdb`.
This is a candidate body, not raw linked equality.

## G05 recover cursor string lookup (2026-11-12)

**Candidate:** GFX `6:032C`, complete 43-byte / 18-instruction
body. The native Byte at receiver offset 5 selects a 16-byte Pascal-string slot through the far pointer at offset 0. The one-based String[15] view reproduces the minus-16 index bias. The 12-slot extent follows the constructor allocation of $C0 bytes. The return uses the native hidden String result pointer and the inspected runtime string-copy routine.
`uv run --frozen python tools/byte_match.py --target 6:0x032c
--source .scratch/g05-032c.pas --tag g05-032c-12` measures 18/18
instruction shapes, F1 1.00, 35/43 common prefix and zero exact
occurrences. The scratch strict-byte assertion checks every byte except the native call operand bytes; no constants, fields, frame slots or cleanup bytes are excluded. Receipt: `.scratch/032c-measure-12.txt`. The full locked regenerate/build/compare
succeeds and reports differing files (`.scratch/032c-build.txt`). Targeted byte_match and
record_layout tests pass. Generator SHA-256: `71fc3a2fafbc6ef739a8e61b74606e2a19cebcd34ff990245d72b371f2e4309e`.
This is a candidate body, not raw linked equality.

## G05 near-marker regression correction (2026-11-12)

The original 6:2E89 isolated probe used the correct near return, but its
explanatory generator note lost the exact `, near` marker. The generated unit
therefore exposed a far interface declaration, so that earlier isolated result
did not establish the actual generated calling convention. Restored the marker
and regenerated the unit: 2E89 is implementation-private under `{$F-}` again.
The locked full build succeeds and ne-compare reports differing images.

`tools/test_native_recovery.py` now checks the native 2E89 tail is `ret`, the
wrapper has no interface declaration, and its active generated directive is
`{$F-}`. `tools/run_tests.py screen_setup_wrapper` passes. A rejecting control
runs the same assertion over the previously committed GFX snapshot and fails
specifically on the far interface declaration. Subsequent scratch procedure
checks also compare generated near/far scope with the native return before
accepting probe measurements. No new raw-byte verdict is recorded.

### G05 lane ownership update

6:11A0 is assigned to G04 for its typed LongInt-to-String prototype and body.
It is excluded from this lane; its generator entry and Pascal body remain
unchanged here. Shared 16E9/1716 wrapper definitions are also left untouched.

## G05 recover grouped decimal string formatting (2026-11-12)

**Candidate:** GFX `6:108B`, complete 273-byte / 99-instruction
body. The native near function copies its value String argument, chooses separators from the Byte mode at $64BE, pads to three digits excluding a leading minus sign, and inserts decimal/group separators. Built-in Insert reproduces the hidden temporary-buffer ABI of RTL 33:16E9 and 33:1716. Both callee bodies were inspected: the Char conversion returns with retf 2 and leaves the buffer address, while Insert consumes twelve bytes. The strict check preserves 245 of 273 bytes and verifies the Pascal zero-literal contents separately. No shared wrapper definitions were edited. The first full build timed out at 300 seconds under host load above 400; the serialized retry succeeded.
`uv run --frozen python tools/byte_match.py --target 6:0x108b
--source .scratch/g05-108b.pas --tag g05-108b` measures 99/99
instruction shapes, F1 1.00, 28/273 common prefix and zero exact
occurrences. The strict assertion excludes only runtime call operands, the mapped mode-byte address, and the separately content-checked Pascal zero literal address; all stack, branch and arithmetic bytes remain checked. Receipt: `.scratch/108b-measure.txt`. The full locked regenerate/build/compare
succeeds and reports differing files (`.scratch/108b-build-retry.txt`). Targeted byte_match and
record_layout tests pass. Generator SHA-256: `e08ab5579a4a987b60ce882e4c19e17ebf1b5a9b567e35b8f38d760d009f8672`.
This is a candidate body, not raw linked equality.

## G05 recover record word formatting (2026-11-12)

**Candidate:** GFX `6:0357`, complete 43-byte / 17-instruction
body. The Word at receiver offset 6 is zero-extended to a LongInt, converted through the inspected 32:0764 decimal formatter, and copied into the hidden String result. The native 256-byte temporary frame and retf 4 are preserved.
`uv run --frozen python tools/byte_match.py --target 6:0x0357
--source .scratch/g05-0357.pas --tag g05-0357` measures 17/17
instruction shapes, F1 1.00, 22/43 common prefix and zero exact
occurrences. The scratch strict-byte assertion checks every byte except the native call operand bytes; no constants, fields, frame slots or cleanup bytes are excluded. Receipt: `.scratch/0357-measure.txt`. The full locked regenerate/build/compare
succeeds and reports differing files (`.scratch/0357-build.txt`). Targeted byte_match and
record_layout tests pass. Generator SHA-256: `0010e354d1bf62c81b8bfa854b47589b7f0ebd9bd6f0d8ad0f4e7f75a053d41c`.
This is a candidate body, not raw linked equality.

## G05 bind grouped formatter to its native identity (2026-11-12)

**Candidate:** GFX `6:108B`, complete 273-byte / 99-instruction
body. The managed source identity is Proc6_0108B. Replaced its old two-parameter procedure with the verified one-String-argument function and built-in Insert body. Removed the unbound Proc6_108B duplicate and updated the inactive synthetic caller to consume a String result. The new native-protocol regression first failed on the duplicate and wrong bound procedure; it now checks exactly one function under the managed symbol with the native hidden-result and ret 4 protocol. Shared helper definitions remain untouched.
`uv run --frozen python tools/byte_match.py --target 6:0x108b
--source .scratch/g05-108b.pas --tag g05-108b` measures 99/99
instruction shapes, F1 1.00, 28/273 common prefix and zero exact
occurrences. The strict assertion excludes only runtime call operands, the mapped mode-byte address, and the separately content-checked Pascal zero literal address; all stack, branch and arithmetic bytes remain checked. Receipt: `.scratch/108b-measure.txt`. The full locked regenerate/build/compare
succeeds and reports differing files (`.scratch/108b-canonical-build.txt`). Targeted byte_match and
native calling-convention tests pass. Generator SHA-256: `fbea0a63c5008daa981f5a4644a3e93a1a1cbe04061b5a9bc1318a04c06139b7`.
This is a candidate body, not raw linked equality.

## G05 recover grouped integer string protocol (2026-11-12)

**Candidate:** GFX `6:0FDD`, complete 172-byte / 65-instruction
body. The native value String is copied from bp+6 and the hidden result pointer is at bp+$A; retf 4 proves the explicit output-pointer procedure declaration was wrong. Replaced it with a one-String-argument function, kept the native separator selection and insertion order, and used built-in Insert rather than the shared empty wrappers. Strict comparison checks 158/172 bytes, excluding only three runtime call operands and the mode-byte address. The updated native-protocol test rejected the previous procedure before the fix and now covers both formatters. The inactive synthetic caller consumes the String result; shared wrapper definitions are unchanged.
`uv run --frozen python tools/byte_match.py --target 6:0x0fdd
--source .scratch/g05-0fdd.pas --tag g05-0fdd` measures 65/65
instruction shapes, F1 1.00, 28/172 common prefix and zero exact
occurrences. The scratch strict-byte assertion checks all bytes except native call operands and explicitly mapped absolute data displacements; adjacent Word addresses must still differ by two. Stack slots, loop branches, widths and constants remain checked. Receipt: `.scratch/0fdd-measure.txt`. The full locked regenerate/build/compare
succeeds and reports differing files (`.scratch/0fdd-build.txt`). Targeted byte_match and
native calling-convention tests pass. Generator SHA-256: `557a1f6e4d9d0e411e1335bf796eeaade1524825b95437cfbfa705c04405d2bf`.
This is a candidate body, not raw linked equality.

## G05 adjusted-word decimal conversion (2026-11-12)

**Candidate:** 6:02EF, 61 bytes / 24 instructions. Zero-extends the Word at
receiver +6, subtracts the LongInt argument, takes the existing 0F19 maximum
with $7CC, converts through 32:0764, and copies the String result. Expanded
NE chains prove all three callees, including final 33:15E7. The eight-byte
formal frame and hidden String result at bp+$E are preserved.

The interrupted byte_match loop had already completed its S-minus minimal
and Forms builds. Compared those real executables through public
`byte_match.target_function`, `prologue` and `find_candidate` under
`uv run --frozen python -`, verifying retained BMATCHU.PAS bytes equal the
probe input first. Both compare at F1 1.00, 24/24 instructions, 33/61 prefix;
all 49 non-call-operand bytes are equal. Source/executable hashes and exact
locations are in `.scratch/02ef-reused-measure.txt`; source is
`.scratch/g05-02ef.pas`. No new compiler result was substituted or inferred.
The locked full build/compare succeeds (`.scratch/02ef-build.txt`), with
whole files still differing. All 19 selected measurement and native ABI tests
pass. No raw linked verdict is recorded. Generator SHA-256: `1f1ce2ddcee2e95a4e3d2ad64fa4ecc8fd0ac19c4b6d967065d7145561a286f7`.

## G05 intentionally empty mouse-move callback (2026-11-12)

**Measured existing body:** 14:0AD5, TGeldmenuform.MenuImageMouseMove, is
intentionally empty. Its complete native extent is eight bytes. Located the
rebuilt method through its published RTTI entry (unique match), then compared
all eight bytes without exclusions: equal at rebuilt segment 1 offset $3C5E.
Body SHA-256: `cd7f3ef7c523a671d549f146daf72b95ec2f1d5346fe0d2d991db63261b662dc`.
Rebuilt image SHA-256: `cdfdd0cb22f03bb835b77e5a1dfdcd35307adf609f5726638c3b9d922905cd31`.
Receipt: `.scratch/empty-mousemove-measure.txt`, measured with
`decompile.published_methods`, `discover` and the NE segment readers under
`uv run --frozen python -`. The reserved Integer preserves the native two-byte
frame; adding behavior would be incorrect. This is full body-byte agreement
for this existing callback, not a stored Pascal function verdict or whole-file
equality. Its source remains unchanged.

## G05 formatter caller-side String protocol (2026-11-12)

The formatter ABI is also evidenced at callers, not only their return tails.
Expanded NE call chains find four far calls to 6:0FDD and one near call to
6:108B. At 6:1235 and 6:12FA, inside 6:11A0, the caller prepares SS-relative
result buffers, converts a LongInt through 32:0764, passes that String value
into 0FDD, then consumes its result in the following concatenation. At 6:1404,
inside 6:13DA, the analogous nested conversion calls near 108B and copies its
result to the caller's hidden result buffer at bp+$A. These sequences require
a returned String-buffer address; an ordinary explicit-output procedure that
pops both pointer parameters consumes the wrong stack words. The near/far
cleanup difference is retained by the corrected function declarations.

Receipt `.scratch/formatter-callers.txt` was produced by walking native
procedure bodies and the expanded internal segment-chain map under
`uv run --frozen python -`. No 6:11A0 source or prototype was changed in this
lane. Its caller bytes are evidence only; G04 owns that entry.

## G05 correct indexed buffer reference passing (2026-11-12)

**Candidate:** GFX `6:0B3D`, complete 57-byte / 21-instruction
body. The native LES at BP+8 and six-byte far cleanup require a reference to the buffer pointer. The byte getter retains its unsigned index guard and FF sentinel; its callee reads the length byte through that same pointer reference.
`uv run --frozen python tools/byte_match.py --target 6:0x0b3d
--source .scratch/g05-0b3d.pas --tag g05-0b3d` measures 21/21
instruction shapes, F1 1.00, 10/57 common prefix and zero exact
occurrences. The scratch strict-byte assertion checks every byte except the native call operand bytes; no constants, fields, frame slots or cleanup bytes are excluded. Receipt: `.scratch/0b3d-measure.txt`. The full locked regenerate/build/compare
succeeds and reports differing files (`.scratch/0b3d-build.txt`). Targeted byte_match and
native calling-convention tests pass. Generator SHA-256: `ce4dcd9b8e32932e35503125d6901f14d95a380b2095da7d82d7a17bd32b6f04`.
This is a candidate body, not raw linked equality.

## G05 restore indexed buffer removal (2026-11-12)

**Candidate:** GFX `6:0B76`, complete 139-byte / 53-instruction
body. The routine returns the removed Byte, shifts the remaining bytes, and decrements the length only for a valid nonzero index. Native callee and reference-parameter evidence preserves the FF sentinel and unsigned loop bounds.
`uv run --frozen python tools/byte_match.py --target 6:0x0b76
--source .scratch/g05-0b76.pas --tag g05-0b76` measures 53/53
instruction shapes, F1 1.00, 10/139 common prefix and zero exact
occurrences. The scratch strict-byte assertion checks every byte except the native call operand bytes; no constants, fields, frame slots or cleanup bytes are excluded. Receipt: `.scratch/0b76-measure.txt`. The full locked regenerate/build/compare
succeeds and reports differing files (`.scratch/0b76-build.txt`). Targeted byte_match and
native calling-convention tests pass. Generator SHA-256: `88a7e428aa4eceab18111a3262ed538d7f7c0fa5c5f8097b79d3b52f753c0957`.
This is a candidate body, not raw linked equality.

## G05 restore data loading root calls (2026-11-12)

**Candidate:** GFX `6:2E48`, complete 65-byte / 16-instruction
body. All twelve far-call targets resolve through native NE chains to the existing HAUS procedures. Their native return cleanup and current declarations agree; the caller retains its near return.
`uv run --frozen python tools/byte_match.py --target 6:0x2e48
--source .scratch/g05-2e48.pas --tag g05-2e48` measures 16/16
instruction shapes, F1 1.00, 5/65 common prefix and zero exact
occurrences. The scratch strict-byte assertion checks every byte except the native call operand bytes; no constants, fields, frame slots or cleanup bytes are excluded. Receipt: `.scratch/2e48-measure.txt`. The full locked regenerate/build/compare
succeeds and reports differing files (`.scratch/2e48-build.txt`). Targeted byte_match and
native calling-convention tests pass. Generator SHA-256: `aa410c046da66000583de3e0d293e05de0d90664bfb829ce560261f133f068f8`.
This is a candidate body, not raw linked equality.

## G05 restore setup buffer allocations (2026-11-12)

**Candidate:** GFX `6:2D80`, complete 200-byte / 56-instruction
body. Thirteen inspected GetMem calls retain their native allocation sizes and order. Existing MAP storage owns every pointer cell; the source uses views over those cells and creates no duplicate allocation globals.
`uv run --frozen python tools/byte_match.py --target 6:0x2d80
--source .scratch/g05-2d80.pas --tag g05-2d80-view` measures 56/56
instruction shapes, F1 1.00, 7/200 common prefix and zero exact
occurrences. The scratch strict-byte assertion checks all bytes except native call operands and explicitly mapped absolute data displacements; adjacent Word addresses must still differ by two. Stack slots, loop branches, widths and constants remain checked. Receipt: `.scratch/2d80-measure-view.txt`. The full locked regenerate/build/compare
succeeds and reports differing files (`.scratch/2d80-build.txt`). Targeted byte_match and
native calling-convention tests pass. Generator SHA-256: `9a88b369412bb5d5fe256175aa319acb0f1be3f989191cba3e5671207272bb9f`.
This is a candidate body, not raw linked equality.

## G05 restore coordinate grid initialization (2026-11-12)

**Candidate:** GFX `6:2BDC`, complete 131-byte / 45-instruction
body. The eleven by sixty-one grid uses four-byte coordinate pairs, native column stride F4, and signed arithmetic. The pointer and integer views reuse existing MAP storage; reserved locals preserve the evidenced stack slots.
`uv run --frozen python tools/byte_match.py --target 6:0x2bdc
--source .scratch/g05-2bdc.pas --tag g05-2bdc-view` measures 45/45
instruction shapes, F1 1.00, 6/131 common prefix and zero exact
occurrences. The scratch strict-byte assertion checks all bytes except native call operands and explicitly mapped absolute data displacements; adjacent Word addresses must still differ by two. Stack slots, loop branches, widths and constants remain checked. Receipt: `.scratch/2bdc-measure-view.txt`. The full locked regenerate/build/compare
succeeds and reports differing files (`.scratch/2bdc-build.txt`). Targeted byte_match and
native calling-convention tests pass. Generator SHA-256: `39c6c946203cac02d57d1c0e6f71bd198474d9532691831f5e4b81e8b1c6d92f`.
This is a candidate body, not raw linked equality.

## G05 restore indexed three-buffer lookup (2026-11-12)

**Candidate:** GFX `6:0D20`, complete 81-byte / 31-instruction
body. The native order reads buffer 1 into unsigned Word X, buffer 2 into Word Y, then returns the Byte from buffer 0. All three calls use the evidenced pointer-reference getter.
`uv run --frozen python tools/byte_match.py --target 6:0x0d20
--source .scratch/g05-0d20.pas --tag g05-0d20` measures 31/31
instruction shapes, F1 1.00, 18/81 common prefix and zero exact
occurrences. The scratch strict-byte assertion checks every byte except the native call operand bytes; no constants, fields, frame slots or cleanup bytes are excluded. Receipt: `.scratch/0d20-measure.txt`. The full locked regenerate/build/compare
succeeds and reports differing files (`.scratch/0d20-build.txt`). Targeted byte_match and
native calling-convention tests pass. Generator SHA-256: `e169eed86b653e4bd9996c6f7899973403e78908dacad2e08af516efa22189ea`.
This is a candidate body, not raw linked equality.

## G05 restore three-buffer indexed removal (2026-11-12)

**Candidate:** GFX `6:0D71`, complete 90-byte / 35-instruction
body. Short circuit evaluation preserves the native mutation order 0, 2, 1 and the FF sentinel. Earlier removals are not rolled back when a later check fails.
`uv run --frozen python tools/byte_match.py --target 6:0x0d71
--source .scratch/g05-0d71.pas --tag g05-0d71` measures 35/35
instruction shapes, F1 1.00, 14/90 common prefix and zero exact
occurrences. The scratch strict-byte assertion checks every byte except the native call operand bytes; no constants, fields, frame slots or cleanup bytes are excluded. Receipt: `.scratch/0d71-measure.txt`. The full locked regenerate/build/compare
succeeds and reports differing files (`.scratch/0d71-build.txt`). Targeted byte_match and
native calling-convention tests pass. Generator SHA-256: `d9303972c553d26b1b560f59bab741af6e08056f232765f851ff26d89c67f6da`.
This is a candidate body, not raw linked equality.

## G05 restore saved cursor field output (2026-11-12)

**Candidate:** GFX `6:2BAE`, complete 23-byte / 11-instruction
body. The native global 65D6 is the existing MAP pointer cell. The pointed record and file are passed by reference to the inspected field writer 6:03C1.
`uv run --frozen python tools/byte_match.py --target 6:0x2bae
--source .scratch/g05-2bae.pas --tag g05-2bae` measures 11/11
instruction shapes, F1 1.00, 10/23 common prefix and zero exact
occurrences. The scratch strict-byte assertion checks all bytes except native call operands and explicitly mapped absolute data displacements; adjacent Word addresses must still differ by two. Stack slots, loop branches, widths and constants remain checked. Receipt: `.scratch/2bae-measure.txt`. The full locked regenerate/build/compare
succeeds and reports differing files (`.scratch/2bae-build.txt`). Targeted byte_match and
native calling-convention tests pass. Generator SHA-256: `a24805305fc35d2bb36149a5d11b7a027b5ed2ba8caadbfb525e3543db46b3fb`.
This is a candidate body, not raw linked equality.

## G05 restore saved cursor field input (2026-11-12)

**Candidate:** GFX `6:2BC5`, complete 23-byte / 11-instruction
body. The native global 65D6 is the existing MAP pointer cell. The pointed record and file are passed by reference to the inspected field reader 6:0413.
`uv run --frozen python tools/byte_match.py --target 6:0x2bc5
--source .scratch/g05-2bc5.pas --tag g05-2bc5` measures 11/11
instruction shapes, F1 1.00, 10/23 common prefix and zero exact
occurrences. The scratch strict-byte assertion checks all bytes except native call operands and explicitly mapped absolute data displacements; adjacent Word addresses must still differ by two. Stack slots, loop branches, widths and constants remain checked. Receipt: `.scratch/2bc5-measure.txt`. The full locked regenerate/build/compare
succeeds and reports differing files (`.scratch/2bc5-build.txt`). Targeted byte_match and
native calling-convention tests pass. Generator SHA-256: `c219d8de83145ac0c80dec696074808554409d78ef33b819e653c06f1f46c6c0`.
This is a candidate body, not raw linked equality.

## G05 restore scaled integer formatting (2026-11-12)

**Candidate:** GFX `6:13DA`, complete 62-byte / 23-instruction
body. The native factor is the LongInt at DS7346, the final four bytes of MAP.TileAnchorB. The routine multiplies at LongInt width, converts to decimal, then invokes the bound near grouped formatter. No initial value is inferred from encoded DGROUP data.
`uv run --frozen python tools/byte_match.py --target 6:0x13da
--source .scratch/g05-13da.pas --tag g05-13da` measures 23/23
instruction shapes, F1 1.00, 24/62 common prefix and zero exact
occurrences. The scratch strict-byte assertion checks all bytes except native call operands and explicitly mapped absolute data displacements; adjacent Word addresses must still differ by two. Stack slots, loop branches, widths and constants remain checked. Receipt: `.scratch/13da-measure.txt`. The full locked regenerate/build/compare
succeeds and reports differing files (`.scratch/13da-build.txt`). Targeted byte_match and
native calling-convention tests pass. Generator SHA-256: `d8f603c993e1af1a80bbb7be4153fc56c42a1555b3b8e12b73eb1ea4676efd3b`.
This is a candidate body, not raw linked equality.

## G05 credit mouse-down dispatch (2026-11-12)

GFX `6:3EC4` is the published `TCreditform.BildMouseDown` method, not
a dead free procedure. The old unbound aliases and their incorrect far-VMT
implementation are removed. The method reuses `OPTION.PDispatch`: nine
instance bytes followed by a near VMT pointer, with Slot6 at VMT+1C. It
tries the embedded receiver at +2A2 before +18C, short circuits their Boolean
results, and refreshes the image at +17C when either succeeds.

The isolated complete 94-byte / 33-instruction probe measures F1 1.00,
86-byte common prefix, zero exact occurrences, and 90/94 strict bytes; only
the direct Refresh address is excluded, never either indirect slot operand.
Receipt: `.scratch/credit-down-measure.txt`. The published method in the
whole-program build passes the same 90-byte assertion and its actual NE
callee resolves to a 19-byte body identical to native `29:22C6` (Refresh).
The regression fails against the preceding empty method and passes now
(`.scratch/credit-before.txt`, `.scratch/credit-down-tests.txt`; 20 tests).
Locked regeneration/build/compare succeeds, with differing files. Generator
SHA-256: `2fdf1f508b6e4741e497a83c8db790e7591d9710770974e87bab5f945c75d9a3`.
This is relocation-aware candidate agreement, not raw linked equality.

## G05 credit mouse-up dispatch (2026-11-12)

GFX `6:3F22` is the published `TCreditform.BildMouseUp` method. It uses
the same two embedded receivers and short circuit ordering as 3EC4, with
`OPTION.PDispatch.Slot7` at VMT+20. Both unbound numeric aliases are
removed. The existing byte-extent views do not supply a VMT type.

Complete isolated probe: 94 bytes, 33/33 instruction shapes, F1 1.00,
86-byte common prefix and zero exact occurrences
(`.scratch/credit-up-measure.txt`). Strict comparison retains 90/94 bytes,
including both indirect-call operands. The same assertion passes against
the actual published method in the rebuilt image; the excluded direct
call resolves to the exact 19 native bytes at `29:22C6`. All 20 selected
comparison and ABI tests pass (`.scratch/credit-up-tests.txt`). The locked
whole-program build succeeds and files differ. Generator SHA-256:
`d71963f88825e024fb3b08043cd7a8241c35197e37cb678d07ddb7a4e68ccef3`.
No raw linked equality is claimed. This and the 3EC4 entry supersede the
old assertions that these callbacks were dead or required far VMT fields.

## G05 restore text rendering buffer cleanup (2026-11-12)

**Candidate:** GFX `6:2B7E`, complete 48-byte / 16-instruction
body. The inspected runtime 33:20C4 is nil-guarded virtual destruction, expressed by TObject.Free. The two 256-byte heap releases preserve the native pointer-cell order 65DE then 65DA.
`uv run --frozen python tools/byte_match.py --target 6:0x2b7e
--source .scratch/g05-2b7e.pas --tag g05-2b7e` measures 16/16
instruction shapes, F1 1.00, 5/48 common prefix and zero exact
occurrences. The scratch strict-byte assertion checks all bytes except native call operands and explicitly mapped absolute data displacements; adjacent Word addresses must still differ by two. Stack slots, loop branches, widths and constants remain checked. Receipt: `.scratch/2b7e-measure.txt`. The full locked regenerate/build/compare
succeeds and reports differing files (`.scratch/2b7e-build.txt`). Targeted byte_match and
native calling-convention tests pass. Generator SHA-256: `4d638d89922ef0a2d32bebabdbfefb2d25d5cc8dd443a7ead02ae8d5f0616df4`.
This is a candidate body, not raw linked equality.

## G05 restore loading progress sequence (2026-11-12)

**Candidate:** GFX `6:3932`, complete 66-byte / 27-instruction
body. The four progress updates use the existing pointer cell at 722E and the inspected HIGHSCOR 8:376E contract, interleaved with the three native near roots. Address-of-dereference retains the pointer value while reproducing the native LES push form.
`uv run --frozen python tools/byte_match.py --target 6:0x3932
--source .scratch/g05-3932.pas --tag g05-3932` measures 27/27
instruction shapes, F1 1.00, 7/66 common prefix and zero exact
occurrences. The scratch strict-byte assertion checks all bytes except native call operands and explicitly mapped absolute data displacements; adjacent Word addresses must still differ by two. Stack slots, loop branches, widths and constants remain checked. Receipt: `.scratch/3932-measure.txt`. The full locked regenerate/build/compare
succeeds and reports differing files (`.scratch/3932-build.txt`). Targeted byte_match and
native calling-convention tests pass. Generator SHA-256: `20cef2556bcfa8de98ed88a2376b09aa1f31813369d827701eee8022e720193f`.
This is a candidate body, not raw linked equality.

## G05 restore loading cursor transitions (2026-11-12)

**Candidate:** GFX `6:390E`, complete 36-byte / 15-instruction
body. The inspected 30:5DBE setter is expressed by Screen.Cursor around the bound MAP loading root. The source retains the native cursor number minus thirteen explicitly; the standard hourglass constant had a different value and failed the strict check.
`uv run --frozen python tools/byte_match.py --target 6:0x390e
--source .scratch/g05-390e.pas --tag g05-390e` measures 15/15
instruction shapes, F1 1.00, 7/36 common prefix and zero exact
occurrences. The scratch strict-byte assertion checks all bytes except native call operands and explicitly mapped absolute data displacements; adjacent Word addresses must still differ by two. Stack slots, loop branches, widths and constants remain checked. Receipt: `.scratch/390e-measure.txt`. The full locked regenerate/build/compare
succeeds and reports differing files (`.scratch/390e-build.txt`). Targeted byte_match and
native calling-convention tests pass. Generator SHA-256: `5674488ac9117a2c03b0bcfd6726f02a1e601755a4cde35a49b2dc6a39ac10ff`.
This is a candidate body, not raw linked equality.

## G05 restore finance window collapse path (2026-11-12)

**Candidate:** GELD `14:2BB4`, complete 44-byte / 17-instruction
body. The resolved SOUND and DATEN calls precede the native Height setter and BringToFront method. The sole four-byte formal is the control pointer; the existing MAP 6532 cell supplies the foreground receiver.
`uv run --frozen python tools/byte_match.py --target 14:0x2bb4
--source .scratch/g05-2bb4.pas --tag g05-2bb4` measures 17/17
instruction shapes, F1 1.00, 6/44 common prefix and zero exact
occurrences. The scratch strict-byte assertion checks all bytes except native call operands and explicitly mapped absolute data displacements; adjacent Word addresses must still differ by two. Stack slots, loop branches, widths and constants remain checked. Receipt: `.scratch/2bb4-measure.txt`. The full locked regenerate/build/compare
succeeds and reports differing files (`.scratch/2bb4-build.txt`). Targeted byte_match and
native calling-convention tests pass. Generator SHA-256: `9f3c54d208c033cd79464bacb55224d32a815b7e7cb033c5b3bd59b10e6f1e9f`.
This is a candidate body, not raw linked equality.

## G05 event boundary predicate storage blocker (2026-11-12)

**Claim and confidence:** Native EREIGN `18:2C1F` is a near Boolean function
with one two-byte argument and a 12-byte frame (198 bytes, 63 instructions).
Its 40-byte slot stride and coordinate fields +22/+24 are evidenced by
code. The native DS:36A0 table is initialized data; this checkout cannot
bind it through the encoded DATAVAL image, which ends at 2D78.

**Inputs:** Reference SHA-256 `dfdfe07f7cc34cc1717c1a1419f2ab773a13d074e8bbcb0d33659c3e6575dd07`;
Delphi 1.0 Win16 profile; current generated source remains the empty scaffold.
The complete disassembly is `.scratch/ereign-2c1f-native.txt`. Both callees
were resolved through NE chains and their own bodies inspected:
`0:3DC9` is the signed-coordinate tile reader, `6:154C` writes two Word
coordinates (`.scratch/ereign-2c1f-callees.txt`). Neither signature remains
an unresolved dependency. The table indexes are the tile kind minus 40,
restricted to 0..11, at stride 18; offsets 0, 2, A, C are read. Its
minimum evidenced extent is 216 bytes, DS:36A0..3777. The alternate X and
Y equality checks form separate OR arms; combining them with AND would
change native behavior.

**Interpretation and next action:** A pointer cast into the current encoded
segment would select unrelated bytes. Copying extracted table data into
this lane would also bypass its storage owner. Wait for G04's iterated
DGROUP loader correction and regenerated DATAVAL, then bind the complete
logical table view and measure the predicate. No body or byte verdict is
claimed while that owned storage is unavailable.

## G05 restore information image clearing (2026-11-12)

**Candidate:** GFX `6:213F`, complete 105-byte / 37-instruction
body. The inspected bitmap canvas getter, image canvas getter and canvas handle getter are expressed through stock Graphics and ExtCtrls methods. DATWIN.THauptschirm.InfoImage is the native field at 194. The native source bitmap pointer is the view at MAP.Pad5FE4 plus 2A; BitBlt keeps the native dimensions and raster operation.
`uv run --frozen python tools/byte_match.py --target 6:0x213f
--source .scratch/g05-213f.pas --tag g05-213f` measures 37/37
instruction shapes, F1 1.00, 6/105 common prefix and zero exact
occurrences. The scratch strict-byte assertion checks all bytes except native call operands and explicitly mapped absolute data displacements; adjacent Word addresses must still differ by two. Stack slots, loop branches, widths and constants remain checked. Receipt: `.scratch/213f-measure.txt`. The full locked regenerate/build/compare
succeeds and reports differing files (`.scratch/213f-build.txt`). Targeted byte_match and
native calling-convention tests pass. Generator SHA-256: `78a0272e686127cd19bb3a007b076c3f5e338c85f09976679270cdd020b9f46a`.
This is a candidate body, not raw linked equality.

## G05 restore status image clearing (2026-11-12)

**Candidate:** GFX `6:21A8`, complete 105-byte / 37-instruction
body. The same inspected stock canvas methods clear THauptschirm.Statusimage at native field 198. MAP.Pad5FE4 plus 2E is the source bitmap pointer view. Stack slots, raster operation and dimensions remain native.
`uv run --frozen python tools/byte_match.py --target 6:0x21a8
--source .scratch/g05-21a8.pas --tag g05-21a8` measures 37/37
instruction shapes, F1 1.00, 6/105 common prefix and zero exact
occurrences. The scratch strict-byte assertion checks all bytes except native call operands and explicitly mapped absolute data displacements; adjacent Word addresses must still differ by two. Stack slots, loop branches, widths and constants remain checked. Receipt: `.scratch/21a8-measure.txt`. The full locked regenerate/build/compare
succeeds and reports differing files (`.scratch/21a8-build.txt`). Targeted byte_match and
native calling-convention tests pass. Generator SHA-256: `12c57a82e0cf307fcd9f1a54dcdbe7d50910bdbd0320db890b8707d949319c46`.
This is a candidate body, not raw linked equality.

## G05 restore information text display (2026-11-12)

**Candidate:** GFX `6:228D`, complete 81-byte / 31-instruction
body. The single String formal preserves the native 256-byte value copy and four-byte cleanup. The existing text renderer receives the exact native constants and the public InfoImage field at 194 after the measured clearing call.
`uv run --frozen python tools/byte_match.py --target 6:0x228d
--source .scratch/g05-228d.pas --tag g05-228d` measures 31/31
instruction shapes, F1 1.00, 34/81 common prefix and zero exact
occurrences. The scratch strict-byte assertion checks all bytes except native call operands and explicitly mapped absolute data displacements; adjacent Word addresses must still differ by two. Stack slots, loop branches, widths and constants remain checked. Receipt: `.scratch/228d-measure.txt`. The full locked regenerate/build/compare
succeeds and reports differing files (`.scratch/228d-build.txt`). Targeted byte_match and
native calling-convention tests pass. Generator SHA-256: `d974b0d93ca743485563dd48a091cbd71463f5403a6bf03b758dbf8f93be2d27`.
This is a candidate body, not raw linked equality.

## G05 restore status text display (2026-11-12)

**Candidate:** GFX `6:22DE`, complete 79-byte / 31-instruction
body. The String value parameter preserves the native copy frame and cleanup. Statusimage at native field 198 is passed to the existing text renderer with the evidenced constants after the measured status clearing call.
`uv run --frozen python tools/byte_match.py --target 6:0x22de
--source .scratch/g05-22de.pas --tag g05-22de` measures 31/31
instruction shapes, F1 1.00, 33/79 common prefix and zero exact
occurrences. The scratch strict-byte assertion checks all bytes except native call operands and explicitly mapped absolute data displacements; adjacent Word addresses must still differ by two. Stack slots, loop branches, widths and constants remain checked. Receipt: `.scratch/22de-measure.txt`. The full locked regenerate/build/compare
succeeds and reports differing files (`.scratch/22de-build.txt`). Targeted byte_match and
native calling-convention tests pass. Generator SHA-256: `f5d7851fbea6668d901af2b6c995dde5e08a772dc2a9bc9604bb3b502f7b8383`.
This is a candidate body, not raw linked equality.

## G05 restore credit resource closing path (2026-11-12)

**Candidate:** GFX `6:3E6F`, complete 85-byte / 32-instruction
body. Native Hide, Enabled, Free and Close callees were inspected. Three owned pointers occupy the first twelve bytes of existing private state, at fields 180, 184, 188. The enabled receiver is the existing MAP view at 6EDC. The corrected four-byte formal represents the native object pointer.
`uv run --frozen python tools/byte_match.py --target 6:0x3e6f
--source .scratch/g05-3e6f.pas --tag g05-3e6f` measures 32/32
instruction shapes, F1 1.00, 9/85 common prefix and zero exact
occurrences. The scratch strict-byte assertion checks all bytes except native call operands and explicitly mapped absolute data displacements; adjacent Word addresses must still differ by two. Stack slots, loop branches, widths and constants remain checked. Receipt: `.scratch/3e6f-measure.txt`. The full locked regenerate/build/compare
succeeds and reports differing files (`.scratch/3e6f-build.txt`). Targeted byte_match and
native calling-convention tests pass. Generator SHA-256: `b16d9d877d37a0608899eda4c423853b08a116cf88bdf87c5aa8ccac37eb30d0`.
This is a candidate body, not raw linked equality.

## G05 restore credit close forwarding (2026-11-12)

**Candidate:** GFX `6:3C0F`, complete 18-byte / 8-instruction
body. The native 7232 pointer cell is MAP.G71F2 element 16. The unused four incoming bytes retain their cleanup. Address-of-dereference passes the existing pointer to the measured 3E6F body with the native LES push form.
`uv run --frozen python tools/byte_match.py --target 6:0x3c0f
--source .scratch/g05-3c0f.pas --tag g05-3c0f` measures 8/8
instruction shapes, F1 1.00, 5/18 common prefix and zero exact
occurrences. The scratch strict-byte assertion checks all bytes except native call operands and explicitly mapped absolute data displacements; adjacent Word addresses must still differ by two. Stack slots, loop branches, widths and constants remain checked. Receipt: `.scratch/3c0f-measure.txt`. The full locked regenerate/build/compare
succeeds and reports differing files (`.scratch/3c0f-build.txt`). Targeted byte_match and
native calling-convention tests pass. Generator SHA-256: `f0b415dd350d9a2b05ec00e784e213e99ece9111bf1fa23f50b528909024264e`.
This is a candidate body, not raw linked equality.

## G05 restore finance heading refresh (2026-11-12)

**Candidate:** GELD `14:1F3F`, complete 58-byte / 24-instruction
body. Both native GELD callees were inspected: 0CEF takes a signed byte and pointer, while 0DEA takes two signed bytes, a String and a record reference. The view at MAP.Pad734E supplies String slot fourteen, offset E00; the existing image field 180 is refreshed.
`uv run --frozen python tools/byte_match.py --target 14:0x1f3f
--source .scratch/g05-1f3f.pas --tag g05-1f3f` measures 24/24
instruction shapes, F1 1.00, 11/58 common prefix and zero exact
occurrences. The scratch strict-byte assertion checks all bytes except native call operands and explicitly mapped absolute data displacements; adjacent Word addresses must still differ by two. Stack slots, loop branches, widths and constants remain checked. Receipt: `.scratch/1f3f-measure.txt`. The full locked regenerate/build/compare
succeeds and reports differing files (`.scratch/1f3f-build.txt`). Targeted byte_match and
native calling-convention tests pass. Generator SHA-256: `548bbdb5e12d95f9805d95369b56b2a9f213838dd86176d8e1c2556c07df87d6`.
This is a candidate body, not raw linked equality.

## G05 finance shared-menu forwarder with residual (2026-11-12)

**Candidate:** GELD `14:01E8`, native 18 bytes / eight instructions. Its
callee `16:0EA8` was inspected (655 bytes, 226 instructions): the four
bytes at BP+6 are a far object pointer and its cleanup is four bytes.
The existing declaration belongs to MENU and spells the same four bytes
as two Words. This lane retains that external declaration and passes the
segment and offset of the existing pointer view at MAP.G6FB4/Pad1822.

The complete actual-source probe is 22 bytes / nine instructions, F1 0.94,
five-byte common prefix, zero exact occurrences
(`.scratch/01e8-measure.txt`). The sole extra instruction is a second
identical LES between PUSH ES and PUSH DI. The residual assertion verifies
the duplicate bytes and both pushes, then removes only that four-byte load:
all twelve remaining non-address bytes agree after excluding the direct
call address and mapped data displacement
(`.scratch/01e8-residual-check.txt`). This structured check is not byte
equality. The pointer remains unchanged between the two reads; no call
or store intervenes.

**Rejecting control and next action:** A separate one-pointer callee probe
reproduces the complete native 18-byte / eight-instruction shape at F1 1.00
(`.scratch/01e8-pointer-measure.txt`). It verifies that the cross-unit
prototype causes the extra load. A direct procedural cast expression is
rejected by Delphi 1 with Error 122
(`.scratch/01e8-cast-measure.txt`). When MENU's owner adopts the evidenced
pointer prototype, change this caller to pass the pointer directly and
remeasure it. No MENU source was changed here. The locked full build
succeeds with differing files and all 20 selected tests pass. Generator
SHA-256: `87d127f4d1f7b96b47f3748aa54ab3436f78d59bc31e0af48f3aeb9d5d4178af`.
The current body is behaviorally correct under the native callee contract,
with an explicit four-byte code-generation gap and no byte-match verdict.

## G05 restore signed information text styling (2026-11-12)

**Candidate:** GFX `6:2211`, complete 124-byte / 47-instruction
body. The single String value formal preserves the 256-byte copy frame. Its first character selects the two native style constants after the exact information image clearing call. No extra empty-string guard is introduced.
`uv run --frozen python tools/byte_match.py --target 6:0x2211
--source .scratch/g05-2211.pas --tag g05-2211` measures 47/47
instruction shapes, F1 1.00, 33/124 common prefix and zero exact
occurrences. The scratch strict-byte assertion checks all bytes except native call operands and explicitly mapped absolute data displacements; adjacent Word addresses must still differ by two. Stack slots, loop branches, widths and constants remain checked. Receipt: `.scratch/2211-measure.txt`. The full locked regenerate/build/compare
succeeds and reports differing files (`.scratch/2211-build.txt`). Targeted byte_match and
native calling-convention tests pass. Generator SHA-256: `03e22a62a1dc9130875009682ae0e94d2ae0b757b396497e8d679a17fb3e1f42`.
This is a candidate body, not raw linked equality.

## G05 restore indexed status messages (2026-11-12)

**Candidate:** GFX `6:232D`, complete 43-byte / 15-instruction
body. The native setup allocation at 734A is 1F00 bytes, exactly thirty-one 256-byte String slots. The one-based view preserves the native FF00 bias, and the native Word state update and sound call remain in order.
`uv run --frozen python tools/byte_match.py --target 6:0x232d
--source .scratch/g05-232d.pas --tag g05-232d` measures 15/15
instruction shapes, F1 1.00, 5/43 common prefix and zero exact
occurrences. The scratch strict-byte assertion checks all bytes except native call operands and explicitly mapped absolute data displacements; adjacent Word addresses must still differ by two. Stack slots, loop branches, widths and constants remain checked. Receipt: `.scratch/232d-measure.txt`. The full locked regenerate/build/compare
succeeds and reports differing files (`.scratch/232d-build.txt`). Targeted byte_match and
native calling-convention tests pass. Generator SHA-256: `04e0afeaf37b9eab5abc813cdb697b97fec672f27bcd53dd9d368c21e7cf7771`.
This is a candidate body, not raw linked equality.

## G05 restore tile status message selection (2026-11-12)

**Candidate:** GFX `6:235A`, complete 121-byte / 41-instruction
body. The unsigned tile kind selects a zero-based String table only below 127. Kind twelve leaves the message alone; kinds at or above 127 invoke message one. Native allocation bounds the 127-slot String view. Built-in concatenation preserves the inspected copy/append protocol and the space literal is checked against native CS2358.
`uv run --frozen python tools/byte_match.py --target 6:0x235a
--source .scratch/g05-235a.pas --tag g05-235a` measures 41/41
instruction shapes, F1 1.00, 14/121 common prefix and zero exact
occurrences. The strict assertion excludes only runtime call operands, explicitly mapped data addresses, and the separately content-checked Pascal literal address; all stack, branch and arithmetic bytes remain checked. Receipt: `.scratch/235a-measure.txt`. The full locked regenerate/build/compare
succeeds and reports differing files (`.scratch/235a-build.txt`). Targeted byte_match and
native calling-convention tests pass. Generator SHA-256: `38e87c613ebccc1f5e758f23d97b1dabc8e95079e4ca7e13b75b9835b1712937`.
This is a candidate body, not raw linked equality.

## G05 signed name-table storage blocker (2026-11-12)

GFX `6:0465` is a String-return function with one Byte argument, hidden
result at BP+8 and RETF 2, not the existing one-Word procedure scaffold.
The complete native body is 92 bytes / 37 instructions
(`.scratch/g05-next-native.txt`). It accepts 2..11 except 7, uses a signed
byte lookup at DS:134C for 2..10, multiplies by 26 for String[25] slots,
and uses fixed slot seven for 11. The shared pointer is at DS:65F8.
The sole callee, runtime `33:15E7`, was inspected: it copies a length-prefixed
String with an explicit maximum and ten-byte cleanup
(`.scratch/g05-string-concat-callees.txt`).

A scratch expansion of the supplied NE iterated records gives exactly
19,074 logical bytes from 11,641 encoded bytes. At DS:134F, the logical
lookup entry is 1 while the current encoded DATAVAL view is -22. This is
a rejecting control for binding the encoded table by offset
(`.scratch/g05-dgroup-rejecting-sample.json`). No raw table data or loader
change is committed. The native signed-byte type is resolved; the concrete
dependency is G04's loader correction and regenerated logical table storage.
After that integration, bind the existing DATAVAL owner and recover the
String function. Until then no behaviorally incorrect body is retained.

## G05 native calendar object constructor (2026-11-12)

**Candidate:** GFX `6:000D`, complete 222-byte / 78-instruction constructor.
The sole native caller at `6:3708` pushes near VMT address 1744 and a nil
self pointer, then stores returned AX:DX at 65D6. Iterated-data expansion
finds an eight-byte VMT header at logical DS:1744 with instance size ten
and its negative. There are no invented virtual slots: the adjacent
month-day table starts at 174C, independently referenced by the existing
`6:00EB` instruction at 010E using DS:174B plus month/year index. The
constructor helper installs the VMT at self+8. A compiler assertion verifies
that the reconstructed nonvirtual Pascal object's size is ten.

The real `TCell6G.Proc6_000D` constructor replaces the incorrect ordinary
procedure scaffold. Its eight data bytes retain Grid, B4, B5 and W6; the
compiler supplies the near VMT word. Standard Text I/O reads twelve
String[15] values from the native `Monate.txt` filename and preserves the
EOF Halt(0), unchecked I/O, 770-byte ($302) frame, 192-byte allocation and default
1/1/1996 fields. The String view at native DS:4E74 reuses the existing MAP
AuktionTxt/padding span and allocates no duplicate path storage.

**Measurement:** `.scratch/calendar-view-measure.txt` reports 77/78 shapes,
F1 0.99, eight-byte prefix and zero exact occurrences. The sole shape
difference is the filename literal's code address. The strict assertion
retains 170/222 bytes, excluding twelve direct call addresses, the mapped
path address and separately content-checked eleven-byte filename literal
address. All fields, branches, frame bytes and return cleanup remain
checked. A fresh full locked build succeeds and files differ
(`.scratch/calendar-constructor-build.txt`).

**Binding and validation:** The CLI rebind preview only recognizes C
definitions and rejected the Pascal constructor. Its public locked owner,
`rebrew.metadata.binding_history.change_source_binding`, applied the
reviewed rebind with input hashes and the preview digest
(`.scratch/calendar-binding-preview.json`,
`.scratch/calendar-binding-apply.json`). The stable name remains Proc6_000D
and the symbol is now TCell6G.Proc6_000D; native extent and binding history
are preserved. The project binder now recognizes qualified declarations;
an audit found no other existing declaration affected. The native-protocol
regression rejects the old free-procedure binding and passes the corrected
constructor; all 28 selected ABI, binding and form-source checks pass.
Generator SHA-256: `288b1d5ab5bdf22a0628d8688a9681280e444f12ca04ac2d4fa82d76518f2c87`.
No raw linked equality or function byte verdict is claimed.

## G05 restore font bitmap initialization (2026-11-13)

**Candidate:** GFX `6:2B19`, complete 101-byte / 37-instruction
body. Native code supplies the TBitmap class VMT at 28:083F and calls its inspected constructor at 28:535A. The strict checker resolves the compiled VMT relocation and verifies TBitmap plus its 22-byte instance size in both images. The LoadFromFile virtual slot 30 stays unmasked, the font.BMP literal is content-checked, and both 256-byte allocations retain their order before the native near metrics call.
`uv run --frozen python tools/byte_match.py --target 6:0x2b19
--source .scratch/g05-2b19.pas --tag g05-2b19` measures 37/37
instruction shapes, F1 1.00, 11/101 common prefix and zero exact
occurrences. The strict assertion excludes only runtime call operands, explicitly mapped data addresses, and the separately content-checked Pascal literal address; all stack, branch and arithmetic bytes remain checked. Receipt: `.scratch/2b19-measure.txt`. The full locked regenerate/build/compare
succeeds and reports differing files (`.scratch/2b19-build.txt`). Targeted byte_match and
native calling-convention tests pass. Generator SHA-256: `d0abf894ded86f5c5c7b71334193b83e92d31b833873fca5895dc517b186a9e2`.
This is a candidate body, not raw linked equality.

## G05 restore terrain grid allocations (2026-11-13)

**Candidate:** GFX `6:2C5F`, complete 140-byte / 40-instruction
body. Nine existing MAP pointer cells receive the native allocation sizes in exact order: seven F619-byte grids, then F714 and 3E04 bytes. The inspected SYSTEM heap allocator is expressed through GetMem. The private near return is preserved.
`uv run --frozen python tools/byte_match.py --target 6:0x2c5f
--source .scratch/g05-2c5f.pas --tag g05-2c5f` measures 40/40
instruction shapes, F1 1.00, 7/140 common prefix and zero exact
occurrences. The scratch strict-byte assertion checks all bytes except native call operands and explicitly mapped absolute data displacements; adjacent Word addresses must still differ by two. Stack slots, loop branches, widths and constants remain checked. Receipt: `.scratch/2c5f-measure.txt`. The full locked regenerate/build/compare
succeeds and reports differing files (`.scratch/2c5f-build.txt`). Targeted byte_match and
native calling-convention tests pass. Generator SHA-256: `93754f686b0314cf070f876f9f422708a29027b5ed3068124b8242bb8c1faaf5`.
This is a candidate body, not raw linked equality.

## G05 restore terrain grid releases (2026-11-13)

**Candidate:** GFX `6:2CEB`, complete 149-byte / 40-instruction
body. The same nine pointers and sizes are released in native order through FreeMem. Pointers retain their original post-free values; no extra nil stores or tests are added. All paired low/high data addresses and the near return remain checked.
`uv run --frozen python tools/byte_match.py --target 6:0x2ceb
--source .scratch/g05-2ceb.pas --tag g05-2ceb` measures 40/40
instruction shapes, F1 1.00, 5/149 common prefix and zero exact
occurrences. The scratch strict-byte assertion checks all bytes except native call operands and explicitly mapped absolute data displacements; adjacent Word addresses must still differ by two. Stack slots, loop branches, widths and constants remain checked. Receipt: `.scratch/2ceb-measure.txt`. The full locked regenerate/build/compare
succeeds and reports differing files (`.scratch/2ceb-build.txt`). Targeted byte_match and
native calling-convention tests pass. Generator SHA-256: `ca1931d3b0f4e9edf15323cbb8b8b99d44d2c1545769aa09211a6578e8762b8a`.
This is a candidate body, not raw linked equality.

## G05 font table text loader (2026-11-13)

GFX `6:2972` reads fontdat1.dat and fontdat2.dat through the existing
String view at MAP.G4DE2. Each file supplies 32 lines of eight fixed
five-character numbers. Standard Copy, StrToInt and Delete preserve
numeric validation, low-byte conversion, table order 65DA then 65DE,
unchecked Text I/O and EOF Halt(0). The native frame is $304 (772 bytes).
The conversion and String helpers were inspected independently.

The native discovery span is 423 bytes: 414 machine bytes / 157
instructions followed by the next initializer's nine-byte font.BMP
literal. The combined probe contains the real initializer, so this pool
is emitted naturally. `.scratch/font-tables-measure.txt` measures 157/157
shapes, F1 1.00, 17-byte prefix and zero exact occurrences. Strict
comparison retains 315/423 bytes, including that trailing pool; it excludes
24 direct call operands, two mapped table addresses, two path addresses
and two separately content-checked filename addresses. Both output
pointer cells are checked to remain distinct.

The locked full build succeeds with differing files
(`.scratch/font-tables-build.txt`). The native near-return regression now
covers all eight restored private GFX helpers, including the formatter;
this protects the actual generated calling conventions independently of
the probes. Selected byte, ABI and binding tests pass. Generator SHA-256:
`80760e3ca82fe45e02d4937da91fb0891f7e4a8d96a518e11b65a932a5d9d845`.
This is candidate agreement, not raw linked equality.

## G05 restore bitmap canvas handle caching (2026-11-13)

**Candidate:** GFX `6:1418`, complete 255-byte / 104-instruction
body. Ten bitmap references and Word handle destinations reuse existing MAP storage. The inspected stock TBitmap.Canvas and TCanvas.Handle getters preserve every native assignment in order. The native RETF and generated public declaration are independently checked.
`uv run --frozen python tools/byte_match.py --target 6:0x1418
--source .scratch/g05-1418.pas --tag g05-1418` measures 104/104
instruction shapes, F1 1.00, 5/255 common prefix and zero exact
occurrences. The strict assertion excludes only runtime call operands, explicitly mapped data addresses, and the separately content-checked Pascal literal address; all stack, branch and arithmetic bytes remain checked. Receipt: `.scratch/1418-measure.txt`. The full locked regenerate/build/compare
succeeds and reports differing files (`.scratch/1418-build.txt`). Targeted byte_match and
native calling-convention tests pass. Generator SHA-256: `2a5e9616cd460f29ebdccacb84abe3ab4de9e376a0dc55b9be84e74f3d0cd87b`.
This is a candidate body, not raw linked equality.

## G05 restore terrain height and kind predicate (2026-11-13)

**Candidate:** GFX `6:15D2`, complete 208-byte / 67-instruction
body. The signed coordinate guard and Word height getter are confirmed from their own native bodies. The source preserves the inclusive bounds, two terrain alternatives, and the 20-byte kind record field at offset ten, using existing MAP storage.
`uv run --frozen python tools/byte_match.py --target 6:0x15d2
--source .scratch/g05-15d2.pas --tag g05-15d2` measures 67/67
instruction shapes, F1 1.00, 15/208 common prefix and zero exact
occurrences. The strict assertion excludes only runtime call operands, explicitly mapped data addresses, and the separately content-checked Pascal literal address; all stack, branch and arithmetic bytes remain checked. Receipt: `.scratch/15d2-measure.txt`. The full locked regenerate/build/compare
succeeds and reports differing files (`.scratch/15d2-build.txt`). Targeted byte_match and
native calling-convention tests pass. Generator SHA-256: `60a8e2d236c73f703b95326b6e25e6b84e73a0f24c911aad7200015cda6aa53d`.
This is a candidate body, not raw linked equality.

## G05 restore finance state refresh (2026-11-13)

**Candidate:** GELD `14:2B3A`, complete 122-byte / 43-instruction
body. The native visibility setter reads field 2A; the Height setter forwards Left, Top, Width and its new argument to SetBounds. Existing record storage supplies bytes 20E and 205 and the nested count at 692 plus six. KOMPASS 7:1EE0 is confirmed as one pointer with RETF 4. All eight direct calls retain their evidenced order.
`uv run --frozen python tools/byte_match.py --target 14:0x2b3a
--source .scratch/g05-2b3a.pas --tag g05-2b3a` measures 43/43
instruction shapes, F1 1.00, 5/122 common prefix and zero exact
occurrences. The scratch strict-byte assertion checks all bytes except native call operands and explicitly mapped absolute data displacements; adjacent Word addresses must still differ by two. Stack slots, loop branches, widths and constants remain checked. Receipt: `.scratch/2b3a-measure.txt`. The full locked regenerate/build/compare
succeeds and reports differing files (`.scratch/2b3a-build.txt`). Targeted byte_match and
native calling-convention tests pass. Generator SHA-256: `d2350f4e05071afddb2c934730aabf45d5075407c9463983c46ba5e897ab5afa`.
This is a candidate body, not raw linked equality.

## G05 finance heading mouse release (2026-11-13)

Recovered the actual published `TGeldmenuform.UeberschriftImageMouseUp`
(`14:096D`), removing its unused numeric alias. The 138-byte, 48-instruction
probe `.scratch/g05-096d.pas` measures 48/48 shapes, F1 1.00, 25-byte prefix
and zero exact occurrences (`.scratch/096d-measure.txt`). The linked-method
regression checks all 112 bytes outside six direct call operands and the
mapped global address. It additionally verifies the complete 19-byte Refresh
and 34-byte Height setter bodies through actual linked relocations. The test
fails against the previous empty method and passes after recovery. The source
retains the left-button gate, selection result, conditional height restoration
and final state reset. Callees 14:1100 and 14:0294 were read directly; the
existing canonical Items view supplies field 692. Full locked build succeeds;
the NE files still differ. This is a candidate, not raw byte equality.

## G05 finance menu mouse release (2026-11-13)

Recovered published `TGeldmenuform.MenuImageMouseUp` at `14:0ADD`, removing
its unused numeric alias. The complete 153-byte / 54-instruction probe
measures 54/54 shapes, F1 1.00, 59-byte prefix and zero exact occurrences
(`.scratch/0add-measure.txt`). Addressing the embedded dispatch object through
the existing record array at 206 + 49 emits the native ADD DI; pointer
arithmetic initially emitted nine extra bytes. OPTION's existing nine-field
object supplies near VMT slot 20 and the typed four-word argument sequence.
The linked-method regression checks all 127 non-address bytes, including the
indirect slot and its receiver, and both complete stock Refresh callees.
It preserves the left-button gate, successful dispatch path, fallback item
selection and state reset. The full build succeeds; NE comparison still
reports differing files. This is a candidate, not raw byte equality.

## G05 finance heading drag (2026-11-13)

Recovered published `TGeldmenuform.UeberschriftImageMouseMove` at `14:08E0`,
removing its unused numeric alias. The complete 141-byte / 57-instruction
probe measures 57/57 shapes, F1 1.00, 32-byte prefix and zero exact occurrences
(`.scratch/08e0-measure.txt`). Signed coordinates at 206..20C retain the native
subtractions and long min/max clamps. The standard cursor query resolves to
USER ordinal 17. The linked-method test verifies all 109 non-address bytes,
the actual import ordinal and complete stock Left and Top setter bodies.
No bitmap or pointer storage was added. Full locked build and 22 selected
checks pass; the NE files still differ. This is a candidate, not raw equality.

## G05 restore pressed finance item drawing (2026-11-13)

**Candidate:** GELD `14:1178`, complete 461-byte / 181-instruction
body. Native signed index extension establishes a ShortInt followed by one record pointer, RETF 6. A canonical bitmap storage view and existing image fields supply the five source choices. Standard BitBlt preserves inclusive rectangle widths and SRCCOPY; the three String cases retain style eight. Reversed Word local declaration order preserves native stack slots. Existing callers were searched; the published down handlers are still empty and will use this typed prototype next.
`uv run --frozen python tools/byte_match.py --target 14:0x1178
--source .scratch/g05-1178.pas --tag g05-1178` measures 181/181
instruction shapes, F1 1.00, 14/461 common prefix and zero exact
occurrences. The scratch strict-byte assertion checks all bytes except native call operands and explicitly mapped absolute data displacements; adjacent Word addresses must still differ by two. Stack slots, loop branches, widths and constants remain checked. Receipt: `.scratch/1178-measure.txt`. The full locked regenerate/build/compare
succeeds and reports differing files (`.scratch/1178-build.txt`). Targeted byte_match and
native calling-convention tests pass. Generator SHA-256: `f62a0c3dc706e408778e34d97acb36f5307935b95dc88c9e622c6b014ed2e827`.
This is a candidate body, not raw linked equality.

## G05 restore terrain scaling and refresh (2026-11-13)

**Candidate:** GFX `6:185D`, complete 652-byte / 248-instruction
body. The 126-byte grid stride reuses MAP.G5524. LongInt loop counters, signed division, Manhattan distance, percentage scaling and inclusive 2..255 clamps preserve every native arithmetic byte. The inspected RTL helpers are the standard signed long multiplication and division routines; UEBERMAP 23:15C4 confirms four Words and one pointer, RETF 12. The unused LongInt local preserves the original 36-byte frame, and the far version refreshes the clipped full-coordinate rectangle.
`uv run --frozen python tools/byte_match.py --target 6:0x185d
--source .scratch/g05-185d.pas --tag g05-185d` measures 248/248
instruction shapes, F1 1.00, 70/652 common prefix and zero exact
occurrences. The strict assertion excludes only runtime call operands, explicitly mapped data addresses, and the separately content-checked Pascal literal address; all stack, branch and arithmetic bytes remain checked. Receipt: `.scratch/185d-measure.txt`. The full locked regenerate/build/compare
succeeds and reports differing files (`.scratch/185d-build.txt`). Targeted byte_match and
native calling-convention tests pass. Generator SHA-256: `26f593de48a4d280259f287f912b6ae5c82053682bc1ae4434648850395ba71b`.
This is a candidate body, not raw linked equality.

## G05 finance refresh property identity correction (2026-11-13)

The earlier `14:2B3A` candidate called `Visible := True`; this was incorrect.
The native setter at `29:1CB8` accesses byte 2A and is `Enabled`. The compiled
Visible setter accesses byte 29, so masking the call operand concealed a real
behavior difference. Corrected the source to `Enabled := True` and measured
again: 122 bytes / 43 instructions, F1 1.00, all 86 non-address caller bytes
agree (`.scratch/2b3a-measure.txt`). The strict checker now follows all three
stock control calls in the probe and checks 90 additional non-call callee
bytes: Enabled 38/42, BringToFront 18/22, Height 34/34. The previous compiled
Visible bytes are preserved in `.scratch/2b3a-property-before.txt` as the
rejecting control. The full locked build and 22 focused checks pass.
This correction supersedes the earlier visibility identity claim; it earns
no claim of raw linked equality.

## G05 restore private terrain scaling (2026-11-13)

**Candidate:** GFX `6:1AE9`, complete 551-byte / 204-instruction
body. This native near variant shares the evidenced diamond scaling, signed long multiplication/division and inclusive byte clamps of 6:185D, with no map refresh call. It uses existing grid storage and the original 36-byte frame. The source keeps RET 14 rather than a far return, now covered by the native return regression.
`uv run --frozen python tools/byte_match.py --target 6:0x1ae9
--source .scratch/g05-1ae9.pas --tag g05-1ae9` measures 204/204
instruction shapes, F1 1.00, 70/551 common prefix and zero exact
occurrences. The strict assertion excludes only runtime call operands, explicitly mapped data addresses, and the separately content-checked Pascal literal address; all stack, branch and arithmetic bytes remain checked. Receipt: `.scratch/1ae9-measure.txt`. The full locked regenerate/build/compare
succeeds and reports differing files (`.scratch/1ae9-build.txt`). Targeted byte_match and
native calling-convention tests pass. Generator SHA-256: `a9d2784a46e707d8b195c7a692ff032556bd4acedaf8bb00b65acc3def72b7c9`.
This is a candidate body, not raw linked equality.

## G05 finance heading mouse-down (2026-11-13)

Recovered published `TGeldmenuform.UeberschriftImageMouseDown` at `14:0820`,
removing its unused numeric alias. The 192-byte / 65-instruction probe measures
65/65 shapes, F1 1.00, 23-byte prefix and zero exact occurrences
(`.scratch/0820-measure.txt`). The linked-method test checks all 158 bytes
outside call operands and three mapped global displacements, including both
independent hit tests, button gate, drag-origin subtraction and double-click
flag. It verifies the USER ordinal 17 import, complete Height/Refresh callees,
and follows the real call to 14:1178 to check all 399 non-address bytes of that
now-linked drawing helper. Full locked build and 22 selected checks pass;
NE files still differ. This is a candidate, not raw byte equality.

## G05 restore finance object text dispatch (2026-11-13)

**Candidate:** GELD `14:1BA5`, complete 376-byte / 125-instruction
body. The standalone probe contains one complete exact occurrence of all 376 native bytes, including all eight indirect slot-10 calls, mode branches, flag bytes and receiver offsets. OPTION already owns the two-pointer Slot3 contract and near VMT at object offset nine. Existing finance record bytes supply every address; no class, VMT or global storage was added. Full linked equality remains unverified because this free helper can still be removed by smart linking.
`uv run --frozen python tools/byte_match.py --target 14:0x1ba5
--source .scratch/g05-1ba5.pas --tag g05-1ba5` measures 125/125
instruction shapes, F1 1.00, 376/376 common prefix and 1 exact
occurrence(s) in the isolated probe. The strict assertion checks all 376 bytes without exclusions, including every indirect call and branch. Receipt: `.scratch/1ba5-measure.txt`. The full locked regenerate/build/compare
succeeds and reports differing files (`.scratch/1ba5-build.txt`). Targeted byte_match and
native calling-convention tests pass. Generator SHA-256: `c2ed11f7bc41854d118d08c101efb18b1a1138b031b38f3eb024f1202e6777a9`.
This is a candidate body, not raw linked equality.

## G05 restore finance text and coordinate input (2026-11-13)

**Candidate:** GELD `14:2BFA`, complete 438-byte / 163-instruction
body. Native unchecked Text I/O reads one header, 25 Strings at signed indices 28..52, one final String, and 118 coordinate records with four Words. Standard ReadLn preserves the integer-reader hidden file-pointer protocol; its full 95-byte reader/scanner is separately checked. Canonical root storage and pointer fields are reused, and both filenames are checked against native literals. The sole pointer argument is now typed as a var finance record, retaining RETF 4.
`uv run --frozen python tools/byte_match.py --target 14:0x2bfa
--source .scratch/g05-2bfa.pas --tag g05-2bfa` measures 163/163
instruction shapes, F1 1.00, 17/438 common prefix and 0 exact
occurrence(s) in the isolated probe. The strict assertion checks every byte except direct call operands, the two mapped root addresses and two separately content-checked filename addresses. It also checks the 83 non-address bytes of the actual stock integer reader and scanner. Receipt: `.scratch/2bfa-measure.txt`. The full locked regenerate/build/compare
succeeds and reports differing files (`.scratch/2bfa-build.txt`). Targeted byte_match and
native calling-convention tests pass. Generator SHA-256: `feb2ce6baf8a98b722c5602261cca640994784938fd476fe34a6780dab69df12`.
This is a candidate body, not raw linked equality.

## G05 restore bitmap loading stages (2026-11-13)

**Candidate:** GFX `6:307A`, complete 1643-byte / 658-instruction
body. All 22 allocations, 22 filename literals and 21 progress updates retain native order, including the deliberate missing progress update before scronosu.BMP. Each compiled bitmap VMT is checked by class name and 22-byte instance size, all pointer high/low addresses remain paired, and every literal is content-checked. Standard TBitmap.Create also preserves all native MOV AL,1 allocation flags. The private near return is covered by the native calling-convention regression.
`uv run --frozen python tools/byte_match.py --target 6:0x307a
--source .scratch/g05-307a.pas --tag g05-307a` measures 658/658
instruction shapes, F1 1.00, 11/1643 common prefix and zero exact
occurrences. The strict assertion excludes only runtime call operands, explicitly mapped data addresses, and the separately content-checked Pascal literal address; all stack, branch and arithmetic bytes remain checked. Receipt: `.scratch/307a-measure.txt`. The full locked regenerate/build/compare
succeeds and reports differing files (`.scratch/307a-build.txt`). Targeted byte_match and
native calling-convention tests pass. Generator SHA-256: `8e45bf33e1a5b1ad06143935873a5855e64d7a1c8fe38f03ec6496b96659b09b`.
This is a candidate body, not raw linked equality.

## G05 shutdown and bitmap release order (2026-11-13)

Recovered GFX `6:3974` with the native flag clear, form hide, subsystem
shutdown order, calendar release, twenty bitmap frees and final cleanup.
Native: 398 bytes / 134 instructions. Probe: 408 bytes / 129 instructions,
shape F1 0.90, five-byte common prefix and zero exact occurrences
(`.scratch/3974-measure.txt`). Five existing external declarations take two
Words instead of one pointer: BAUFEN 3:3203, UEBERMAP 23:4B29, KOMPASS
7:2302 and HIGHSCOR 8:3DB1/315C. Their native bodies read the pointer at BP+6
and end RETF 4. Passing high/low Words preserves those argument bytes but
adds two bytes per call compared with LES/PUSH ES/PUSH DI.

The scratch assertion verifies both absolute pushes and their two-byte
address relationship before comparison-only stack-argument normalization;
all 168 remaining non-address bytes then agree. No executable is patched.
It additionally resolves all twenty frees to the exact 27-byte stock
TObject.Free body and verifies the Hide/SetVisible implementations. This is
a behaviorally correct candidate with a measured ten-byte gap, not a byte
match. Replace each pair with one pointer when its owning unit publishes
the corrected prototype. Full locked build and 22 focused checks pass;
whole NE comparison still differs.

## G05 calendar and subsystem loading stages (2026-11-13)

Recovered private GFX `6:36E5`: native cursor -13, mode 22, data setup,
calendar construction, nineteen progress updates with subsystem calls,
and cursor reset. Native: 446 bytes / 159 instructions. The actual probe is
458 bytes / 153 instructions, shape F1 0.90, seven-byte prefix and zero exact
occurrences (`.scratch/36e5-measure.txt`). Six existing external declarations
encode pointers as two Words: BAUFEN 3:2FA2, KOMPASS 7:1F69/2C04, GELD
14:2E6C and HIGHSCOR 8:3D02/3183. Their own native bodies confirm BP+6
pointer reads and RETF 4. Actual argument Words and their adjacent addresses
are checked; each alternative adds two bytes. After comparison-only stack
normalization, all 214 non-address bytes agree. This is a measured twelve-byte
gap, not a byte match. No image is patched.

The actual constructor call uses the canonical ten-byte TCell6G object;
the probe VMT header independently contains size 10 and negative size -10.
The native near return is now included in the calling-convention regression.
Full locked build and focused checks pass; whole NE comparison still differs.
Replace pair arguments with one pointer as owning units correct their public
prototypes.

## G05 finance menu mouse-down and mode literal (2026-11-13)

Recovered published `TGeldmenuform.MenuImageMouseDown`, removing its unused
numeric alias. Native/probe: 222 bytes, 80/80 instruction shapes, F1 1.00,
60-byte prefix and zero exact occurrences (`.scratch/09f7-measure.txt`).
Strict comparison verifies 186 non-address bytes, including slot 1C, all
receiver offsets and the signed byte loop. The actual linked-method test
checks the same bytes and the compiled six-byte mode literal.

Expanded native DGROUP 323E..3243 is `00 01 02 03 04 05`. Its biased operand
3235 is the array base minus lower bound nine, not another allocation.
Cross-reference scanning found only the two reads in this method; candidate
immediates in segments 6, 9 and 27 are code selectors or CS references.
Restored the literal in its owning handler, independently of the incorrect
encoded DATAVAL view. Registered its six-byte literal ownership through
`rebrew data set`, reviewed preview and guarded apply. No data placement or
byte verdict was assigned. Loader regeneration must retain this owner rather
than allocate a second copy of the same native literal. Full locked build and
22 focused checks pass; whole NE comparison still differs.

## G05 restore finance keyboard handling (2026-11-13)

**Candidate:** GELD `14:39BF`, complete 360-byte / 135-instruction
body. Published FormKeyDown retains the Shift and Alt tests, eight mode changes and the forwarded key reference. Its two six-byte cycle literals are owned in GELD and registered separately from placement; all 304 non-call and non-address bytes and both complete literals agree.
`uv run --frozen python tools/byte_match.py --target 14:0x39bf
--source .scratch/g05-39bf.pas --tag g05-39bf2` measures 135/135
instruction shapes, F1 1.00, 40/360 common prefix and 0 exact
occurrence(s) in the isolated probe. The scratch strict-byte assertion checks all bytes except native call operands and explicitly mapped absolute data displacements; adjacent Word addresses must still differ by two. Stack slots, loop branches, widths and constants remain checked. Receipt: `.scratch/39bf2-measure.txt`. The full locked regenerate/build/compare
succeeds and reports differing files (`.scratch/39bf-build.txt`). Targeted byte_match and
native calling-convention tests pass. Generator SHA-256: `066226b1056794dd62c188cdcc3ddf184be5aa384792f33aed1eae0b821c30f3`.
This is a candidate body, not raw linked equality.

## G05 restore finance selection painting (2026-11-13)

**Candidate:** GELD `14:1F79`, complete 366-byte / 130-instruction
body. A typed reference preserves the native four-byte formal and avoids the redundant LES produced by the pointer scaffold. Both existing callers retain the same reference ABI. The 6-byte SelectedItem14 literal maps modes to items 9..14. Inclusive BitBlt extents, bitmap and image Canvas.Handle getters, slot 14 callback and direct virtual Repaint remain in native order. The linked regression follows published FormKeyDown through SetMode to this body and checks 336/366 bytes plus all six literal bytes.
`uv run --frozen python tools/byte_match.py --target 14:0x1f79
--source .scratch/g05-1f79.pas --tag g05-1f79c` measures 130/130
instruction shapes, F1 1.00, 12/366 common prefix and 0 exact
occurrence(s) in the isolated probe. The scratch strict-byte assertion checks all bytes except native call operands and explicitly mapped absolute data displacements; adjacent Word addresses must still differ by two. Stack slots, loop branches, widths and constants remain checked. Receipt: `.scratch/1f79c-measure.txt`. The full locked regenerate/build/compare
succeeds and reports differing files (`.scratch/1f79-build.txt`). Targeted byte_match and
native calling-convention tests pass. Generator SHA-256: `4efd8d3e2791ecea6658a0ed9f9da162342fd4d896b81bdac412866a4b28de94`.
This is a candidate body, not raw linked equality.

## G05 credit bitmap and native button setup (2026-11-13)

**Candidate:** GFX `6:3C42`, native 557 bytes / 214 instructions, candidate
579 bytes / 221 instructions. The corrected Pointer formal has the native
four-byte Self and RETF 4. Three standard TBitmap constructors preserve AL=1;
three file loads use the native credits.bmp, stkn.bmp and stknpr.bmp strings.
Image/form dimensions, centered coordinates, Canvas.Draw, slot 0C binding,
parent Enabled=False and Show follow the disassembly. The complete 144-byte
SEG24 `24:083B` constructor was read: String source at BP16, two pointer
references at BP1E/1A, DI=9 old-object initialization and RETF 1C prove the
existing fourteen-Word physical interface. Its prototype remains untouched.

Expanded logical DGROUP and its relocation chains establish the 36-byte
button VMT at DS3D5C: header 278,-278,0; slots GFX3C0F, SEG24 00BA/00E4,
DATEN1432, SEG24 011D, DATEN14C1/14F7. The function-local typed VMT owns this
native literal, registered through `rebrew data set`; it must not acquire a
second owner when shared object types or DATAVAL are regenerated.

**Measurement:** `.scratch/3c42-measure.txt` reports shape F1 0.93, 11-byte
common prefix, no exact occurrence. `.scratch/check-credit-setup.py` checks
all 28 constructor argument words symbolically against both native call
frames, all three filename contents, the 36-byte VMT layout and seven far
procedure entries. Outside the constructor preparations, direct calls and
mapped data operands, 343/557 bytes agree after comparison-only removal of
two redundant Self reloads. Four duplicated address loads in the first
constructor add 13 bytes, one in the second adds three, and Canvas.Draw and
slot binding add three each: the retained code gap is 22 bytes. The empty
caption has the same zero length but is emitted as a DS Byte literal rather
than native CS3C41. No image bytes were patched and neither normalization
nor equivalent argument values earn a byte verdict. The shortcut is marked
in source; typed shared constructors can replace the explicit ABI later.

The locked regenerate/build/NE comparison succeeds with differing files
(`.scratch/3c42-build.txt`); 23 focused tests pass (`.scratch/3c42-tests.txt`).
The earlier unresolved constructor edge is superseded by the logical
relocation proof and the callee's own body. This is a behaviorally faithful
candidate with explicit code/data placement gaps, not raw linked equality.

## G05 restore signed name string lookup (2026-11-13)

**Candidate:** GFX `6:0465`, complete 92-byte / 37-instruction
body. The former procedure scaffold is a String function with one Byte at BP6, hidden result at BP8 and RETF2; no active Pascal callers require adjustment. The signed twelve-byte NameMap6 is a public canonical literal. Expanded data and the complete DATEN2:2493 reader prove both users, not the stale encoded DATAVAL.Pair134A view. Native TDUMMYFO7:1F69 allocates 0x11E bytes into DS65F8 at22C7, bounding eleven 26-byte String25 slots; this function uses slots0..7. Invalid inputs retain the native unassigned result. The exact map bytes and all78 non-call/non-address bytes agree. This supersedes the earlier name-table storage blocker; DATEN can bind this owner after its integration.
`uv run --frozen python tools/byte_match.py --target 6:0x0465
--source .scratch/g05-0465.pas --tag g05-0465b` measures 37/37
instruction shapes, F1 1.00, 36/92 common prefix and zero exact
occurrences. The strict assertion excludes only runtime call operands, explicitly mapped data addresses, and the separately content-checked Pascal literal address; all stack, branch and arithmetic bytes remain checked. Receipt: `.scratch/0465b-measure.txt`. The full locked regenerate/build/compare
succeeds and reports differing files (`.scratch/0465-build.txt`). Targeted byte_match and
native calling-convention tests pass. Generator SHA-256: `f1375c33046bceb09d9c1d5404d2184dae5812cf4054caeb017b56ae3023d382`.
This is a candidate body, not raw linked equality.

## G05 restore event site coordinate check (2026-11-13)

**Candidate:** EREIGN `18:2C1F`, complete 198-byte / 63-instruction
body. The private near Boolean formal and twelve-byte frame preserve the native slot pointer cache and one-byte result. Twelve complete eighteen-byte site rows are public canonical EREIGN data, not a second mutable table. The test deliberately retains native asymmetry: first X and Y must both match, but either alternate coordinate can match independently. Word fields preserve native wrapping ADD instead of D1 widening mixed signed Word arithmetic. The expanded216-byte literal, all four field offsets and all180 non-call/non-address bytes agree; callee own bytes were inspected before binding tile reader0:3DC9 and coordinate anchor6:154C. This supersedes the earlier event-site storage blocker. ANIM can reference this canonical owner at integration.
`uv run --frozen python tools/byte_match.py --target 18:0x2c1f
--source .scratch/g05-2c1f.pas --tag g05-2c1fb` measures 63/63
instruction shapes, F1 1.00, 10/198 common prefix and zero exact
occurrences. The strict assertion excludes only runtime call operands, explicitly mapped data addresses, and the separately content-checked Pascal literal address; all stack, branch and arithmetic bytes remain checked. Receipt: `.scratch/2c1fb-measure.txt`. The full locked regenerate/build/compare
succeeds and reports differing files (`.scratch/2c1f-build.txt`). Targeted byte_match and
native calling-convention tests pass. Generator SHA-256: `ca77a7a01114d2b5b5379fbff3beb9b2804c2a74500ae5fbd1ca89043ffb9925`.
This is a candidate body, not raw linked equality.

## G05 restore event spawn selection (2026-11-13)

**Candidate:** EREIGN `18:1A25`, complete 2358-byte / 820-instruction
body. A packed coordinate LongInt replaces the two-Word scaffold, with no active callers to adjust. Native AX/DX copying, eighteen-byte frame and reserved slots are preserved. Case and Random call order are unchanged, including Random2 equals1 selecting kind44 and its else45. Alternate coordinates are used for the occupancy check while the original point reaches actor creation, as native code requires. Four complete orientation rows are canonical public EREIGN data. The orientation byte uses existing DataVal.PredPair[0], whose logical and encoded first bytes are both0; no inference relies on its incorrect encoded second byte. The strict receipt checks all1840 non-call/non-address bytes, all48 table bytes, all6 jump-table destinations and27/29 stock Random wrapper bytes. Complete tile/layer/occupancy callee bodies and actor-creation argument frame/RETF6 were inspected before binding.
`uv run --frozen python tools/byte_match.py --target 18:0x1a25
--source .scratch/g05-1a25.pas --tag g05-1a25b` measures 820/820
instruction shapes, F1 1.00, 23/2358 common prefix and zero exact
occurrences. The strict assertion excludes only runtime call operands, explicitly mapped data addresses, and the separately content-checked Pascal literal address; all stack, branch and arithmetic bytes remain checked. Receipt: `.scratch/1a25b-measure.txt`. The full locked regenerate/build/compare
succeeds and reports differing files (`.scratch/1a25-build2.txt`). Targeted byte_match and
native calling-convention tests pass. Generator SHA-256: `5437d4ae2a6928a5453c10131adffb77344196658f87ac50b271d824952857ef`.
This is a candidate body, not raw linked equality.

## G05 text renderer stock bindings (2026-11-13)

**Candidate:** GFX `6:23D3`, native1413 bytes/463 instructions, rebuilt probe
1412 bytes/463 instructions. The six empty stand-ins used by the existing
body are removed. Native call chains resolve `6:23FD` to stock TImage.Canvas
`27:0E60`, `6:2417` to TBitmap.Canvas `28:56AC`, both handle calls to
TCanvas.Handle `28:1F2E`, and the final call to TControl.Refresh `29:22C6`.
The full247-byte TImage getter was inspected, including its lazy bitmap
creation and Pointer result. These SDK entries are library bodies, not
independent game procedures at the misleading GFX placeholder offsets.

Both raster call operand chains (`6:28B0` and `6:28EA`) terminate at NE
import GDI ordinal34, BitBlt. Their final words0088/00C6 and0066/0046 are
native SRCAND and SRCINVERT LongInts. Direct WinProcs.BitBlt calls preserve
all ten physical argument words. Typed SDK calls replace the empty canvas,
handle and Refresh wrappers without adding forwarding bodies.

**Measurement:** `.scratch/23d3-measure.txt` reports463/463 instruction
shapes, F1 1.00,35-byte common prefix and zero exact occurrences. The strict
`.scratch/check-text-sdk.py` assertion checks1208 non-branch/non-call/non-data
operand bytes, all64 branch destinations, consistent mappings for four DS
addresses, actual stock getter field accesses/result tails,41/45 handle
bytes and the full19-byte Refresh body. Both compiled raster calls resolve
to GDI34. One original near JMP is a short JMP in the candidate; every
branch still reaches the corresponding instruction. This preserves the
previously measured one-byte code-size gap. No branch-normalized result is
reported as byte equality. The full locked build/NE comparison succeeds
with differing images (`.scratch/23d3-build2.txt`);26 focused tests pass
(`.scratch/23d3-tests.txt`). No SDK stand-in remains in this caller.

## G05 external declaration and storage dependencies (2026-11-13)

**Scope and disposition:** The remaining12 G05 native bodies are left empty
because their required shared declarations/storage live outside the three
assigned units. GFX6:11A0 remains unchanged under G04's explicit ownership.
No function-pointer bridge, private copy of a mutable cell, invented callee
or synthetic startup root is retained to bypass that ownership. All12
remaining entries are listed in the refreshed table above. Reference hash
and compiler pin remain those recorded in the initial G05 audit.

**Formatter dependency:** Native6:11A0 has one LongInt argument, hidden
String result at BP+A and RETF4 (`.scratch/g05-11a0-native.txt`). The current
branch exports a two-Word procedure. GELD01FC/04D3/16B7/1D1F/270F push a
result buffer followed by DX:AX at the exact sites listed above
(`.scratch/g05-formatter-call-sites.txt`). These callers need the already
assigned G04 function declaration; editing it here would conflict with
explicit ownership. Their dependency is a resolved String ABI, not a
request for further unknown callee evidence.

**Numeric return declarations:** The complete38-byte SEG15 functions057A
and014C read their Byte argument at BP6, scale it by four and return a
LongInt from DS6F4C/6F8C in DX:AX, with RETF2. ABRECHNE1:0C6E's complete
162-byte body likewise returns its computed LongInt via BP-4/-2 in AX/DX,
RETF2. All three currently export procedures. GELD210A uses these results
at2138/22EC/248F; GELD2E6C uses057A at31A7 and immediately pushes DX:AX.
Receipts: `.scratch/g05-15-057a-native.txt`,
`.scratch/g05-15-014c-native.txt`, `.scratch/g05-1-0c6e-native.txt`, and the
full442-instruction210A dump. Correct prototypes are Byte-to-LongInt
functions; their owners must export them before these callers compile.

**Mutable String bank:** Expanded data establishes GELD28D3's six-byte
mode lookup at DS328E as29,30,31,32,33,34. Its bank at DS737A is not an
immutable literal. The complete DATWIN4:3EA6 allocator pushes043D, calls
the allocator and stores AX/DX at737A/737C. The complete226-byte near
DATWIN4:3DC4 loader reads slots0..34 with31-byte stride and maximum30
characters. Thus the exact allocation is35 String[30] slots (1085 bytes),
reached through one shared four-byte pointer. DATWIN and HIGHSCOR also read
that cell. Current DATWIN exports no canonical storage view of737A;
creating another pointer in GELD would fail to receive its allocator's
writes. The required owner/export belongs in DATWIN, outside this lane.
Receipts: `.scratch/g05-4-3ea6-native.txt`,
`.scratch/g05-4-3dc4-native.txt`, `.scratch/g05-menu-label-xrefs.txt`.
The only direct GELD callee0DEA already has its typed String/var-record ABI.

**Event dependencies:** Full native bodies were inspected for MENU16:2831
(423 bytes), DARSTELL10:245B (498 bytes), OBJEKT19:00EF (209 bytes), and
ANIM17:5386 (920 bytes). The first two finish by loading Boolean AL from
BP-1 and RETF4; EREIGN0014 and2373 immediately branch on AL. OBJEKT00EF
returns a selected packed two-coordinate value in AX:DX and RETF4;
EREIGN2CE5 copies both registers immediately at3203,355E,3972,3C21,4C78
and4D6D. Its needed scalar return has four bytes, with two16-bit coordinate
arguments. ANIM5386 reads direction Word at BP8 and slot Word at BP6,
loads Boolean AL from BP-1 and RETF4; EREIGN5293 immediately tests AL at
all12 call sites. The current exports are procedures in each case.
Receipts: `.scratch/g05-16-2831-native.txt`,
`.scratch/g05-10-245b-native.txt`, `.scratch/g05-19-00ef-native.txt`,
`.scratch/g05-17-5386-native.txt`, and the exact native argument/result
windows in `.scratch/g05-blocker-call-windows.txt`. These four owner
prototype changes are necessary before the caller bodies can be retained.

**Final validation:** The current full `make check` runs140 tests in23s,
with one skip and eight failure records (`.scratch/g05-final-check.txt`).
Seven native failure records have exactly the same test/subtest identities
as the independently reproduced baseline (`.scratch/baseline-native-tests.txt`);
the eighth is expected generated STATUS freshness because those files are
restored before commits as instructed. Ruff passes. Metadata1304-function
freshness,23 form layouts and all27 Markdown pages pass their separate
checks after the test runner stops. All26 focused byte/ABI tests pass.
The final locked build emits `bin/main/HOLIDAY.EXE`; NE comparison still
reports differing files. No whole-image or raw linked byte match is claimed.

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
## G05 restore scaled currency string formatting (2026-11-13)

**Candidate:** GFX `6:11A0`, complete 570-byte / 205-instruction
body. Ownership was transferred to G05 after the three authorized G04 commits. The exact inherited declaration is preserved. The function records a one-character sign, takes Abs with native LongInt wrapping, and splits the scaled product into quotient and two decimal digits when direct multiplication would overflow. Native expression evaluation order is retained; no saturation or new edge-case handling is introduced. Complete native32:0764 proves the actual IntToStr callee identity, not the misleading6:0764 immediate-only spelling. All205 instructions and414/570 non-call/non-address bytes agree, including the1030-byte frame. Sign/zero literals, the7346/7348 rate pair and43/49 stock IntToStr bytes are independently checked. Direct0FDD calls use the already verified String-result and builtin Insert implementation. Logical loader and call-map tests pass after conflict resolution; documentation conflicts retain both findings, and the GFX declaration conflict is regenerated from G04 exact prototype.
`uv run --frozen python tools/byte_match.py --target 6:0x11a0
--source .scratch/g05-11a0.pas --tag g05-11a0b` measures 205/205
instruction shapes, F1 1.00, 19/570 common prefix and zero exact
occurrences. The strict assertion excludes only runtime call operands, explicitly mapped data addresses, and the separately content-checked Pascal literal address; all stack, branch and arithmetic bytes remain checked. Receipt: `.scratch/11a0b-measure.txt`. The full locked regenerate/build/compare
succeeds and reports differing files (`.scratch/11a0-build.txt`). Targeted byte_match and
native calling-convention tests pass. Generator SHA-256: `6372e7200b1b2113477aa3b8ec5dc4ece8473c4f357dc9c3fe65357ebbddc4b1`.
This is a candidate body, not raw linked equality.

## G05 price caption callback and current ABI view (2026-11-13)

**Candidate:** GELD14:01FC, native152 bytes/50 instructions, candidate165
bytes/55 instructions. The Pointer formal retains the native RETF4. The
callback copies mode Byte+10F to the existing logical DS72 byte view,
formats ABRECHNE1:062C's LongInt result, appends the exact native underscore
literal and label at caption-bank+500, stores at form+58E, draws bitmap213,
then paints the caption object at583. The packed caption extent10F ends
exactly at692; its text starts at+0B.

The complete52-byte ABRECHNE062C body returns DX:AX and RETF0. The owning
lane's current declaration is still a procedure. With coordinator approval
to adapt callers, a four-byte compiler literal overlays its named code
pointer with a far no-argument LongInt function view. This leaves the owner
untouched and adds no forwarding procedure. The literal has no invented
native DS address or data verdict; it replaces an immediate code address
with a typed indirect reference. The shortcut is marked for removal after
the owner exports the intended function.

Logical VMT1492 has size271 and slots14 -> DATEN2:152D,18 -> SEG24:011D.
Both native callees were read completely (69 and100 bytes): RETF8 for image
plus receiver, RETFC for image/bitmap-reference/receiver. The first call
uses a packed VMT view and an explicit DS conversion of the receiver's
near VMT word at58C; the second uses the existing slot4 contract. The two
native slots are18 and14, confirmed directly from instruction bytes.
No new object type, fake method body or private VMT is installed.

**Measurement:** `.scratch/01fc-measure.txt` reports shape F1 0.90,13-byte
prefix and zero exact occurrences. The return view shortens one call by
one byte; the explicit VMT conversion adds14, for a retained13-byte gap.
`.scratch/check-price-caption.py` separately checks both ABI adaptations,
then compares106/152 actual bytes outside those adaptations, direct call
operands, three mapped globals and the content-checked underscore address.
The frame remains100 and RETF4 is unchanged. No substituted comparison
bytes count as byte agreement. The locked full build succeeds and NE files
differ (`.scratch/01fc-build2.txt`); all35 focused tests pass
(`.scratch/01fc-tests2.txt`). This supersedes the earlier formatter/prototype
parking decision for this caller; it is a candidate, not raw linked equality.

### Intended shared declarations after owner integration

The coordinator directed G05 to leave the owners unchanged and adapt callers
to their current physical Word ABI. Complete native return-frame evidence
supports these final declarations, recorded in the reviewable local patch
`.scratch/g05-shared-declarations.json` (not applied):

- `function Proc1_062C: LongInt;`
- `function Proc1_05D9(A0: Byte): LongInt;`
- `function Proc1_0C6E(A0: Byte): LongInt;`
- `function Proc15_057A(A0: Byte): LongInt;`
- `function Proc15_014C(A0: Byte): LongInt;`
- `function Proc16_2831(A0, A1: Integer): Boolean;`
- `function Proc10_245B(A0, A1: Integer): Boolean;`
- `function Proc19_00EF(A0, A1: Integer): LongInt;`
- `function Proc17_5386(A0, A1: Word): Boolean;`
- `function Proc20_0EC8(A0, A1: Word; A2: Byte): Boolean;`

Earlier dependency receipts cover seven; the added ABRECHNE062C/05D9 and
SOUND0EC8 receipts are `.scratch/g05-1-062c-native.txt` (52 bytes),
`.scratch/g05-1-05d9-native.txt` (83), and `.scratch/g05-20-0ec8-native.txt`
(164). SOUND returns AL from BP-1 with RETF6 and reads its final argument
as a Byte;05D9 reads Byte BP6 and returns DX:AX with RETF2. The OBJEKT
LongInt is a packed pair of16-bit coordinates, not an invented arithmetic
meaning. The DS737A cell's final single owner is G03's `DATWIN.P737A`, per
the coordinator; its35 String[30] allocation proof remains recorded above.

## G05 finance summary painting and bounded name banks (2026-11-13)

**Candidate:** GELD14:270F, native440 bytes/168 instructions, candidate439
bytes/168 instructions. Mode0 paints company/tax labels and entries108..110;
mode1 paints entries82..110. Nonnegative LongInts use style4 and negative
values style7. ShortInt indexing preserves CBW and the source lower bound82
explains the native +49/+4B field displacements. The existing LongInt String
formatter is called directly. The native suffix is a space at CS270D,
not the underscore used by01FC.

Complete DATEN2:064A (283 bytes) allocatesA8 at DS64B0 and7E at64B4.
Complete DATEN2:0414 (566 bytes) reads company indices0..7 and tax indices0..5,
with21-byte stride and maximum20 characters. Thus the complete banks are
eight and six String[20] rows, respectively. TNameBanks14 is a96-byte
zero-storage view of existing MAP.Pad645A: pointers at offsets86 and90.
TTaxModeData14 is a128-byte zero-storage view of logical
DataVal.PadData1200_00CA; its Current field at+106 is native DS1334. The
mutable cell is shared with04D3, never copied into a private initialized
constant. Compile-time assertions check all four extents. Managed data
records classify the two backing spans and three interior views separately;
no storage or data byte verdict is invented.

The native ABRECHNE05D9 return is consumed through a four-byte compiler
literal overlay of its existing named procedure address and a Word-to-LongInt
function view. This respects the current Word argument declaration without
editing the owning unit. Its exact native Byte-to-LongInt declaration and
83-byte return-body evidence are recorded above for integration. The code
literal is support for this temporary ABI view, not a native global.

**Measurement:** `.scratch/270fb-measure.txt` reports F1 0.99,167/168
instruction shapes agreeing (the remaining call changes from immediate to
indirect),17-byte common prefix and zero exact occurrences. The only code
size change is that call, one byte shorter. The strict
`.scratch/check-finance-summary.py` check verifies the real code-pointer
relocation, unchanged frame102/RETF4, all branch destinations and every
remaining non-call/non-address byte, including stride, bounds and signed
comparisons. No normalized/substituted call counts as byte agreement.
The locked full build succeeds with differing NE files
(`.scratch/270f-build2.txt`);35 focused tests pass
(`.scratch/270f-tests.txt`). The native bank allocation/loader receipts are
`.scratch/g05-2-064a-native.txt` and `.scratch/g05-2-0414-native.txt`.
This is a caller candidate with a one-byte ABI-view gap, not raw equality.

## G05 finance caption redraw sequence (2026-11-13)

**Candidate:** GELD14:1D1F, native460 bytes/149 instructions, candidate511
bytes/169 instructions. Mode0 handles objects697,365,474 and583 in native
order: if flag+8 is zero call slot0C, then draw the213 bitmap through slot18
and paint through slot14. Before the last object it formats the existing
ABRECHNE062C value, appends the native underscore plus caption-bank label5,
and stores String+58E. No additional reset, flag update or mode behavior is
introduced. The record is explicitly a minimum6A2-byte field view, not a
new form allocation; its eleven-byte headers preserve flag8/VMT9 and the
583 caption has its full10F-byte extent.

The native initializer2E6C supplies VMT1492 for365/474/583 (size271), and
VMT326E for697 (size280). Logical relocation chains prove slot0C is
SEG24:00BA and slot18 is SEG24:011D for both types; slot14 is DATEN152D or
16B5. The complete42/100/69/96-byte callees were inspected. Slot0C and14
consume image plus receiver (RETF8); slot18 consumes image, bitmap reference
and receiver (RETFC). The current caller uses the existing slot2/slot4
contracts and explicit DS views for slot18, without inventing a replacement
method or VMT. The zero-argument LongInt return view remains named to the
actual ABRECHNE entry and leaves its owner's declaration untouched.

**Measurement:** `.scratch/1d1f-measure.txt` reports F1 0.88,149 versus169
instructions,17-byte common prefix and no exact occurrence. Four explicit
near-VMT-to-DS conversions add13 bytes each; the return-view call removes
one, for a retained51-byte gap. `.scratch/check-finance-caption-paint.py`
checks394/460 actual bytes outside these separately verified adaptations,
branch operands, direct-call operands and mapped/literal addresses. All six
branch destinations agree, every unchanged indirect slot is checked, and
the frame100/RETF4 remain native. Adapted instruction bytes are excluded
from that byte count. The locked full build succeeds with differing files
(`.scratch/1d1f-build.txt`), and35 focused tests pass
(`.scratch/1d1f-tests.txt`). This is a behaviorally faithful current-ABI
candidate; the conversion gap can shrink when the owning lane's complete
old-object declarations integrate. It is not a raw linked byte match.

## G05 finance label redraw by mode (2026-11-13)

GELD14:28D3 now redraws the native label ranges for modes0 and1 and the
single indexed heading for modes2..5. Native and candidate are485 bytes and
189 instructions; `.scratch/28d3d-measure.txt` reports189/189 shapes, F1 1.00,
27-byte prefix and no exact occurrence. The strict probe checks439/485 actual
bytes outside direct-call and mapped-address operands, all six jump-table
destinations, and the complete512 logical bytes backing DataVal.Data3200.
Its six signed indices at DS328E are29..34, with a zero-storage typed view;
managed metadata separates that alias from the existing layout span.
Explicit ShortInt case selection and six individual labels preserve native
CBW and jump-table selection. Frame2 and RETF4 are unchanged.

The35-row String[30] bank is native DS737A. Pending G03 integration, the
caller uses a zero-storage12-byte tail view based at MAP.G7372, with the
pointer at+8. This expresses the native cell relationship without allocating
a private shadow pointer, but the current linked backing extent beyond the
four-byte G7372 owner is not proven. Replace that field with
`PShortLabels14(DATWIN.P737A)` when the single-owner export integrates.
This provisional source binding is not a verified data provider or raw-link
match. The full build succeeds (`.scratch/28d3-build.txt`), and35 focused
checks pass (`.scratch/28d3-tests.txt`).

## G05 published finance image release (2026-11-13)

Recovered the actual published `TGeldmenuform.BildimageMouseUp` at14:04D3
and removed its unused eight-Word numeric alias. The method's native stack
slots prove Sender, Button, Shift, X, Y and Self with RETF10. Six pressed-item
paths clear the item, test release coordinates, perform the native transfer
or selector action, then refresh and sound even when the hit test fails.
Only left-button handling clears205. Full85/107-byte SEG15:05C6/061B bodies
prove the two three-Word transfer calls and RETF6. The amount at64CA/CC is
a zero-storage field view of MAP.Pad64C2+8, preserving its24-byte backing.

Tax-cycle tables3294/329A are live views of logical DataVal.Data3200,
not copied mutable state. Their complete native values are5,1,1,2,3,4 and
0,2,3,4,5,0; the unusual entries are intentional evidence. Existing typed
company/tax banks and the1334 cell are reused. The temporary ABRECHNE05D9
return view follows the previously recorded ownership decision.

Native845 bytes/315 instructions versus candidate843/315; shape F1 0.99,
313 agreeing shapes,11-byte prefix, no exact occurrence. The strict probe
`.scratch/check-finance-release.py` checks552 actual bytes, all23 branch
destinations, both return-view pointer relocations and all12 table bytes;
frame100 and RETF10 agree. The only code-size gap is two indirect return
calls, one byte shorter each. Full build and35 focused tests pass
(`.scratch/04d3-build2.txt`, `.scratch/04d3-tests.txt`). This is a measured
current-ABI candidate, not raw linked equality.

## G05 published finance image press (2026-11-13)

The earlier14:0300 numeric candidate had generic Pointer formals and empty
Far helpers while `TGeldmenuform.BildimageMouseDown` remained empty. The
published method now owns the native body; the numeric alias and its unused
root call are removed. Complete SEG24:0797 bytes prove X/Y Words, image
pointer and untyped receiver reference, AL result and RETFC. The existing
named export supplies exactly that contract. Its receiver is697; ordinary
item hits use0294, pressed drawing1178, stock Refresh and SOUND30B6.
Native mode dispatch is preserved as a case to retain the AL compare.

Native and isolated candidate are465 bytes/165 instructions; all165 shapes
agree, F1 1.00,38-byte prefix and no exact occurrence
(`.scratch/0300-measure.txt`). The linked published-method regression checks
all361 non-call bytes and resolved stock Refresh bodies. Full build and35
focused checks pass (`.scratch/0300-build.txt`, `.scratch/0300-tests.txt`).
No raw linked equality is claimed; callees owned by other lanes may still
have unfinished bodies.

## G05 calendar lookback hidden result repair (2026-11-13)

GFX6:0263's existing explicit-destination procedure popped12 bytes, while
the native140-byte body reads its hidden String buffer at BP+E and returns
RETF8. GELD16B7 supplies that buffer before Limit120 and Self, then directly
concatenates the result. A caller search finds no other reconstructed
source calls. The declaration is now `function Proc6_0263(Limit: LongInt;
var Obj: TCell6): String`; builtin assignment replaces the empty Far15E7
copy helper. The twelve String[15] rows reuse the already evidenced calendar
allocation. The fallback points at row1, matching the native base address.

Native and candidate140 bytes/55 instructions;55 shapes agree, F1 1.00,
69-byte prefix, zero exact occurrences. Complete strict comparison checks
128/140 bytes excluding the three resolved compiler-helper call operands
(`.scratch/0263-measure.txt`). Full build and35 focused checks pass
(`.scratch/0263-build.txt`, `.scratch/0263-tests.txt`). The corrected hidden
result and RETF8 remove a real caller stack mismatch; no raw-link match is
claimed.

## G05 finance history graph and complete heap layout (2026-11-13)

GELD14:16B7 now draws modes2..5 using four F0A-byte history blocks. Each
contains120 rows of eight LongInts, Max/Min atF00/F04 and Count/First atF08/F09.
Initializer14:2E6C explicitly allocates3C28 bytes into24B, exactly four blocks;
size assertions guard both extents. Mode indexing uses the signed2..5 lower
bound, retaining the native E1EC address adjustment without new storage.
The12-byte color view aliases DataVal.Pair0070 with lower bound minus3,
so series1..8 reads the native74..7B cells without extra arithmetic. The
live company-count byte1479 is8 in the complete logical image.

Five Doubles, three LongInt counters and the compiler's with-pointer preserve
the238-byte frame. The source retains halved signed extrema, zero-span
handling, two divisions by2.0, Round, descending series and ascending sample
loops. Calendar lookback uses the separately corrected hidden-result export;
all other calendar/string routines keep existing verified signatures. The
native CS constants are Single0.0 and2.0, space and underscore suffixes.

Native and candidate1262 bytes/471 instructions;471 shapes agree, F1 1.00,
69-byte prefix and no exact occurrence (`.scratch/16b7e-measure.txt`).
`.scratch/check-finance-graph.py` checks1048 actual bytes outside direct
calls and mapped addresses, including every floating instruction, branch
operand, frame and RETF4; both floating literals and both String suffixes
are independently compared. Full build and35 focused tests pass
(`.scratch/16b7-build3.txt`, `.scratch/16b7-tests.txt`). This is a complete
operand-separated candidate, not a raw linked match.

## G05 four finance history ring updates (2026-11-13)

GELD14:210A now updates all four existingF0A-byte blocks in the3C28 heap
allocation. Count saturates at120 and First rotates modulo120. The first
series records SEG15:0191 minus057A, as proven by the native pushed operands
and SUB/SBB, rather than reversing that subtraction. The second consumes
ABRECHNE0C6E, the third SEG15:014C with even upward maxima, and the fourth
reads the eight byte counters at player+30..37. That last record is explicitly
a minimum56-byte view, not a new allocation or a claim about the player's
complete size. Symmetric extrema and signed LongInt negation stay native.
Complete SEG15:0191 bytes prove its Byte-to-LongInt result and RETF2.

Three caller-local function views consume the native results without
changing other units' current Word declarations; their physical argument
slots remain two bytes and Byte reads retain native push behavior. Native
1293 bytes/442 instructions versus candidate1290/442,439 shapes agreeing,
F1 0.99,19-byte prefix and no exact occurrence (`.scratch/210ab-measure.txt`).
The strict check verifies1162 actual bytes, all26 branch destinations and
all three code-pointer relocations; frame8/RETF4 agree. Its bounded self-check
covers all120 count values and120 ring starts. Full build and35 focused
checks pass (`.scratch/210a-build.txt`, `.scratch/210a-tests.txt`). The retained
minus-three-byte indirect-call gap is not a byte-match verdict.

## G05 visible-grid event scan (2026-11-13)

EREIGN18:2373 retains two random spawn attempts, signed population limits,
the61-by11 visible-grid traversal, exact nested tile/state dispatch and random
call order. Its18-byte frame includes the native unused slots. Twenty-seven
spawn calls preserve the distinction between checking offset coordinates
and spawning at the original coordinates. The unused X-minus3 assignment
also remains. The DARSTELL245B result uses the previously evidenced caller
view and leaves its owner's current Word declaration unchanged.

The paired-kind table is four orientations by kinds123..124,32 bytes at
logical3C44..3C63; the four-kind table is four orientations by kinds104..107,
64 bytes at3380..33BF. Typed zero-storage views retain native kind/orientation
strides and reuse the generated512-byte Data3C00/Data3200 layout spans. All
bytes in both tables and the existing48-byte spawn-offset table are checked.
Managed metadata records the spans separately from their views. The2684-byte
coordinate view is the same native11-by61 grid already initialized by GFX;
MAP.Pad5536 currently declares only610 backing bytes, so its full current
linked ownership/placement remains an integration gap. No replacement grid
allocation or claim of a complete current MAP backing owner is introduced.

Native2220 bytes/734 instructions versus candidate2219/734,731 agreeing
shapes, rounded F1 1.00,6-byte prefix and no exact occurrence
(`.scratch/2373-measure.txt`). The strict check verifies1402 actual bytes,
134 direct branches,12 switch destinations, all three complete tables and
the visibility code-pointer relocation. Frame12 and the far return remain
native. The only size difference is the one-byte-shorter return-view call.
Full build and35 focused tests pass (`.scratch/2373-build.txt`,
`.scratch/2373-tests.txt`). Neither raw equality nor gameplay verification
is claimed.

## G05 complete finance setup (2026-11-13)

GELD14:2E6C now allocates3B0 item bytes,1900/100 label bytes and3C28 history
bytes; initializes all four history blocks; loads15 bitmap objects/files in
native order; constructs the menu button, slider and three captions; then
sets native geometry and display order. The minimum receiver view is7AF
bytes, matching the final697+118 embedded slider extent. The native Word-pair
argument is a single Self pointer; the owned GFX initializer caller now uses
that pointer declaration, retaining the same four-byte physical argument.
The initial account values preserve0191 minus057A with native wrapping.

Native VMTs324A/326E/1492 have exact36/32/28-byte extents and object sizes
116/118/10F. Expanded logical data and selector-fixup chains identify every
slot. Their current compiler literals use the corresponding existing named
GELD, SEG24 and DATEN exports, rather than copied native pointer words.
The slider's final slot is DATEN1715. Complete SEG24:02A2/0559 bytes prove
String copying, VMT header argument, receiver and RETF16/1E. Existing Word
exports remain unchanged; constructor caller views preserve their full
14/15/11-word protocols. The final empty caption retains length zero in a
DS literal, where the native literal lives in CS; this placement gap remains.

Native2662 bytes/927 instructions versus candidate2710/922, shape F1 0.95,
17-byte prefix and no exact occurrence (`.scratch/2e6cb-measure.txt`).
`.scratch/check-finance-setup.py` independently verifies all62 constructor
argument words,18 VMT pointer relocations,15 bitmap class identities and15
complete filenames. Outside these adaptations and the two return-view calls,
2007 actual native bytes agree, including history loops, frame106 and RETF4.
A redundant unchanged-Self reload before the final button draw is separately
verified and excluded; substituted comparison bytes never count as agreement.
The retained48-byte gap comes from current Word constructor contracts,
return-call views and that reload. Full build and35 focused tests pass
(`.scratch/2e6c-build3.txt`, `.scratch/2e6c-tests.txt`). No raw-link equality or
end-to-end resource/gameplay validation is claimed.

## G05 actor path event updates (2026-11-13)

EREIGN18:5293 now decrements42 positive signed countdowns, invokes the
OBJEKT19:109F and local2CE5 checks for slots36..1600, and preserves the native
actor-kind/path/action dispatch. The first callee is OBJEKT, not ANIM; the
resolved direct call head proves its identity. Duplicate age-zero stores in
the last movement arm remain. Crucially, successful movement skips2DF2;
only the failed movement arm spawns25 and calls2DF2 before clearing age.
This edge is independently checked, not inferred from instruction shape.

Complete ANIM17:868C (559 bytes) allocatesFA28 bytes for1601 forty-byte actors,
1D60 bytes for40 paths of47 four-byte steps, and194 bytes for101 four-byte
transition rows. All three bounded layouts have compiler size assertions.
The transition pointer is a zero-storage view of MAP.Pad717E, native6FDE.
Countdowns span native723E..7291 and reuse the existing adjacent MAP
SwapP22A/SwapP22B/TileAnchorB storage through a zero-storage86-byte view at
723C; this does not allocate another countdown bank. The twelve5386 result
uses retain the reviewed current Word-slot ABI through one named code-pointer
literal, leaving the owning lane's procedure declaration unchanged. Complete
4E18 own bytes confirm its Byte direction, Word actor, AL result and RETF4.

Native3851 bytes/1165 instructions versus complete candidate3919/1189.
The project comparator's1170-instruction search window reports F1 0.97,
21-byte prefix and no exact occurrence (`.scratch/5293c-measure.txt`);
`.scratch/check-actor-update.py` decodes the complete candidate through RETF
and verifies2758 actual native bytes, all184 direct branches and all74
entries of the four CS dispatch tables. Eight redundant address computations
are explicitly proven to name the same actor without an intervening call;
they add80 bytes, while twelve return-view calls remove12. Adapted bytes are
excluded from byte agreement. The retained gap is68 bytes, with native
frameA and far return. Full build and35 focused tests pass
(`.scratch/5293-build.txt`, `.scratch/5293-tests.txt`). This is a complete
current-ABI caller candidate, not a raw linked match.

## G05 placement preview actors and logical set views (2026-11-13)

EREIGN18:0014 preserves all eight axis/direction preview loops, successful
anchor-only PreviewKind updates, clamping, placement eligibility and footprint
order. Failed anchors retain the previous PreviewKind. The footprint loop
retains native16-bit unsigned multiplication before narrowing the index;
its two loop counters may be set to their final values by the native stop
arm. All twelve repeated actor stores remain explicit, including slot flags,
frame selection, last-coordinate updates and count increments.

The complete HAUS5:361F loader (729 bytes) allocates13C2 bytes for nine562-byte
blueprints, reads cost at222 and six allowed-terrain Words at226. Existing
GFX2D80 allocates7F0 bytes for127 sixteen-byte dimension records and9EC bytes
for127 twenty-byte property records. Private bounded views and size assertions
retain all three extents. ANIM868C supplies the existingFA28 actor allocation.
The selected-kind Word reuses MAP.Pad6058, not an invented shared export.

Native sets1358 and13F8 are32 bytes each. The old generated Set1358 alias
points at a different logical cell after iterated-data expansion, so this
body uses exact zero-storage typed views: Pair134A+14 crosses intoPair136A;
PadData1200_018A+110 crosses intoData1400. The new regression checks the full
64/142-byte adjoining layouts and both32-byte set contents in the actual
linked DGROUP. Managed records classify these composite views as layout
spans, not new allocations or owners. No private mutable copy is introduced.
The preview itself is currently smart-linked out while its callers remain
unrecovered; no artificial root was added. Its body comparison is isolated,
while the current-image data-backing comparison is separate.

A further owning-lane declaration repair is evidenced here:
`function Proc17_4BFA(A0, A1: Word): Byte;`. The complete45-byte native body
reads two Word slots, returns AL from BP-1 and RETF4. Its twelve callers use
a named Byte-return function view of the current procedure; MENU2831's four
Boolean results use the previously recorded Word-slot view. Other units
remain untouched. DCC folds the native constant-true six-byte guard; its
only incoming branch enters MOV AL,1, and its false edge is unreachable.

Native4667 bytes/1453 instructions versus complete candidate4645/1450;
shape F1 0.99,6-byte prefix and no exact occurrence
(`.scratch/0014e-measure.txt`). `.scratch/check-event-preview.py` verifies
3199 actual bytes,168 reachable branch destinations,9 switch entries, both
complete sets, frame byte and all16 return-view relocations. Native frame12
and far return agree. Sixteen one-byte-shorter calls plus the folded guard
leave a22-byte gap. Full build and36 focused checks pass
(`.scratch/0014-build3.txt`, `.scratch/0014-tests3.txt`). No raw-link or
gameplay equality is claimed.

## G05 worker event state progression (2026-11-13)

EREIGN18:2CE5 now preserves the complete worker-kind7/8/9 state machine:
signed timing limits, action-end sentinels, forward/reverse state sequences,
site occupancy, sound results, lowering/raising counters and deferred removal.
The two invalid-site arms intentionally retain their different Clear/Deferred
order. Marker and non-marker arms use their distinct frame selectors and
occupancy-store order. State27/35 waits100 ticks; deferred61/62 decrements the
appropriate packed-coordinate component before spawn, SEG15 finalization and
clear. No gameplay behavior is inferred beyond these native operations.

Complete ANIM17:868C proves theFA28 forty-byte actor allocation,BA0 sixteen
by31 six-byte action records,3AB2 bytes for683 twenty-two-byte sprite records,
andF619 bytes for the251-square occupancy grid. These local bounded views
have compiler size assertions. Occupancy uses the existing MAP.MapTile1 export
(native551C); no shared declaration or extra storage is introduced. Full
logical512-byte Data3600 and adjacent1024-byte Data3200/Data3400 views retain
sixteen signed timing pairs, sixteen signed XY deltas,25 state-motion bytes,
16 direction bytes,4x8 signed frame words and4x16 motion words. Pair00A4's
94-byte backing includes the19 signed height words at00AC. The existing
216-byte EventSites18 literal remains its single source owner. Managed data
records distinguish aliases from composite layout spans; all complete table
contents and view offsets are checked separately from code agreement.

An additional shared declaration is required at integration:
`function Proc0_3E51(A0, A1: Integer): Integer;`. Its complete60-byte native
body tests signed coordinates1..249, zero-extends the byte getter intoAX,
returns the BP-2 Word and RETF4. Its six current callers use a typed result
view of the existing Word-slot procedure, leaving THINTERG untouched. The
six OBJEKT00EF LongInt results, two SOUND0EC8 Boolean results and one ANIM4BFA
Byte result use the same previously documented physical contracts. Native
4BFA returnsAL using a19-byte orientation stride. This does not repair those
owning lanes' empty callees or establish runtime completeness.

Native9498 bytes/3030 instructions versus complete candidate9663/3084;
the project search window reports F1 0.98,10-byte prefix and no exact
occurrence (`.scratch/2ce5b-measure.txt`). The complete strict check
`.scratch/check-worker-events.py` verifies7608 actual bytes, all222 direct
branch destinations,14 distinct far-callee bindings, near site-call protocol
and the full logical tables. Eighteen redundant actor-address calculations
are verified to name the same actor without intervening calls; they add180
bytes. Fifteen return views remove15 bytes. These adaptations are excluded
from byte agreement, leaving a165-byte gap with native frameA and RETF2.
Full build and37 focused checks pass (`.scratch/2ce5-build3.txt`,
`.scratch/2ce5-tests.txt`); no raw linked match or gameplay validation is claimed.

## G05 named picker binding and final lane census (2026-11-13)

The final native-inventory audit found14:0BE5 unbound because its existing
source symbol is TObj14.Pick rather than a numeric Proc name. Its complete
166-byte body selects pointer fields213/217/21B/21F/223 using signed mode
ranges and the kind byte188; no source body change was required. A fresh
isolated probe finds one exact166-byte occurrence and all51 instructions
(`.scratch/0be5-measure.txt`). An explicit named-method mapping now preserves
that reviewed identity during metadata generation, and a regression checks
the166-byte native extent, GELD owner and qualified symbol. Regeneration
adds only its ADDRESS annotation; no match verdict is assigned.

The resulting150 native entries are all bound: GFX91 non-empty candidates,
GELD48 candidates plus the previously verified8-byte no-op14:0AD5, and
EREIGN10 candidates. There are no remaining empty recovery bodies or parked
body blockers in this lane. These are source-body counts, not byte-match
counts. The shared value-return declarations, DATWIN737A pointer export and
MAP visible-grid backing extent remain integration dependencies documented
above; other lanes' units were not edited.

## G05 final call-chain regression audit (2026-11-13)

The authorized1e435ed direct-head-tail correction changes the reference
chain census independently of every Pascal body. Replaying just its previous
internal-call mapper against the same native image reproduces the old
40 pairs/203 siblings/1973 chains/773 covered; the corrected map gives
20/23/1973/969 (`.scratch/chain-tail-comparison.txt`). More explicitly resolved
chain targets remove formerly inferred siblings. The emitter's fixed-count
regression now expects the corrected census while retaining every independent
operand, next-link, terminal and skipped-node check. No loader or emission
algorithm was changed. All11 chain/call-map/logical-segment tests pass
(`.scratch/g05-chain-tests.txt`).

Final `make check` runs148 tests with the same seven independently reproduced
native baseline failure records, the expected STATUS freshness failure and
one skipped test (`.scratch/g05-complete-check2.txt`). No additional failures
remain. Ruff passes. The later checks skipped by Make's fail-fast behavior
were run separately:1304 native metadata rows current,23 form layouts current,
and27 documentation pages/link anchors current. STATUS.md/status.json stay
uncommitted for coordinator regeneration. The latest full build succeeds;
the raw image still differs and gameplay/resources remain unvalidated.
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

The preliminary offset-only dependency table is superseded by the completed
2026-11-13 lane audit and logical-data integration. Of the 78 initially
empty native identities (including the two wired mouse/key callbacks),
65 now have recovered game bodies, 10 stock Delphi TypInfo claims were
retired, and three native no-ops need no behavior added. No empty game
procedure remains in the lane. Synthetic
Far/Stub methods and unbound duplicate callback scaffolds are excluded.
Per-procedure receipts below distinguish instruction shapes from raw bytes.
No isolated shape result earns an EXACT or RELOC verdict.

The three native no-ops are TFernseher.FormShow at 9:26b0 and
TOptionenform.FormShow/FormHide at 12:0782/0e79. Their complete bodies are
`push bp; mov bp,sp; leave; retf 8`. Published-method lookup in the final
rebuilt image locates one of each; all seven bytes equal their references.

The two former storage blockers are resolved by the authorized G04 commits
and the following separately measured implementations:

| Native extent | Resolved dependency |
| --- | --- |
| `9:2d72..2df3` (129 B) | [Two 256-byte header blocks](#2026-11-13-resolved-map-writer-header-blocks-at-92d72) at logical DS $2fd6 and $30d6. |
| `12:02b7..044f` (408 B) | [Seven-row filename table](#2026-11-13-resolved-seven-row-track-selector-at-1202b7) at logical DS $31d6..$3231. |

The old blocker receipts below describe the earlier encoded-only checkout.
DATAVAL now emits all 19,074 logical bytes; HAUS/OPTION use typed views
over its contiguous chunks, without introducing another storage owner.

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

## 2026-11-13: final lane verification and linked-retention limits

The final image builds successfully and NE comparison still differs. Its
import audit finds 224 ordinal imports versus the native 241, with no
rebuilt-only ordinal imports and no by-name imports. Seventeen native
imports remain absent. USER #13 is among them, although the retained
isolated 9:1b3e probe imports USER #13 as expected. Thus full-build success
does not establish that every recovered free body survives smart linking
in the current program; the per-procedure measurements refer to retained
isolated probes. No new entry roots are invented to alter that fact.

The three no-op callbacks were rechecked in the final image: each complete
seven-byte body equals native bytes. Native storage initialization, actual
UI/media/file execution and raw linked operand agreement remain unverified.
The lane's 63 recovered game bodies, ten retired stock helpers, three
no-ops and two data-owner blockers reconcile to all 78 starting identities.
The old preliminary dependency table above was replaced by this audited
disposition and the two concrete owner receipts.

Final `make check` receipt: .scratch/check-g08-reviewed.log, 169 tests,
eight failures and one skip. The failure identities equal the earlier
.scratch/check-before-library.log baseline set exactly: seven native
placement/code mismatches plus intentionally stale restored status
snapshots. The only new failure in the first final run was the old ABI
test requiring an empty 9:0a54 body; it now checks the exact implementation
prototype and formal-to-record field mappings while retaining all native
stack-read/retf20 assertions. The rerun adds no baseline failure. Ruff,
managed-metadata freshness, forms freshness and documentation checks pass;
`gen_status.py --check` confirms the expected two stale snapshots.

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
## 2026-11-12: DARSTELL bitmap blit at 10:0002 (binding withdrawn)

**Code-generation candidate; source binding withdrawn pending logical data.**
Complete native extent: 114 bytes. `Proc10_0002(A0: ShortInt)`
gets the bitmap Canvas.Handle at DGROUP $6006, gets the image Canvas.Handle
through the pointer at $6532 and field $180, and calls BitBlt with the signed
index's four-byte coordinate row at $12C0, width/height 25 and SRCCOPY
($00CC0020). Generator-local packed views alias existing MAP.Pad5FE4,
MAP.Pad604A and DataVal.Pair12AA storage; they allocate no duplicate cells.
The coordinate view retains the known early DataVal placement divergence.

Inputs: original/holiday.exe, SHA-256
`dfdfe07f7cc34cc1717c1a1419f2ab773a13d074e8bbcb0d33659c3e6575dd07`;
Delphi 1.0 Docker profile, project pins,
`-$S-`. Commands: `uv run --frozen python tools/byte_match.py --target
10:0x0002 --source .scratch/0002.pas --tag g10-0002 --call 'Run(0);'`
and `uv run --frozen python -m unittest discover -s tools -p test_g10.py -v`.
Initial shape result: 44/44 instructions, 114-byte candidate, zero exact
occurrences. That shape comparison hides immediate values: a rejecting
full-body control caught reversed raster-operation words; the landed constant
preserves the native pushes $CC then $20. The regression compares all 114 bytes,
excluding only five far-call operands and seven two-byte DS displacements;
field offsets, raster constant, signed extension and cleanup stay fixed.
NE call fixups identify the bitmap getter at segment 28:$56AC and image getter
at segment 27:$0E60. No raw byte equality or managed EXACT verdict is claimed.
The corrected complete masked body is also present in the normal smart-linked
build. Next: resolve DS placement and all call operands before claiming a
raw linked match.

`kuna disassemble original/holiday.exe 0xa0002 --addr --count 10` rejects
this NE image as “Unknown MS-DOS file”; no Kuna decoding result was used.
`rebrew library scan-signatures --va 0xa0002 --json` reports no signatures
loaded, so it supplies no library attribution. The native body uses game-owned
cells and the existing DATEN refresh caller; stock accessors remain linked.

## 2026-11-12: MENU state forwarder at 16:0BE9

**Candidate, complete 16 bytes.** The unused four-byte parameter is preserved;
`Proc16_0BE9` forwards MAP.G6FB8 to Proc16_02D9. NE fixups resolve both this
call ($0BF0) and the related $0135 call to segment 16:$02D9. Same reference
SHA-256 and compiler inputs as the DARSTELL blit above.

`uv run --frozen python tools/byte_match.py --target 16:0x0be9 --source
.scratch/0be9.pas --tag g10-0be9 --call 'Run(0,0);'` gives 6/6 shapes,
16-byte procedure, F1 1.00, zero raw exact occurrences, with `-$S-`.
The stricter complete-body check using test_g10.LaneBodiesTest.body_present
passes in both retained probes, excluding just one two-byte DS operand and
one four-byte call operand. The regular whole-program build succeeds but
does not retain this function. The delegated 02D9 body remains incomplete;
this recovers the forwarding behavior, not the menu implementation.
Next: establish genuine reachability and recover 02D9 before a linked claim.

## 2026-11-12: gated MENU refresh at 16:0123

**Candidate, complete 41-byte extent.** A byte at receiver+$29 gates a call
forwarding MAP.G6FB8 to 16:$02D9 followed by TControl.Refresh on receiver+$17C.
The pointer is a view over the existing MAP.G6FB4 allocation, not new storage.
The native fixups name 16:$02D9 and 29:$22C6. The latter's complete 19-byte
body reads Self's VMT and dispatches slot $48; the stock Refresh spelling
reproduces the caller. The meaning of byte $29 remains unnamed.

Same reference SHA-256 and compiler inputs as 10:0002 above. Commands:
`uv run --frozen python tools/regen_build_compare.py` and
`uv run --frozen python -m unittest discover -s tools -p test_g10.py -v`.
The retained probe test agrees across all 41 bytes except two four-byte far
calls and three two-byte DS operands. Branches, the +$29 and +$17C field
accesses, and stack cleanup are compared literally. The normal build succeeds
but does not retain this body. No raw-byte or managed EXACT claim is made.
Next: recover the delegated 02D9 body and establish genuine call reachability.

## 2026-11-12: ABRECHNE long arithmetic at 1:0829

**Candidate, complete 58-byte extent.** The Byte argument is widened to a
LongInt, multiplied by the LongInt at DS:$4A92, divided by 100, then added
to the LongInt at DS:$4A8A. The existing near return and two-byte parameter
cleanup remain unchanged; the 1:$0863 caller already consumes DX:AX.

The local packed view uses existing MAP.MapShift22 storage: its native base
is $4AEE minus 3156 bytes, or $3E9A; offset $BF0 reaches $4A8A, with a
four-byte gap before $4A92. It allocates no new storage. Base/Rate are
provisional names for the two observed values. The MAP implementation
uses edge was added so the generator can resolve that storage owner.

Same reference SHA-256 and compiler inputs as 10:0002 above. Command:
`uv run --frozen python tools/byte_match.py --target 1:0x0829 --source
.scratch/0829.pas --tag g10-0829 --call 'Run;'` gives 18/18 shapes,
58-byte procedure and F1 1.00, zero raw exact occurrences. The stricter
retained-probe test in test_g10 agrees over all 58 bytes except four two-byte
DS operands and two four-byte runtime calls; it keeps divisor 100, result
slots, instruction widths and cleanup literal. A separate compiled `Ofs(G4AEE)`
anchor checks all four field displacements relative to that neighbor, rather
than accepting arbitrary masked addresses. This caught the array-bound count:
`array[0..3155]` occupies 3156 bytes, so the view starts at $3E9A.
The full build succeeds.
Next: verify linked storage placement and the emitted caller before a raw
byte claim. No managed verdict is assigned by these comparisons.


## 2026-11-12: logical coordinate storage blocks 10:0002

**Reproduced blocker.** Native segment 34 flags are $0D59 (ITERATED set).
A bounded scratch expansion of all 257 (count, size, payload) records consumes
all 11,641 encoded bytes and produces 19,074 logical initialized bytes.
The first six coordinate words at logical DS:$12C0 are 0, 24, 25, 49, 50, 74.
Reading offset $12C0 in the encoded stream yields unrelated words. This
confirms the disassembly's four-byte coordinate row stride independently of
its stock canvas callees, whose own complete bodies were also reviewed.

The current DataVal.Pair12AA owner comes from the encoded stream, so the
previous local view does not bind the logical coordinate rows. The 114-byte
probe establishes code generation only. The procedure has been restored to
an empty stub rather than keeping that invalid operand binding. The canvas
getter and BitBlt interpretation survives; the logical table owner does not
yet exist in this checkout. G04 owns the loader correction. Next: after that
fix is integrated, regenerate DataVal, identify the logical $12C0 backing,
reapply the candidate through gen_tree and remeasure complete operands.
No loader changes or extracted table data were committed here.

## 2026-11-12: DARSTELL tail contains stock Printers code

**Library-derived origin.** The eighteen scaffold procedures from 10:$34A9
through $3E7B are also emitted by a probe using only stock `Printers` and
calling `Printer.BeginDoc` / `Printer.EndDoc`. A same-invocation stock map
places their matching bodies in the `Printers CODE` range, zero-based code
segment 0:$0055 through $0E37. See the asset-free
[origin receipt](evidence/printers-origin.json) for native and stock extents,
reference/probe hashes, source, switches and reproduction command.

Twelve complete bodies agree after excluding only DS displacements and
four-byte far-call operands. Six more have identical complete instruction
shapes and sizes; their additional differences are code/data pointer
immediates and near-call distances to the matching local helpers. In
10:$3B8D the remaining shape difference is the relocated far-jump selector.
The parser at 10:$341C also occurs in this stock unit; its existing source
was left unchanged. The native direct callees inspected for the smaller
wrappers include constructor/destructor bodies, the three-string allocator
and comparer, the printer handle path, the list cleanup and object cleanup;
the stock correspondences cover those complete bodies, not just wrappers.

Recorded LIBRARY origin on the eighteen stubs through the locked metadata
writer. The metadata generator now preserves reviewed library classification
instead of resetting it to FUNCTION. No function verdict was assigned, no
source provider was invented and no game reversing gain is claimed. The
original raw link map is unavailable, so the actual linked provider remains
unresolved. Keep the stock unit linked when recovering genuine game calls;
these private stock routines do not need replacement game implementations.

## 2026-11-12: signed-index interpolation at 1:0709

**Candidate, complete 109 bytes.** The Byte percentage multiplies the
difference between two LongInt table values, divides by 100 and adds the
lower value. The second parameter is ShortInt: all three indexed accesses
sign-extend it. The existing 0776 caller still passes the same word-sized
argument slots and consumes DX:AX. No other source callers were found.

The lower table starts at DS:$4A96; the upper table starts at $4AC2. Their
44-byte separation and shared four-byte stride establish eleven entries
per view. Together they occupy the final 88 bytes of MAP.MapShift22,
ending immediately before G4AEE. These are above the logical initialized
data extent $4A82, so this view does not depend on reading encoded DataVal
contents. No new storage is allocated.

Same reference hash/profile as above. `uv run --frozen python tools/byte_match.py
--target 1:0x0709 --source .scratch/0709.pas --tag g10-0709 --call 'Run;'`
reports 40/40 shapes, 109-byte procedure, F1 1.00, zero raw exact occurrences.
The complete retained-probe regression excludes six DS operands and two
runtime-call operands; it independently checks all table references against
a compiled G4AEE neighbor anchor. It preserves the signed extensions,
subtraction order, divisor 100 and near cleanup literally. Full build succeeds.
Next: resolve actual linked placement before a raw-byte claim.

## 2026-11-12: scalar accounting clamp at 1:097F

**Candidate, complete 73 bytes.** `Proc1_097F(LongInt): Byte` computes
`((value - DS:$4A8A) * 10) div DS:$4A92`, then applies signed maximum with
zero and signed minimum with nine. The native routine has no divide-by-zero
guard; the source preserves that behavior. No existing source callers needed
changes. The packed view is shared in layout with 0829, without new storage.

The complete 58-byte bodies of GFX 6:$0F19 and 6:$0F53 were reviewed: they
compare signed high words, then unsigned low words, and return a LongInt.
A bounded walk from the native atype-2 chain heads resolves calls $099E/$09AB
to System 33:$14A4/$14E1 and $09B2/$09B9 to GFX 6:$0F19/$0F53. The shared
helper's map omits chain tails when a head is itself a direct call; this
scratch check includes the head and every bounded typed chain word. Record
heads are $021D (System) and $02B8 (GFX); no new parser or loader change was
introduced. The same chains settle 0907's four direct callees.

Same reference/profile as above. `uv run --frozen python tools/byte_match.py
--target 1:0x097f --source .scratch/097f.pas --tag g10-097f --call 'Run;'`
gives 25/25 shapes, 73-byte procedure, F1 1.00, zero raw exact occurrences.
The retained-probe test compares all bytes except four DS operands and four
far calls, and checks the four DS fields relative to a compiled G4AEE anchor.
Full build succeeds; no raw-byte verdict is assigned. Next: retain through a
genuine caller and verify linked placement.

## 2026-11-12: table accounting clamp at 1:0907

**Candidate, complete 120 bytes.** `Proc1_0907(LongInt, ShortInt): Byte`
computes `(((value - Lower[index]) * 10) div Upper[index]) - Lower[index]`,
then clamps to 0..9 using GFX 0F19/0F53. The subtraction after division is
observed in the native stack/register sequence. It was not changed into a
division by `(Upper - Lower)`. Division-by-zero behavior is also retained.
The two eleven-entry tables use the same storage view as 0709; their values
are not read from the encoded initialized-data stream. No source callers
needed changes. Native cleanup is near `ret 6`.

Same reference/profile as above. `uv run --frozen python tools/byte_match.py
--target 1:0x0907 --source .scratch/0907.pas --tag g10-0907 --call 'Run;'`
gives 47/47 shapes, 120-byte procedure, F1 1.00, zero raw exact occurrences.
The complete retained-probe test excludes six DS operands and four far calls,
checks each table offset against a compiled G4AEE anchor, and retains all
arithmetic, signed extensions and cleanup literally. The native relocation
chains described under 097F resolve both System and both GFX calls. Full
build succeeds. Next: establish genuine linkage and raw operand placement;
no byte verdict was assigned.

## 2026-11-12: record accounting branch at 1:0A56

**Candidate, complete 181 bytes.** The two native 0B0B callers push the
receiver pointer as two raw words and consume DX:AX. The formal is therefore
a Pointer value; private local views describe only observed fields. The
receiver has Byte fields at +0, +1 and +7. The +0 index selects a LongInt
factor from a 16-byte-stride table through MAP.G736E and a signed Integer
divisor at +8 in a 20-byte-stride table through MAP.G7372. If that divisor
is positive, multiply the factor by receiver byte +1 and divide by it;
otherwise multiply by receiver byte +7 and divide by 127. The source retains
the native with-frame and near four-byte cleanup. Unknown record bytes stay
padding. These pointers and their runtime pointees do not read the encoded
DataVal table used by the held bitmap blit.

Same reference/profile as above. `uv run --frozen python tools/byte_match.py
--target 1:0x0a56 --source .scratch/0a56.pas --tag g10-0a56 --call 'Run;'`
gives 64/64 shapes, 181-byte procedure, F1 1.00, zero raw exact occurrences.
The applied Pointer-value version passes the full-body retained-probe test,
excluding four DS operands and four runtime calls, with both pointer-cell
addresses checked relative to G736E. All field displacements, strides,
signed branches, constants, result slots and cleanup remain literal.
Full build succeeds. Next: recover the 0B0B caller and verify linked operands;
no managed byte verdict was assigned.

## 2026-11-12: indexed LongInt product at 1:05D9

**Candidate, complete 83 bytes.** The Byte parameter selects a byte at
`G6F24 + index - 1` and a LongInt at `G6F24 + $3C + index*4`; multiply these
and the LongInt at DS:$64C6. Local packed views preserve both access formulas.
The sixty-byte count region establishes the following field offset, not a
claim that every possible argument is a valid count index. The far return
cleans the original two-byte argument slot. No source callers needed changes.

The multiplier aliases existing MAP.Pad64C2 at +4. The dynamic pointer is
MAP.G6F24; neither binding reads the encoded initialized-data stream. Same
reference/profile as above. `uv run --frozen python tools/byte_match.py --target
1:0x05d9 --source .scratch/05d9.pas --tag g10-05d9 --call 'Run;'` gives 27/27
shapes, 83-byte procedure, F1 1.00, zero raw exact occurrences. The complete
retained-probe check excludes four DS operands and two runtime calls, and
checks pointer/multiplier address deltas against a compiled G6F24 anchor.
The byte widening, -1 access, +$3C field, four-byte stride and cleanup are
compared literally. Full build succeeds. Next: verify genuine linkage and
raw placement before assigning a byte verdict.

## 2026-11-12: three-list accounting total at 1:0B0B

**Candidate, complete 355 bytes.** The Byte selector filters nodes by the
byte in MAP.G5514's 251-byte-stride board at each node's two Word coordinates.
Two lists start at DS:$6F10/$6F14, use coordinates +3/+5 and Next pointers +8,
and add the near 0A56 calculation using the node's pointer value. The third
list starts at $6F08, uses coordinates +1/+3, a factor selector byte +7 and
Next pointer +9, and adds the LongInt factor from the 16-byte table at G736E.
Native scratch cursors are $4C8A/$4C8E/$4C92 and total is $4C96. Generator-local
aliases reuse the existing MAP owners, including Pad0DF4 for the third cursor.
Unknown node bytes remain padding. No roots or new allocations were added.

Same reference/profile as above. Initial `byte_match.py --target 1:0x0b0b
--source .scratch/0b0b.pas --tag g10-0b0b --call 'Run;'` found a 363-byte
candidate with two extra pointer reloads. Narrow with scopes on the first
two node coordinate reads remove those reloads. The final retained probes
and applied-source regression agree over the entire 355 bytes excluding DS
operands only. Both near-call displacements to the complete 181-byte 0A56
helper remain literal. The regression also verifies every one of the sixteen
unique DS operands relative to a compiled G4C96 anchor; loop branches,
null gates, coordinates, strides, Next offsets, stack slots and cleanup are
compared literally. The full build succeeds; no managed byte verdict is
assigned. Next: establish genuine linkage and original global placement.

## 2026-11-12: signed byte-difference product at 1:0660

**Candidate, complete 86 bytes.** Two Byte parameters occupy the original
four stack bytes. The result is a LongInt: multiply the 16-byte-stride
factor at G736E indexed by the first byte by `(127 - secondByte)` and the
LongInt at DS:$64C2, then divide by 1000. The subtraction is a signed Integer
before widening; values above 127 therefore preserve the native negative
result. The rate aliases the first four bytes of existing MAP.Pad64C2;
05D9 uses the following four bytes instead. No new storage is allocated.
No source callers needed changes.

Same reference/profile as above. `uv run --frozen python tools/byte_match.py
--target 1:0x0660 --source .scratch/0660.pas --tag g10-0660 --call 'Run;'`
gives 29/29 shapes, 86-byte procedure, F1 1.00, zero raw exact occurrences.
The full retained-probe regression excludes three DS operands and three
runtime calls, checks global deltas against a compiled G736E anchor, and
compares the signed widening, constants 127/1000, field stride, argument
slots and far cleanup literally. Full build succeeds. Next: verify genuine
linkage and raw operands before any byte verdict.

## 2026-11-12: selected-kind list sum at 1:00A2

**Candidate, complete 146 bytes.** Starting at the pointer in DS:$6F14,
walk Next pointers at +8 using shared cursor $4C8E. For nodes whose Byte
kind is $6D and whose coordinates +3/+5 select the requested Byte in G5514,
add the LongInt at +$0C into total $4C96. The local node view names only
observed fields and preserves all other bytes as padding. The with scope
keeps the native four-byte receiver temporary alongside the LongInt result.
No source callers needed changes; the native 0297 caller consumes DX:AX.

Same reference/profile as above. `uv run --frozen python tools/byte_match.py
--target 1:0x00a2 --source .scratch/00a2.pas --tag g10-00a2 --call 'Run;'`
gives 45/45 shapes, 146-byte procedure, F1 1.00, zero raw exact occurrences.
The complete retained-probe check excludes DS operands only and checks all
seven distinct global addresses relative to G4C96. Kind, coordinates,
amount/Next offsets, null gates, addition order, loop branches and near
cleanup remain literal. Full build succeeds; no byte verdict was assigned.
Next: verify actual linkage and original DS placement.

## 2026-11-12: thresholded signed-field sum at 1:0134

**Candidate, complete 158 bytes.** Starting at DS:$6F10, traverse Next pointers
at +8 through shared cursor $4C8A. For nodes whose +3/+5 coordinates select
the requested Byte in G5514 and whose LongInt at +$12 is greater than 320,
add the signed Integer at +$10 into total $4C96. The signed word widens before
the LongInt addition; the predicate uses signed high-word comparison. Unknown
node bytes remain padding. The native 0297 caller consumes the LongInt result.

Same reference/profile as above. `uv run --frozen python tools/byte_match.py
--target 1:0x0134 --source .scratch/0134.pas --tag g10-0134 --call 'Run;'`
gives 49/49 shapes, 158-byte procedure, F1 1.00, zero raw exact occurrences.
The applied-source retained-probe regression agrees over all 158 bytes except
DS operands and independently checks all seven unique global addresses relative
to G4C96. It preserves the 320 threshold, signed widening, coordinate/Next
offsets, loop branches and near cleanup literally. Full build succeeds. No
managed byte verdict is assigned; linked placement remains to be verified.

## 2026-11-12: mode-specific MENU adjustment at 16:01B2

**Candidate, complete 131 bytes.** Preserve the unused four-byte argument
and signed comparison between DS:$6FBE and $6FC4. Through the pointer-array
cell at $6FC0, modes 0/1 update entry LongInt +$12 using DATEN 2:$1E05;
other modes update entry LongInt +$16 using DATEN 2:$1C86. Then forward
$6FB8 to 16:$02D9. Local aliases reuse existing MAP cells; unknown entry
bytes remain padding. Both DATEN callees' complete native bodies and
LongInt return protocols were inspected; their existing prototypes agree.

Same reference/profile as above. `uv run --frozen python tools/byte_match.py
--target 16:0x01b2 --source .scratch/01b2.pas --tag g10-01b2 --call 'Run(0,0);'`
gives 40/40 shapes, 131-byte procedure, F1 1.00, zero raw exact occurrences.
The applied-source retained-probe test agrees over all 131 bytes except eight
DS operands and three far calls, verifies all four distinct global addresses
relative to a compiled G6FB8 anchor, and keeps the signed gate, case branches,
field offsets, receiver temporary and far cleanup literal. Full build succeeds.
02D9 remains incomplete; linkage and raw placement are separate follow-ups.


## 2026-11-12: restore annotation-controlled near bindings

Updating measurement notes had removed the literal `, near` generator marker
from 00A2, 0134, 0709, 0829, 0907, 097F and 0A56. The generator consequently
emitted these as far interface functions. Isolated probe fixtures forced
near mode, so their byte checks did not cover this unit-interface mistake.
Restored the markers and added a regression comparing each recovered body's
generated interface exposure against its native return instruction. No
body algorithm or comparison exclusion was changed. Previous probe receipts
remain scoped to their retained fixtures; generated calling convention is
now checked separately.

## 2026-11-12: indexed pair forwarding at 1:1A52

**Candidate with measured codegen gap: native 47 bytes, candidate 50.** The
pointer in MAP.G4C8A addresses a prefix containing six four-byte pairs at
+$13 and a Byte count at +$2B. Forward the selected pair's high/low words
to DATEN 2:$122F, then decrement the original receiver's count. The full
111-byte native callee was reviewed: it consumes four argument bytes,
uses the two coordinate words separately and returns with `retf 4`.
The retained outer receiver slot remains at BP-4/BP-2 across that call.

Same reference/profile as above. The nested-with spelling emits `enter 8`
against native `enter 4`, materializes pair base +$13, then pushes fields
+2/+0 instead of native +$15/+$13. Those address expressions select the
same argument words. The extra four stack bytes are unused. The complete
candidate is 50 bytes and its only additional instruction is the materialized
base adjustment. A direct-field spelling is 61 bytes because it repeats the
index calculation. A packed procedural cast is rejected by DCC with Error
122; it was not retained. No compiler flags or comparison exclusions were
changed to hide these differences.

Commands: `uv run --frozen python -m unittest discover -s tools -p test_g10.py
-k pair_forwarding -v`, the corresponding `byte_match.compile_probe` experiments
under `.scratch/pair-direct.pas` and `.scratch/pair-spellings.pas`, and
`uv run --frozen python tools/regen_build_compare.py`. The regression checks
the complete 50-byte candidate against a native-derived instruction sequence
with exactly the known differences, preserves all used stack slots and
field operations, and verifies its root address through a compiled G4C8A
anchor. It is not a 47-byte match assertion. Full build succeeds; the blocker
and delta 3 are recorded through Rebrew. Next: review the shared coordinate-pair
parameter representation before attempting the 47-byte spelling. The current
two-Word interface and its four-byte payload are retained; no out-of-lane unit
was edited and no byte verdict was assigned.

## 2026-11-12: bounded board predicate at 1:179F

**Candidate, complete 169 bytes.** Preserve the Word key, signed Integer
coordinates and separate Boolean result/flag slots. GFX 6:$1F93 checks the
signed coordinate bounds; GFX 6:$1E62 returns the Word key. The remaining
five byte tests read MapTileA=0, MapTileC=$10, MapTileMid=$FF, G5514=0 and
Map0=1 at those coordinates. The native relocation chains resolve both
callees to GFX, not MAP. Their complete 47/305-byte native bodies were
inspected and the existing Boolean/Word prototypes agree with the caller.
The new body does not reinterpret encoded initialized-data bytes.

Same reference/profile as above. `uv run --frozen python tools/byte_match.py
--target 1:0x179f --source .scratch/179f.pas --tag g10-179f --call 'Run;'`
gives 54/54 shapes, 169-byte procedure, F1 1.00, zero raw exact occurrences.
The applied-source retained-probe test compares all 169 bytes except five
DS operands and two direct far calls, verifies all five board-pointer cells
relative to a compiled Map0 anchor, and preserves every predicate, branch,
byte value, 251-byte stride and near cleanup literally. Generated near/far
exposure is checked independently. Full build succeeds; no byte verdict is
assigned. Next: recover the 1848 search caller and verify actual linkage.

## 2026-11-12: bounded perimeter search at 1:1848

**Candidate, complete 418 bytes.** Two signed coordinates select the initial
rectangle through the 16-byte descriptor table at Sel10Board, using words
+$6/+$8. Search rings 1 through 6 in native order through near 179F. The
Boolean result and separate found flag retain their native stack slots;
the four-byte var output receives two Integer coordinates only on success.

Same reference/profile as above. The retained-probe regression checks all
418 bytes except four DS operands and one direct far call, verifies both
distinct pointer cells relative to Map0, and retains all four near-call
displacements literally by compiling the complete 169-byte 179F helper first.
The independent byte_match probe gives 141/141 shapes, F1 1.00 and zero raw
exact occurrences. Generated near exposure is checked separately.
`uv run --frozen python -m unittest discover -s tools -p test_g10.py
-k perimeter_search -k generated_interfaces -v` passes; the locked full
build and NE comparison complete with the expected whole-image mismatch.
No byte verdict or linked equality is claimed.

## 2026-11-12: selected entry forwarding at 16:014C

**Candidate 52 bytes versus native 51.** Signed index $6FBE is bounded by
$6FC4, then the selected four-byte entry from $6FC0 and Byte flag 1 go to
DATEN 2:$1931 before forwarding mode $6FB8 to 02D9. The complete 192-byte
1931 callee was reviewed: pointer at BP+8, flag at BP+6, `retf 6`. Its
existing public API describes the same payload as three Words. That API
requires a with expression to share the indexed pointer in the caller.
Delphi reserves an unused four-byte slot: `enter 4` replaces the native
three-byte push/mov prologue. All remaining 48 bytes agree outside five
DS operands and two direct far calls; all four distinct global cells
agree relative to a compiled G6FB8 anchor. The applied-source test also
checks the complete replacement prologue and far cleanup. No out-of-lane
API edit was made. The S+ exploratory probe is 62 bytes; the retained S-
candidate is 52. No raw match or verdict is claimed.

`uv run --frozen python -m unittest discover -s tools -p test_g10.py
-k menu_selection -k generated_interfaces -v` passes. The locked whole
build succeeds with the expected NE mismatch. Delta 1 is recorded through
Rebrew. Next: a coordinated typed-pointer API for 1931 can remove the
with slot; 02D9 remains incomplete.

## 2026-11-12: gated total at 1:062C

**Candidate, complete 52 bytes.** The initialized Byte at $72 gates
`Proc1_0B0B(1) div 120`; the false branch returns LongInt zero. The
previously reviewed 355-byte total callee returns AX:DX with `retf 2`.
The canonical DataVal.Pair0070[2] cell was individually checked against
logical iteration expansion: encoded and logical values are both zero.
This does not validate any other encoded initialized-data offsets.

The independent probe gives 18/18 shapes and F1 1.00, zero raw exact
occurrences. The applied-source test compares all 52 bytes except the
one DS operand and two far calls, checks flag displacement +2 against a
compiled Pair0070 anchor and verifies generated far exposure. Test
`-k gated_total -k generated_interfaces` passes. Locked full build succeeds
with the expected NE mismatch. No new verdict or raw linked match.

## 2026-11-12: intentional no-op at 16:0E8B

The complete native body is `55 89 E5 C9 CA 04 00`: push/mov frame,
leave, far return cleaning four argument bytes. The empty behavior is
intentional. Kept both unused Word formals and marked the generated body
as a native no-op. The retained-source test finds all seven literal bytes
in both freshly compiled S- probe contexts, with no operand exclusions.
This is probe equality, not a raw linked placement claim or managed verdict.
The no-op and generated-interface tests pass; locked full build succeeds
with the expected whole-image NE mismatch.

## 2026-11-12: menu release at 16:1B24

**Candidate, complete 279 bytes.** Two dynamic blocks at $6FBA/$6FC0 are
freed with sizes $B00/$7D4, followed by fifteen object fields $180..$1B8
and field $736 in their original order. The native receiver is a four-byte
pointer at BP+6. No existing caller referenced the old two-Word source
prototype, so it is now correctly typed as Pointer before recovering 02BC.

All eighteen relocation-chain calls resolve to System: two $019C FreeMem
wrappers and sixteen $20C4 TObject.Free wrappers. The former's complete
32-byte wrapper was reviewed through its allocator call and error branch.
The latter's complete 27 bytes perform a nil gate and destructor dispatch
at VMT-4; all 27 bytes also occur literally in the freshly compiled stock
TObject.Free probes. These are API/provider evidence for the source calls.

The applied-source retained-probe check agrees across all 279 bytes except
four DS operands and eighteen direct far calls, and verifies each global
word relative to G6FBA. All sizes, component offsets, unrolled order and
far cleanup remain literal. Tests `-k menu_release -k generated_interfaces`
pass; the locked full build succeeds with the expected NE mismatch.
No raw placement claim or managed verdict was assigned.

## 2026-11-12: menu close caller at 16:02BC

**Candidate, complete 29 bytes.** Reload the receiver at $6FB4 for 0E92
and then 1B24, preserving the unused four-byte formal. Both complete
callees were inspected: 0E92 is a 17-byte pointer forwarder; 1B24 is the
279-byte release body above. Explicit address-of-dereference in the caller
retains native LES materialization without reading an extra byte. A direct
pointer-value spelling pushes the two memory words instead and was dropped.

The retained-source test agrees over all 29 bytes except two DS operands
and two direct far calls; it checks the common receiver cell relative to
a compiled G6FB4 anchor and independently checks generated far exposure.
Tests `-k menu_close -k generated_interfaces` pass and the locked full
build succeeds with the expected NE mismatch. No raw match or verdict.

## 2026-11-12: menu flag serialization at 16:3C3C

**Candidate, complete 49 bytes.** Two BlockWrite calls serialize the bytes
at $704E/$704F through the same var File parameter. Both counts are one
and result pointers are nil. The native shared System body at $0CBE
selects DOS function $40, reads the file record size at +4, buffer at
BP+$C, count at BP+$A and optional result at BP+6, then returns far 14.
Its $0CB7 sibling selects DOS $3F. The complete common implementation
through $0D1E was reviewed. There are no caller-side IO checks, so the
source disables automatic IO checking for these two calls.

The retained-source test agrees across all 49 bytes except two direct
far calls and two explicitly selected MOV DI buffer-address immediates.
Those immediate operands are individually checked as +10/+11 relative
to compiled Pad7044; no other immediate is excluded. File-address loads,
count one, nil result pushes and cleanup are literal. Tests
`-k menu_flag_write -k generated_interfaces` pass; locked full build
succeeds with the expected NE mismatch. No raw linked equality or verdict.

## 2026-11-12: menu flag deserialization at 16:3C6D

**Candidate 49 bytes; native 48 stored bytes plus one allocation zero.**
The native segment stores 15,517 bytes and allocates 15,518; the final
stored bytes are `CA 04`. The loader-supplied last zero completes `retf 4`.
This is a segment-allocation fact, separate from iterated data. No loader
was edited. The regression explicitly asserts those lengths and final
bytes before adding exactly one zero to a private image copy for decoding.
The physical native extent remains 48 and no 49-byte file match is claimed.

The two BlockRead calls are the inverse of 3C3C: flags $704E/$704F, count
one, nil result pointers and automatic IO checking disabled. The reviewed
shared System entry $0CB7 selects DOS $3F and returns far 14. All 49
logical body bytes agree outside two direct far calls and two buffer
address immediates checked relative to Pad7044 at +10/+11. The read and
generated-interface tests pass. Locked full build succeeds with the
expected NE mismatch. No linked equality or managed verdict was assigned.

## 2026-11-12: inclusive rectangle wrapper at 10:264D

**Candidate, complete 74 bytes.** The first/third and second/fourth signed
Integer endpoints select their respective minima through GFX 6:$0F53.
Extents are `Abs(A0-A2)+1` and `Abs(A1-A3)+1`, with native 16-bit
subtraction and absolute value preserved. All four words go to DARSTELL
10:$21F9. Native relocation-chain operands prove those three bindings.
The complete Min and 610-byte 21F9 bodies were already inspected; 21F9
still awaits recovery, but its four-slot far contract is established.

Both existing MAP source callers were checked before retyping the formals
as Integer; their four 16-bit argument slots are unchanged. The applied
source probe agrees over all 74 bytes except three direct far calls, with
no DS exclusions. Signed extensions, absolute-value sequence, constants
one and far cleanup eight are literal. Rectangle and generated-interface
tests pass; full program builds and NE comparison reports the expected
whole-image mismatch. No linked byte equality or managed verdict.

## 2026-11-12: broader native-test baseline verification

`make check` ran 155 tests in 115.5 seconds: eight failures and one skip.
Seven failures are native-layout assertions, beyond the single originally
announced keyboard baseline. A separate fresh build in ignored scratch
replaces all three lane Pascal units with their `main` versions; those
are the only Pascal files differing from main. The same five native tests
produce the same seven failing subtests against that baseline and the
current lane image. Kompass FormKeyDown uses DS:$5FCE in both, versus
native $6532. Removing only the new ABRECHNE/DataVal dependency in a
second scratch experiment also leaves that address unchanged. No shared
source or comparison exclusions were changed to mask these failures.

The eighth full-suite failure is generated status freshness, expected
because the coordinator requires STATUS.md/status.json to stay uncommitted.
All other tests, including every retained lane probe, pass. Baseline build
hashes, exact main/branch revisions and failing test identities are in
[[evidence/g10-baseline-check.json]]. This establishes the failures predate
the lane; it does not establish native data placement or resolve them.

## 2026-11-12: rounded bounded interpolation at 1:0EA1

**Candidate, complete 150 bytes.** Preserve signed indexing, two LongInt
inputs and `A0 + (((A1-A0)*Lower + Upper div 2) div Upper)` clamped to
0..100. Do not reassociate the divisions or add a zero-denominator guard.
Lower/Upper are pointer cells $4C6E/$4C72 inside MAP.Pad0D94, with
LongInt elements and four-byte stride. Native relocation chains resolve
the five calls to System 33:$14E1/$14A4 and GFX 6:$0F53/$0F19; these
callee implementations and return contracts were already reviewed.

The independent probe gives 57/57 shapes, F1 1.00 and no raw occurrence.
The applied-source probe agrees over all 150 bytes except three DS operands
and five far calls; both pointer cells are checked relative to G4C7E.
Generated near exposure and ten-byte cleanup are checked separately.
Rounded-bounds and ABI tests pass, as does the locked full build; NE
comparison still reports whole-image mismatch. No managed verdict.

## 2026-11-12: weighted bounds at 1:0DE9

**Candidate, complete 184 bytes.** Preserve
`(((Upper-Lower)*A0) + ((Lower*A0*A1) div 50)) div Upper`, then clamp
0..100. The index is signed; intermediate LongInt evaluation order and
the unguarded denominator are native behavior. The pointer cells share
the proven Pad0D94 view used by 0EA1. Native chains resolve the seven
calls to three System multiplications, two System divisions and the
GFX Min/Max helpers already reviewed.

Independent probe: 68/68 shapes, F1 1.00, zero raw occurrences. The
applied-source check agrees over all 184 bytes except four DS operands
and seven far calls, verifies Lower/Upper relative to G4C7E, and checks
generated near exposure/ten-byte cleanup independently. Weighted-bounds
and ABI tests pass. Locked full build succeeds with the expected NE
mismatch. No raw placement claim or managed byte verdict.

## 2026-11-12: percentage normalization at 1:0D10

**Candidate, complete 217 bytes.** Signed-index PercentLower/PercentUpper
roots are $4C76/$4C7A. Bounds 0/100 take the direct clamp branch; otherwise
clamp `(A0-PercentLower)*100 div (PercentUpper-PercentLower)` to 0..100.
Preserve the native multiplication/division order and unguarded denominator.
Both roots belong to the existing Pad0D94 view. All six native call-chain
operands resolve to the reviewed System arithmetic and GFX clamps.

Independent probe: 82/82 shapes, F1 1.00, zero raw occurrences. The
applied-source test agrees over all 217 bytes except five DS operands and
six direct far calls, verifies both pointer cells relative to G4C7E, and
checks generated near exposure/six-byte cleanup. Percentage-bounds and ABI
tests pass. Locked full build succeeds with the expected NE mismatch.
No linked equality or managed verdict is claimed.

## 2026-11-12: bounds-table release at 1:582F

**Candidate, complete 69 bytes.** Free the four pointers $4C6E/$4C72/
$4C76/$4C7A in that order with size $98 (152 bytes) each. All four native
call operands resolve to the reviewed 32-byte System $019C wrapper, with
pointer high/low and Word size payload followed by `retf 6`. These are
the roots used by 0D10/0DE9/0EA1; the matching allocator below confirms
38 four-byte elements per table. No extra storage or nulling was added.

Independent probe: 20/20 shapes, F1 1.00 and zero raw occurrences. The
applied-source test agrees over all 69 bytes except eight DS operands
and four far calls, checks all eight pointer words relative to G4C7E and
independently verifies generated far exposure. Bounds-release and ABI
tests pass; locked full build succeeds with the expected NE mismatch.
No raw linked equality or managed verdict.

## 2026-11-12: bounds allocation at 1:57DC

**Candidate, complete 83 bytes.** Allocate four $98-byte tables into
$4C6E/$4C72/$4C76/$4C7A in native order, call 55EE, then clear Word
$4A88 before LongInt $4A84. The scalar view stays inside MapShift22.
All four allocation edges resolve to System $0182. Its complete 26-byte
wrapper consumes a Word size and returns AX:DX with `retf 2`; the source
GetMem intrinsic emits those stores directly. The full 494-byte 55EE
body was inspected and its far/noarg contract is established, although
its text-file loader remains unrecovered. That loader iterates 0..37
for each four-byte table, independently confirming the 152-byte extent.

Independent probe: 26/26 shapes, F1 1.00, zero raw occurrences. The
applied-source test agrees over all 83 bytes except eleven DS operands
and five far calls, checks all eleven distinct root/scalar words relative
to G4C7E, and checks generated far exposure. Allocation and ABI tests
pass; locked full build succeeds with the expected NE mismatch. No
linked byte equality or managed verdict was assigned.

## 2026-11-12: random stored-pair update at 1:1A81

**Candidate, complete 105 bytes.** Select `Random(Count)+1` from six
stored four-byte pairs at receiver+$13, write a random Byte through
G5510 at that pair's coordinates using the Word at Sel10Board+$240 as
the range, then redraw the same coordinate with a 1x1 21F9 call. Two
cached receiver slots preserve the native eight-byte frame. The Word
at +$240 remains an address-based field, without invented meaning.
Both random edges resolve to the reviewed System $1D8C Word-range
wrapper; the final edge resolves to the reviewed four-slot far 21F9.

Independent probe: 34/34 shapes, F1 1.00, zero raw occurrences. The
applied-source test agrees over all 105 bytes except three DS operands
and three far calls, verifies each root relative to G4C8A and checks
generated near exposure. Random-pair and ABI tests pass; locked full
build succeeds with the expected NE mismatch. No linked equality or
managed byte verdict was assigned.

## 2026-11-12: weighted list mean and table boundary at 1:01D2

**Candidate, complete 181 executable bytes; catalog span 197.** Walk the
W6F0C list through cursor G4C7E, accumulating Byte +4 times Word +$352
and the sum of Word +$352, following the far link at +$360. Return
`(Weighted + CountTotal div 2) div CountTotal`, preserving the unguarded
zero-total case, signed LongInt operations and native 16-byte frame.

The executable ends with RET at $0286. Bytes $0287..$0296 are eight
Word jump targets consumed by the following procedure's explicit
`jmp word ptr cs:[bx+$287]`. All eight point to instruction boundaries
in 0297. The source reconstruction emits 181 executable bytes; it does
not claim equality for the catalog's 197-byte span or emit the following
procedure's table prematurely. No inventory extent or loader was changed.

Independent probe: 58/58 shapes, F1 1.00, candidate 181 bytes and zero
raw occurrences. The applied-source check compares every executable byte
except ten DS operands and three System arithmetic calls, and verifies
the four root/cursor words relative to G4C96. Generated near exposure
is checked independently. Six tests pass, including the existing list
fixtures affected by their expanded global declarations. Locked full
build succeeds with the expected NE mismatch. No managed byte verdict.

## 2026-11-12: successful-point insertion at 1:19EA

**Candidate 106 bytes versus native 104.** The cached receiver supplies
coordinates to near 1848. On success, forward the resulting pair and
board selector to DATEN 2:$11CD, increment count +$2B, then copy the
four-byte result into the indexed pair at +$13. The complete 98-byte
callee was reviewed: its coordinate words are BP+$A/BP+8, it returns
far 6, and it never reads the third argument at BP+6.

The existing three-Word source API inserts `xor ah,ah` after loading the
selector Byte. Native forwards the unchanged high byte; it is unobserved
because that entire argument is unused. The candidate keeps all native
used stack slots, the eight-byte frame and all field operations. Its only
extra instruction is that two-byte clear; the success branch displacement
grows by two. No out-of-lane declaration was edited to hide this gap.

The independent probe is 106 bytes with shape F1 0.99. The regression
constructs an explicit native-derived 106-byte expectation with exactly
the known insertion/branch adjustment and compares all candidate bytes
outside two verified DS operands and the one far call. The near 1848
operand remains literal by retaining its complete 418-byte body and the
169-byte 179F helper first. Both roots are checked relative to Map0.
Insertion and ABI tests pass; locked full build succeeds with the expected
NE mismatch. Delta 2 is recorded via Rebrew. No 104-byte match or verdict.
Next: coordinate the unused argument's source type if exact codegen is needed.

## 2026-11-12: pair-count reconciliation at 1:1AEA

**Candidate caller, complete 97 bytes.** Reconcile receiver count +$2B
to the Byte target by insertion/removal; if equal, Random(5) selects
conditional insertion below five, removal above zero, or update above
zero. Preserve unsigned gates, native case order, frame four and near
two-byte cleanup. All three owned helpers have established contracts and
retained bodies; the System random wrapper was reviewed previously.

The complete caller check compiles all actual helper bodies in native
order. Retained 19EA is two bytes longer and 1A52 three bytes longer,
so the two insertion-call displacements differ by -5 and two removal-call
displacements by -3; the update-call displacement remains literal. The
regression starts from the native 97 bytes and changes exactly those
four operands, then compares every candidate byte outside one DS operand
and one direct Random far call. It verifies the root against Map0 and
independently checks generated near exposure. No near operand is simply
masked or assigned a fabricated helper extent. This is a measured caller
with traced placement differences, not raw equality.

Count, insertion and ABI tests pass; the shared probe fixture retains
actual code for all five predecessor helpers. Locked full build succeeds
with the expected NE mismatch. No managed byte verdict was assigned.

## 2026-11-12: list pair maintenance at 1:1B4B

**Candidate, complete 172 bytes.** Walk W6F10 through G4C8A, invoke
maintenance only when Random(30)=0, and map signed word +$10 ranges
0..2/3..10/11..30/31..60/61..110/else to targets 0/1/2/3/4/5 for
near 1AEA. Reload the global cursor before following link +8 after
callbacks, preserving the native cached receiver scope and four-byte frame.

The applied-source probe agrees over all 172 bytes except ten DS
operands and the one System Random far call. All six near displacements
are literal by retaining the actual predecessor bodies, including the
97-byte 1AEA caller. The earlier helper gaps move 1AEA and this caller
together, so they do not affect these six displacements. All four
head/cursor words are verified relative to Map0, and generated far
exposure is checked separately. Six pair-family/ABI tests pass after
extending their shared fixture with the native list head. Locked full
build succeeds with the expected NE mismatch. No linked equality or
managed byte verdict was assigned.

## 2026-11-12: capped total and verified return bridge at 1:0C6E

**Candidate 172 bytes versus native 162.** Clamp total 0B0B(A0) nonnegative
through GFX 0EE7, add the signed delta 15:0191(A0)-15:057A(A0), and
preserve the native positive-delta MaxLongInt overflow test. Native
057A is a complete 38-byte Byte-to-LongInt table lookup with far cleanup
two; 0191's complete 84-byte LongInt-return body was reviewed earlier.
The existing SEG15 public declaration still calls 057A a procedure.

A packed callback view holds the existing `@Proc15_057A` entry as a
Byte-to-LongInt function. This changes no provider, adds no source
function or global, and needs no out-of-lane edit. Native result/base/
delta slots remain BP-4/-8/-12; one four-byte callback slot is added at
BP-16. Twelve initialization bytes materialize the existing far address,
and a three-byte indirect far call replaces the native five-byte direct
call: net ten additional code bytes and four stack bytes. The two-Word
address spelling is also 172 bytes; a direct record-cast call is rejected
by DCC Error 122, so the simpler single pointer assignment is retained.

The complete candidate is checked as a changed four-byte prologue, twelve
verified initialization bytes, the literal native 26-byte prefix, a
three-byte indirect call and literal native 127-byte suffix. Only the
three remaining direct far-call operands are excluded. The selector
fixup and matching offset identify the actual existing SEG15 entry; the
fixture deliberately retains its legacy procedure declaration. The full
50-byte GFX nonnegative clamp is also checked literally in the probe.
No stack-slot or branch differences are hidden. Generic byte_match's
prologue search misses this enlarged-frame candidate; its reported 0.23
closest-shape routine is unrelated and is not used as a result.

The same complete checks pass in a separate scratch build retaining the
actual generated ABRECHNE unit and unchanged siblings, with a
same-invocation map. [[evidence/g10-c6e-return-bridge.json]] records the
source/binary/map hashes, slots and real selector fixup. The production
context confirms the callback call remains far. Capped-total and ABI
tests pass; the ordinary locked full build succeeds with the expected
NE mismatch. Rebrew records delta 10, with no raw equality or verdict.
Next: replace the view by a direct call once the owning SEG15 declaration
is correctly typed; the source contract already unlocks callers now.

## 2026-11-12: balance predicate at 1:0002

**Candidate, complete 160 bytes.** Byte selector flags at G6F24+$7F
gate a Boolean result. Compare capped total 0C6E(A0) against the negated
LongInt at $64CE; selector one additionally requires GELD 13F1 item
$5E from G6F04 to be negative. The native 40-byte getter was reviewed:
ShortInt index, four-byte stride, field base $49, LongInt AX:DX return,
far cleanup six. Reuse MAP's typed G6F04 owner and explicitly view its
address as the public GELD pointer type. No duplicate storage is added.

Independent probe: 63/63 shapes, F1 1.00, zero raw occurrences. The
applied-source check agrees over all 160 bytes except six DS operands
and three direct far calls, verifies four distinct global cells relative
to G6F24, verifies the two total calls share one destination, and checks
the full 40-byte getter literally at its compiled fixup target. Signed
comparison order, LongInt negation, short circuiting and near cleanup
remain literal. Balance and generated-interface tests pass; locked full
build succeeds with the expected NE mismatch. No raw linked equality
or managed byte verdict was assigned.

## 2026-11-12: selected-object navigation at 16:017F

**Candidate 55 bytes versus native 51.** Preserve the signed selected-index
gate, load the selected object through $6FC0, then pass words +3/+5
and the P6532 receiver to DATWIN 4:$0787. The complete 85-byte callee
was already reviewed: two coordinate words followed by a four-byte
receiver, far cleanup eight. Its current source API exposes four Words.

Seg(P6532^)/Ofs(P6532^) materialize that same pointer twice, adding one
four-byte LES. No call or write intervenes between the two reads, and
both push the original segment/offset pair. The frame remains four
bytes and all field accesses/argument cleanup remain native. The gate
branch displacement grows by four. Independent probe: 55 bytes, shape
F1 0.97, zero raw occurrences.

The regression constructs the explicit 55-byte expectation from native
with exactly that LES insertion and branch adjustment. Every remaining
byte agrees outside six DS operands and one far call; all four distinct
cells are checked relative to P6532. Navigation and generated-interface
tests pass; locked full build succeeds with the expected NE mismatch.
Rebrew records delta four. No 51-byte match or verdict is claimed.
Next: the callee's typed pointer parameter can eliminate the reload.

## 2026-11-12: active selection update at 16:31ED

**Candidate 41 bytes versus native 41, with four reordered bytes.**
Flag G634C gates the two stored pairs, a four-byte local output point
and mode one passed to SEG15 2396. That complete 744-byte callee was
reviewed: four coordinate words, an output pointer and a mode word,
far cleanup fourteen; its Boolean return is unused here. Canonical
P6348 is viewed as two Word fields without allocating more storage.

The current seven-Word source API spells the output pointer through
Seg(Point)/Ofs(Point). It emits PUSH SS before LEA DI,[BP-4]; native
emits LEA then PUSH SS. BP and SS are stable across those operations,
so the same two argument words are pushed and DI has the same value
before its push. The four-byte frame and every used local remain native.
Independent probe: 41 bytes, F1 0.93, zero raw occurrences.

The full candidate regression starts from native and changes exactly
`8D 7E FC 16` to `16 8D 7E FC`; it compares all remaining bytes outside
five DS operands and one far call, verifies all five global cells against
G6344 and independently checks generated far exposure. Selection and
ABI tests pass; locked full build succeeds with the expected NE mismatch.
A zero size delta does not imply byte equality; the ordering gap is
recorded through Rebrew without a byte verdict. Next: a typed var-output
parameter at the owning callee can restore the native spelling.

## 2026-11-12: first board-copy handler at 1:15DD

**Candidate 268 bytes versus native 225, preserving every used native
stack slot.** Read the Byte level from MapTile1 at receiver words +3/+5,
treat $FF as zero, and compare with signed `(B15-1) div 20`. On the upper
branch DATEN 1F8F searches the 1x1 rectangle with radius ten and writes
two local Word outputs; a successful ANIM 2C04 copy increments the level.
The lower branch invokes 2C3B only below Level-1 and above zero.

The complete 337-byte 1F8F and 325-byte 20E0 sibling were reviewed: five
signed words, two Word output pointers, Word AX result, far cleanup $12.
The complete 55-byte 2C04 returns Boolean AL with far cleanup ten, although
its current owning declaration is a five-Word procedure. The full 239-byte
2C3B body confirms the existing Boolean/two-Word contract; its result is
unused here. A four-byte local view calls the same proven 2C04 entry with
the correct return contract without changing its owner.

The explicit saved receiver keeps native X/Y/level slots BP-2/-4/-6 and
receiver BP-10/-8. The callback occupies BP-14/-12, extending the frame
from ten to fourteen bytes. Twelve initializer bytes plus a three-byte
indirect call replacing five add ten code bytes; a three-byte pointer
capture difference and ten additional three-byte LES reloads add 33.
The resulting gap is 43 bytes. A natural with spelling is shorter at
235 bytes but moves the native cached receiver to BP-14/-12; it was
rejected under the native-slot requirement. Address-of capture is 269
bytes, one byte worse than the retained direct pointer capture. No
assembly or compiler-profile change was introduced.

The regression reconstructs the complete 268-byte expectation from the
225 native bytes using exactly those edits, recomputing relative branches
to the same native instruction targets. Only four DS operands and two
remaining direct far calls are excluded; all three distinct global cells
are checked against G4C8E. The callback selector/offset fixup identifies
the existing provider and the indirect call is verified far even under
the caller's near mode. All native used slots, field offsets and payloads
remain literal. Copy-handler and ABI tests pass; locked full build
succeeds with the expected NE mismatch. Delta 43 is recorded through
Rebrew, with no raw equality or byte verdict. Next: the owning Boolean
function declaration can remove the bridge and restore the native with
spelling without moving any native locals.

## 2026-11-13: second board-copy handler at 1:16BE

**Candidate 268 bytes versus native 225.** This sibling uses DATEN
20E0 rather than 1F8F; its complete native 325-byte body establishes
the same five-signed-word/two-output-pointer ABI with Word AX result
and far cleanup eighteen. Keep the distinct search call and the same
level normalization, signed threshold, copy Boolean and removal gates
as 15DD. The native X/Y/level/receiver slots stay BP-2/-4/-6/-10.

The candidate has the same explicit 43-byte bridge/capture/reload gap
and four-byte additional callback slot documented for 15DD. The complete
268-byte regression starts from this procedure's own 225 native bytes,
recomputes each branch to its original instruction target after the
known edits, verifies the existing ANIM provider through the selector
fixup, and checks three distinct global cells relative to G4C8E. Only
four DS operands and the two remaining direct far calls are excluded.
The indirect call is explicitly far under the near caller mode.

Second-handler and generated-interface tests pass. Locked full build
succeeds with the expected NE mismatch. Rebrew records delta 43; no
225-byte match, raw equality or managed byte verdict is claimed.

## 2026-11-13: selection snapshot at 16:3195

**Candidate, complete 88 bytes.** Reset the current point through BAUFEN
39B3, use the reversed-word GFX 1FC2 bounds wrapper, copy W605A/W605C
separately into G6344/G6346 and the two P6348 words, then set G634C and
store the two bounded board getters into bytes $704E/$704F. The complete
15-byte reset wrapper, 25-byte bounds wrapper and both 68-byte getters
were reviewed. GFX reverses its two Word parameters before the existing
signed bounds helper; preserve the caller's W605C/W605A order. The main
getters return Integer AX, truncated to Byte exactly as native.

Independent probe: 27/27 shapes, F1 1.00, zero raw occurrences. The
applied-source test agrees over all 88 bytes except seventeen DS operands
and four far calls, verifies all nine distinct global cells relative
to W605A, and checks generated far exposure independently. No new
storage or guessed initial data was added. Snapshot and ABI tests pass;
locked full build succeeds with the expected NE mismatch. No raw linked
equality or managed verdict was assigned.

The subsequent broad run completes 171 tests in 601.244 seconds with
the same seven independently reproduced native baseline failures plus
intentional status freshness; there are no new failing tests. Metadata
and all 23 asset-free form snapshots also pass their separate freshness
checks after make check stops at those expected failures.

## 2026-11-13: complete operand inventories in lane probes

Strengthened the shared anchor checker to require its declared global
set to equal every DS memory displacement in the reference body, and
to require every selected address-immediate site to exist. Repeated
uses of one field can no longer satisfy the count for an omitted field.
Added a regression for an uncovered native DS operand.

All 43 lane tests pass, including the new guard. This assertion-only
rerun reuses the 40 retained probe pairs after requiring each regenerated
fixture to be byte-identical to its saved BMATCHU compiler input; code
was not rebuilt for the test-only change. The preceding full and selected test runs
compiled those inputs freshly. No comparison exclusions were broadened.

`rebrew data list --json` has no annotated native data extents and no
G4DE2/G4CAE entries for this Pascal target. Its generic symbol inventory
does not establish those allocations. Local views continue to use the
canonical MAP definitions and explicit native access/extent evidence;
no data row, storage definition or data verdict was invented. The
iterated-DGROUP loader change remains outside this lane.

## 2026-11-13: accounting calibration text loader at 1:55EE

**Candidate, complete 494 bytes.** Assign the length-prefixed global
path plus `abrechne.dat`, reset a Text file, read 38 rows into each of
the four allocated LongInt vectors, read the two base values and their
difference, then two ten-value arrays and close. Preserve each explicit
line skip, the separate Read/ReadLn finalization, ShortInt indexing and
native disabled automatic IO checking. The runtime helpers were reviewed:
15CD/164C copy/append short strings while retaining the destination pointer,
0625 assigns the Text record, 06AC resets, 070B closes, 08EF reads through
the newline, and 0AA2 returns a LongInt while retaining the file pointer
for 095A/08EF finalization. No error-policy change was added.

The dynamic vectors have the proven 152-byte extents from 57DC/582F.
The packed arithmetic view occupies exactly the existing 3,156-byte
MapShift22 span. Counter aliases one existing byte. String[144] is a
read-only view over the existing G4DE2 header and 144 backing bytes;
it allocates no path buffer or duplicate global. The compiler supplies
the native 256-byte concat temporary below Text/I locals, giving the
full native 514-byte frame. This completes 57DC's previously unrecovered
loader dependency.

Independent byte_match result: 168/168 shapes, F1 1.00, 494-byte body,
zero raw occurrences. The applied-source check compares every body byte
except 26 DS operands, one path-address immediate and 27 direct far-call
operands, and checks all fifteen DS cells plus the path address relative
to G4CAE. The code-relative filename address is coupled to the actual
procedure's thirteen-byte prefix; all thirteen bytes match the native
short-string literal and PUSH CS remains literal. No other immediate or
branch is excluded. Generated far exposure is checked independently.

Loader and ABI tests pass in both retained contexts; locked full build
succeeds with the expected NE mismatch. No raw linked equality, data
verdict or managed function verdict was assigned.

## 2026-11-13: menu adjustment at 16:0235

Candidate 165 bytes versus native 135. Resolve DATEN 1D62 as a
LongInt-to-LongInt transform and 1AE2 as (LongInt, Byte):LongInt from
their complete native bodies. The latter's existing public declaration
is a three-Word procedure, so a local procedural view of that same entry
preserves the six-byte argument ABI and native result. It adds no callee
or storage definition. Modes zero/one rewrite field $12; other modes
rewrite $16 with the entry's kind byte. Signed index/limit gating and
subsequent 02D9 dispatch remain intact.

The 30-byte gap consists of ten bytes for the callback initialization,
indirect call and larger frame, seventeen for explicit pointer capture
and reloads, and three for widening the outer conditional. Native used
receiver slots BP-4/-2 remain literal. The complete native-derived
165-byte expectation checks all branch destinations, eight DS operands
covering all four global cells, two direct far calls and the callback's
actual NE fixup/provider. The existing-entry fixture pops six bytes.
Both probe contexts and generated-interface checks pass. Whole-program
build succeeds; NE comparison still differs. No raw byte match or managed
verdict is claimed.

## 2026-11-13: rendering table allocation at 10:2D4C

Recovered eleven GetMem calls into canonical MAP pointer roots, with
native sizes 792, 576, 76, 160, 180, 16, 16, 320, 432, 320 and 432,
followed by the existing 271B text loader. System 0182 returns the
allocated pointer in DX:AX; the compiler's GetMem intrinsic emits that
contract. The loader's complete 1,585-byte body confirms no parameters
and the table extents subsequently indexed through these roots.

The complete 172-byte retained probe agrees outside its 22 DS operands
and twelve direct far-call operands. Every root's low/high word is
checked relative to G667E; sizes, call order and far exposure remain
literal. Both contexts and the interface test pass. Locked whole build
succeeds with the expected NE mismatch. No raw linked match is claimed.

## 2026-11-13: rendering table release at 10:2DF8

Recovered the eleven matching FreeMem calls, preserving native release
order (nine small tables, then the two large tables), pointer values,
and all allocation sizes. No pointer is cleared after release, as in
the reference. System 019C's pointer/size contract was reviewed directly.
Complete 178-byte probes agree outside 22 DS operands and eleven direct
far-call operands; every pointer half is independently anchored to
G667E. Both contexts and the generated-interface check pass. Locked
whole build succeeds with the expected NE mismatch; no raw match or
managed verdict is claimed.

## 2026-11-13: terrain byte reader at 10:075E

Recovered the native Byte-returning function with two signed Integer
coordinates and four-byte far argument cleanup. Orientations zero
through three select the current cell, previous x, previous x/y or
previous y; the latter three preserve signed lower-bound checks. As
native, orientations outside this range do not initialize the result.
The orientation byte is an alias of existing PredPair[0], individually
cross-checked as zero in both encoded and expanded initialization;
Map0 supplies the existing 251-byte row grid. No data owner was added.

Complete 179-byte probes agree outside five DS operands, with both
global offsets checked relative to PredPair. All comparisons, stride,
stack slots and return bytes remain literal. Independent byte_match
reports 66/66 instruction shapes, F1 1.00, zero raw occurrences; fresh
applied-source probes verify the result in both build contexts. Interface
and whole-program build pass, with expected NE inequality. No raw linked
match or managed verdict is claimed.

## 2026-11-13: rendering calibration text at 10:271B

Recovered all eleven tables from `darstell.dat`: Byte grids 4x19,
4x40 and 4x45; two Integer grids 4x2; Integer grids 4x2x20,
4x2x27, 4x2x20 and 4x2x27; and Integer grids 3x11x12 and
3x8x12 with their native one-based dimensions. These agree exactly
with 2D4C/2DF8's allocation extents. Explicit Byte/Integer read locals
preserve the native read-finalization order before each table store.
Counters occupy the original stack slots, Text ends at BP-$108,
read locals at BP-$109/-$10C, and concat temporary gives frame524.
Native Eof checks skip a header line or Halt(0); IO checking remains
disabled. Runtime B47's Boolean/file-pointer contract and Halt's AX
exit-code store were inspected alongside the previously reviewed text
helpers. The global path is the same read-only existing-storage view
used by 55EE.

Independent byte_match: 564/564 shapes, F1 1.00, candidate1585,
zero raw occurrences. Applied-source tests compare all 1,585 bytes
outside eleven DS table operands, one path-address immediate and
71 direct far-call operands. Every table root and the path are checked
relative to G667E. The filename's code-relative address is coupled
to the actual procedure prefix, whose complete thirteen bytes match;
PUSH CS, every frame slot and every loop boundary remain literal.
Both contexts and the generated-interface test pass; locked full build
succeeds with expected NE inequality. No raw linked match is claimed.

Early scratch runs sharing byte_match's default tag were superseded
by uniquely named probes. The retained, applied-source test uses its
own tag and freshly compiles both contexts. A two-byte fixture-only
global alignment error was caught by the path check and corrected;
no comparison exclusion was broadened.

## 2026-11-13: accounting stream read at 1:539F

Recovered thirteen BlockRead operations on a var File: one mutable
header byte at $004C, mark2, tick4, three calibration LongInts,
two44-byte arrays, the existing384-byte span at $4AEE, then four
152-byte allocated vectors. Total payload is1,099 bytes. The native
System $0CB7/$0CBE common transfer body was reviewed, including its
file/buffer/count ABI. The source retains unchecked IO and omits a
transfer-result argument, as native. Existing MAP spans supply the
packed views; no storage is allocated or duplicated.

Complete289-byte probes agree outside four DS root operands, nine
buffer-address immediates and thirteen direct far-call operands. All
thirteen global addresses are independently checked relative to
MapShift22. Every payload count, pointer dereference and var File
stack offset remains literal. Fresh probes and interface checks pass;
whole build succeeds with expected NE inequality. Independent byte_match
reports147/147 shapes, F1 1.00, zero raw occurrences. No raw match or
managed verdict is claimed.

Upstream data limitation: current DataVal.Pair004C[0] initializes to2,
whereas expanded native DGROUP initializes DS:$004C to80. This body
correctly transfers that mutable byte and a successful read replaces
it; a failed initial read can retain the wrong upstream initializer.
The loader/storage repair belongs to G04. No constant replacement,
extra owner or data-correctness verdict was introduced here.

## 2026-11-13: accounting stream write at 1:54C0

Recovered the inverse thirteen BlockWrite calls with the same1,099-byte
layout established by539F. Each source buffer aliases its canonical
mutable storage; no copy, guessed header constant or new storage owner
was added. IO checking, var File passing and absence of a result-count
argument follow the native System transfer contract.

Independent byte_match reports147/147 shapes, F1 1.00, candidate289,
zero raw occurrences. Complete applied-source checks verify every byte
outside four DS operands, nine buffer-address immediates and thirteen
far-call operands; all thirteen data addresses are anchored to
MapShift22 and all counts remain literal. Fresh probe contexts,
interface check and whole build pass, with expected NE inequality.
No raw linked match or managed verdict is claimed.

The shared encoded/expanded initializer error at DS:$004C remains:
serializing the initial state before a load writes2 instead of native80.
This is an upstream data limitation, not grounds to replace a mutable
byte with a constant. G04 owns that loader/storage repair.

## 2026-11-13: cancellation predicate at 1:042B

Recovered the eight mode arms, preserving separate year tests and
separate balance/mark arms for modes0 and7. GFX6:03AC is the reviewed
21-byte Word getter at receiver+6, not a THINTERG entry. The two near
calls bind the previously recovered160-byte0002 predicate; a true
result marks receiver byte$80. Years are2017,2027 or2007 by native
mode. The mode byte is existing Pair006E[0], raw/logical initializer0.
Out-of-range modes preserve the native uninitialized local result.

The complete231-byte probe check covers every byte outside nine DS
operands and six direct far-call operands, after explicitly rebasing
and checking the two near-call targets and the CS jump-table address.
All eight prefix table words retain their native body-relative targets;
no code/table address is masked. All three global cells are anchored to
G6F24, and every far-call target's full21 bytes equal the reviewed native
getter. Fresh full-body/provider checks and generated-interface checks
pass in both contexts; whole build succeeds with expected NE inequality.
Independent byte_match reports87/89 agreeing shapes, F1 .98, because
the two calls to native address2 have differently formatted relocated
targets; the stricter coupled-target checks resolve those explicitly.
No raw linked match or managed verdict is claimed.

## 2026-11-13: completion predicate at 1:0297

Recovered eight native mode conditions: year2056; signed balance at
least50,000,000; GELD1345 total at least120,000; seven nonzero completion
bytes with byte$80 still zero; the0134/00A2 totals at least4,000;
GELD total at least12,000 with weighted mean above70; and signed year
at least2001 or balance at least1,000,000. The reviewed GELD1345 body
returns LongInt with a Byte and var-record argument (six-byte cleanup).
Canonical declarations and existing globals supply every call/view.
Out-of-range modes retain native undefined-result behavior.

Native executable extent is388 bytes ending at$041B. The catalog's
following16 bytes are042B's jump table, proven by all eight words
pointing inside042B and that body's CS dispatch operand. No inventory
or managed extent was changed. The preceding16-byte table at$0287
belongs to this predicate, as established when recovering01D2.

Complete388-byte probes agree outside thirteen DS operands and six
direct far-call operands after explicit near-target and CS-table rebases.
The three near targets bind complete verified146/158/181-byte providers;
all their DS operands and all four predicate cells are independently
anchored to G6F24. Every prefix-table word retains its native relative
arm target, and every threshold/comparison remains literal. Independent
byte_match reports142/142 shapes, F1 1.00, zero raw occurrences.
Fresh applied-source and interface tests pass in both contexts; whole
build succeeds with expected NE inequality. No raw match is claimed.

## 2026-11-13: redraw span prerequisite at 10:26C8

Replaced the prior placeholder-based body with the actual signed guard
(last>=0, first<=19), Max(first,0), Min(last,19), then the native near
0E68(first,last,0) entry. The old body tested the wrong endpoints,
used unsigned formals, called zero-return local math placeholders and
reversed the redraw arguments. No new provider was introduced.

The recovered0E68 contract is three Word arguments with near ret6.
Its old note ended in a period before near, which the generator's literal
marker did not recognize; the note now carries the required comma marker.
A regression checks both the native ending and private generated exposure.
Its4,943-byte body remains unrecovered; this is contract repair, not an
implementation or byte verdict for0E68.

Complete56-byte probes agree outside two math far-call operands after
explicitly rebasing the actual near target. Native signed guards, argument
order and third-argument zero remain literal. Independent byte_match
reports26/26 shapes, F1 1.00, zero raw occurrences. Fresh body/near-contract
and interface tests pass in both contexts; whole build succeeds with
expected NE inequality. No raw linked match is claimed.

## 2026-11-13: rectangle redraw bounds at 10:21F9

Recovered all four orientation arms in their native order0,2,1,3,
including distinct endpoint selection,19/25/26 transforms, repeated
single decrements, terrain maxima and the final range/span calls.
Seven Integer locals preserve every native slot in the14-byte frame.
Coordinates, dimensions and existing origin/bias words require signed
16-bit views: the initial mixed Word/Integer candidate promoted some
expressions to LongInt and emitted849 bytes. Signed views retain the
native16-bit wrapping calculations and produce610 bytes. No storage,
range guard or out-of-range orientation fallback was invented.

Reviewed complete callees: the66-byte near21B7 gate, signed56-byte
26C8 span, and178-byte GFX1FDB four-corner maximum. The corrected span
calls the actual still-unrecovered0E68 entry; no local zero-return
placeholder stands in for the native redraw provider.

Independent byte_match reports223/223 shapes, F1 1.00, candidate610,
zero raw occurrences. Complete applied-source checks cover all bytes
outside21 DS operands and nine direct far-call operands, with the near
gate displacement rebased to its complete literal66-byte provider.
All four caller global cells and all four terrain-provider Map0 uses
are anchored to W5530. Eight far destinations bind the reviewed178-byte
terrain provider; the final destination is the corrected56-byte span.
Fresh probes and generated-interface checks pass in both contexts;
whole build succeeds with expected NE inequality. No raw linked match
or verdict for the unrecovered0E68 body is claimed.

## 2026-11-13: published menu mouse move at 16:1E54

Recovered Tumenuform.BildMouseMove in the existing method override maps,
removing its unused free-procedure alias. With exactly the left-button
shift set, call the actual SEG24:13B0 slider entry and refresh on change.
Dragging additionally reads the cursor into receiver+$72F, then clamps
Left/Top to the screen bounds minus Width/Height using the native signed
arithmetic. Shift equality and membership tests remain distinct.

SEG24:13B0's reviewed583-byte body takes two coordinates, the control
pointer and descriptor pointer (retf12), and returns the descriptor's
+$3D Boolean in AL. Its legacy declaration is a six-Word procedure; a
local typed view of that same entry recovers the return contract. The
62-byte descriptor at receiver+$73A fits the existing private allocation.
The view adds four frame bytes, twelve initialization bytes and replaces
a five-byte call with three bytes: total11-byte gap, candidate207 versus
native196. No replacement callee or global storage was introduced; the
other unit's body remains unrecovered.

Complete207-byte native-derived checks cover all bytes outside two DS
operands and eight direct far-call operands, with the callback's actual
NE target and cleanup checked separately. All branches, receiver fields,
shift bits and parameter slots remain literal. Both global cells are
anchored in the probes and retain their two-byte separation in the real
unit. Expanded public relocation APIs verify the original and rebuilt
cursor call as USER ordinal17. Both34-byte stock window setters compare
literally to the reference. The test also resolves the real published
method table and verifies that entry, rather than an unbound free alias.

Both fresh probe contexts and the rebuilt executable pass these checks;
generated calling conventions and sixteen form-source checks pass.
Metadata1304 and all23 form snapshots are current. Whole build produces
321,792 bytes (193,781 code,29,546 data), with expected NE inequality.
The byte_match CLI's prologue heuristic selects the217-byte S+ version
at F1 .94; the retained S-207-byte body has the complete explicit11-byte
gap check described above. No raw linked equality or verdict is claimed.

The preceding unchanged8073431 tree completed185 discovered tests in
1,174.171 seconds: exactly the seven independently reproduced native
baseline failures plus intentional status freshness, and one skip. Its
asset-free receipt records that scope; interrupted earlier runs were
not counted as complete. The new handler has the fresh targeted checks
above, not a claim that this later tree reran that entire suite.

## 2026-11-13: secondary native analysis route

The Ghidra-backed artifact route rejects the original with
`unsupported NE executable in MZ image` before opening an analysis
session. No decompilation or load-image evidence was obtained through
that route, and no provider configuration or original bytes were changed.
Project NE disassembly and compiler probes remain the evidence source.

## 2026-11-13: published menu mouse release at 16:1F18

Recovered Tumenuform.BildMouseUp and removed its unbound free-procedure
alias. Call the actual SEG24:15F7 release entry, then the five item
handlers in native order, stopping on the first true result and refreshing
the control. Otherwise restore the saved Height only while dragging and
with the native byte$735 clear. Sender/Button/Shift remain unused as in
native; the event retains sixteen-byte far cleanup.

The previous candidate modeled item+$9 as a four-byte far pointer. Native
reads a two-byte offset and calls a far function stored at DS:[offset+$20].
TItem16 now declares that Word and grows its opaque remainder by two,
preserving the proven278-byte stride and all five item positions. Explicit
Ptr(DSeg,offset) views preserve the native address space without inventing
virtual targets. No other unit references these view types or the removed
alias. Other public helper exports were left intact because external uses
exist. No loader, dispatch data or storage allocation was changed.

SEG24:15F7's reviewed804-byte body returns its descriptor+$3D Boolean
and pops twelve bytes. Its legacy six-Word declaration requires a local
return view of the same entry. The354-byte candidate versus native275
has79 extra bytes: eleven for the callback/frame, five13-byte DS views,
and three for one widened branch. Full native-derived checks account
for every byte outside two direct far-call operands; every branch,
parameter, receiver offset, word load and DS-to-ES selection is literal.
The callback target/cleanup and the complete34-byte stock Height setter
are checked separately. Indirect target contents remain runtime data.

Fresh probes and the actual published method entry pass the354-byte
check. The207-byte mouse-move method and generated conventions pass again
after the shared type correction; sixteen form checks, metadata1304 and
all23 form snapshots pass. Whole build produces322,304 bytes, code194,135
and data29,546, with expected NE inequality. The CLI heuristic selects
the364-byte S+ candidate at F1 .74; the retained S-354-byte candidate has
the complete explicit gap check. No raw linked equality or byte verdict
is claimed. The external SEG24 body remains unrecovered in this checkout.

A bounded Rizin metadata attempt also exceeded its20-second limit without
returning metadata. It supplies no additional analysis evidence; neither
that timeout nor the rejected Ghidra route is treated as an absent body.

## 2026-11-13: menu selector repaint at 16:0BFB

Recovered the eleven-icon repaint, the skipped source icon after index6,
restoration of the title region, underscore-separated title construction,
active-icon highlight, scroll-value reset and actual02D9 dispatch. The
native contract is one signed Word-sized command with near ret2.
Existing MAP roots supply both bitmaps, menu image/backup bitmap, player
name pointer and eleven256-byte text slots (the proven$B00 allocation).
Graphics.TBitmap is qualified to avoid WinTypes' unrelated bitmap record.
No storage or replacement drawing provider was added.

GFX0465's92-byte body accepts a Byte and writes a ShortString through
its hidden result pointer at BP+8 while popping only two bytes. Its
legacy procedure declaration needs a local typed return view. GFX23D3's
String-copy prologue and retf20 confirm the existing painter declaration.
Native code uses the literal underscore, not a space. I and SourceDC
keep BP-2/-4; the four-byte view moves only the compiler's concat buffer
from BP-$104 to BP-$108. The complete666-byte candidate versus native656
has ten added code bytes for initialization and indirect calling. The
buffer shift and all branch adjustments are checked explicitly.

Complete native-derived probes cover all666 bytes outside fifteen DS
operands and thirty direct far-call operands. All five global cells are
anchored to G6FB4. Both code-relative underscore references are coupled to
the actual two-byte prefix, the callback's real target/pop2 is checked,
and every payload, source/destination coordinate and remaining local slot
is literal. Both fresh contexts and generated return-convention checks
pass; whole build succeeds with expected NE inequality. This private
procedure remains unlinked until its caller is recovered. No raw linked
match or managed verdict is claimed.

The direct procedural cast call TName16(@Proc6_0465)(...) was tested and
rejected by Delphi1 with Error122 (invalid variable reference), so it does
not remove the stack view. An explicit named concat buffer instead emitted
709 bytes and a520-byte frame; the retained natural argument expression
emits666/frame264. The CLI's prologue-filtered search selects an unrelated
351-byte library body, so that heuristic result is not attributed to this
candidate. The dedicated complete-body probes select the actual666-byte
procedure. No interpretation of uninitialized out-of-range label results
is promoted into a behavioral proof.

## 2026-11-13: published menu mouse press at 16:1C3B

Recovered the actual BildMouseDown binding and removed its unused free
alias. Clear the drag flag, require the native left-button shift bit,
handle tab/list coordinates with signed arithmetic, invoke the scrollbar
and five item press slots, then implement title-bar dragging and the
stored double-click/height transition. Tab and list checks remain
independent; inclusive pixel bounds, the skipped mode7 and the native
LongInt scroll addition/truncated selected index are preserved.

The reviewed973-byte SEG24:0FE3 entry takes twelve argument bytes and
returns its descriptor+$3D Boolean; a typed view binds that actual entry.
The existing dispatch view now includes the known press slot at+$1C,
retaining the release slot at+$20,36-byte view and278-byte item stride.
No indirect target identity or dispatch-data initializer was invented.

Complete616-byte probes versus native537 account for the79-byte gap:
callback/frame11, five DS-pointer views65 and one widened branch3.
Every byte outside six DS operands and six direct far-call operands is
checked after explicitly rebasing the real near repaint target. Both
global cells, all receiver/parameter offsets, shift flags and branch
destinations are checked. Cursor import USER17 and the literal34-byte
Height setter are verified. The actual rebuilt published entry also
binds and fully checks the previously private666-byte repaint provider,
including its filename-independent underscore prefix and return view.

Five fresh targeted tests pass across both probe contexts and rebuilt
entries, including both earlier mouse handlers, the repaint and return
conventions. Sixteen form checks, metadata1304 and23 form snapshots pass.
Whole build produces325,376 bytes (196,897 code,29,546 data), still NE
unequal. CLI prologue selection reports626/S+ at F1 .85; the retained
S-616 candidate has the complete explicit gap check above. No raw linked
match or managed verdict is claimed.

## 2026-11-13: menu hide wrapper at 16:0E92

Replaced the local no-op alias with TForm.Hide. Native17-byte wrapper
passes its far pointer unchanged and pops four argument bytes. Complete
probe bodies agree outside the direct far-call operands; the wrapper's
actual relocation resolves to the reviewed19-byte Forms30:56CE provider,
including its literal false visibility argument. This distinguishes Hide
from the similar Show wrapper without inventing a provider. Whole build
succeeds with expected NE inequality. No raw linked match is claimed.

## 2026-11-13: published menu keyboard handler at 16:202B

Recovered the actual FormKeyDown binding and removed its unused free
alias. Preserve shift gating, Escape/Space hide, reset and +/- actions,
skipping mode7 during left/right cycling, up/down selection and scroll
updates, Return dispatch and Alt-F4's Key=$FF write. Up/down redraw takes
the selected index, as native bytes require. The global menu scroll
receiver remains distinct from Self. Index-minus11 and limit-minus11
subtract at sixteen bits before LongInt conversion.

Dispatch views add the evidenced action+$8 and update+$14 slots while
preserving36-byte view and278-byte item stride. Four item views add52
code bytes, two global descriptor views add28 and a widened branch adds3:
the retained730-byte body versus native647 is checked completely outside
four global cells and fourteen direct far-call operands. All six near
calls bind the real repaint provider; every DS operand is anchored and
all BP/ES fields, shift flags, key constants and branch targets stay
literal. The rebuilt published entry also checks the actual17-byte Hide
wrapper and literal58-byte signed LongInt minimum provider. Both fresh
probe contexts and rebuilt entry pass. The three mouse handlers still
pass after the shared view change; sixteen form checks and23 snapshots
pass. Whole build succeeds with expected NE inequality; no raw linked
match or managed verdict is claimed.

## 2026-11-13: menu mode and axis predicate at 16:2831

Recovered the Boolean return and original two coordinate words. The
423-byte candidate preserves all140 instructions, eight map reads,
unsigned mode ranges and signed tile threshold. The three callees' own
68-byte native bodies establish Integer coordinates/results,251-byte
row strides and the FF/2/10 out-of-range sentinels. Existing shared map
getters provide those contracts. The mutable mode uses byte10 of the
existing Pad7044 allocation; no new storage is created.

Both fresh probes check the complete423-byte body outside its sixteen
DS operand sites and eight direct far-call operands. Every DS operand
is anchored to6344, including mode704E and axis6346. Boolean comparisons
retain their explicit native true/false branches; direct comparison
assignment was rejected because it emitted different instructions. Return
convention checks and whole build pass. No raw linked equality or new
managed byte verdict is claimed.

## 2026-11-13: single-tile terrain visibility at 10:245B

Recovered the Boolean result and signed two-coordinate contract. Four
orientation branches preserve the seven Integer locals,16-byte frame,
native duplicated terrain reads and final explicit true/false range
check. No values are invented for the native out-of-range orientation
path. The existing signed origin/bias views and actual near21B7 helper
are reused.

Both fresh probe contexts check all498 bytes outside21 DS operand sites
and eight direct far-call operands after explicitly rebasing the one
near call. All four global cells are anchored to5530. Each terrain call
binds the native-derived178-byte provider; all four Map0 references in
that provider are separately anchored. The complete66-byte range helper
is literal. Return-convention checks and whole build pass; no raw linked
match or managed byte verdict is claimed.

## 2026-11-13: expiry traversal at 1:5212

Recovered the245-byte near procedure with an unused two-byte static-link
slot, two far-pointer locals and signed count/viewport comparisons. Save
the next node before callbacks, decrement its count, dismiss an overlapping
active viewport and call the actual node removal provider. The13-byte
node view describes accessed fields, not an allocation-size claim. The
descriptor view preserves16-byte stride without asserting a table extent.

Expanded native selector fixups at52E7/52F2 identify KOMPASS7:1EE0 and
SEG15:203D. Their own51/315-byte bodies and retf4 establish pointer and
two-word physical contracts. These are far providers, not nested entries
inside the large accounting procedure; interpreting their offsets without
the selector relocations would be wrong. Existing declarations suffice.

Both fresh contexts check all245 bytes outside ten DS operand sites and
two direct far-call operands. Every DS site is anchored to6F08, covering
the descriptor root54F2, viewport65FC and both node-root words. All node,
viewport, descriptor and BP offsets remain literal. CLI measures75/75
instructions, F1 1.00; calling-convention checks and whole build pass.
No raw linked match or managed byte verdict is claimed.

## 2026-11-13: calendar-driven accounting dispatch at 1:5307

Recovered mark-change expiry and the alternate LongInt tick path with
its exact calendar gates, resets and near dispatch. Reuse the stream
view already checked by539F/54C0. The still-empty1BF7 implementation
header now retains its declared Word argument and native near ret2;
this is an ABI correction, not a recovery claim for that large body.

The153-byte candidate versus native152 replaces one PUSH BP with PUSH0.
The5212 callee's complete native body never reads that static-link word,
so zero preserves its behavior without inventing a capture. All other
bytes outside four global cells and five direct far-call operands are
checked after explicitly rebasing four actual near destinations. Both
fresh probes bind the recovered245-byte expiry provider and anchor every
DS operand to the existing stream root. Signed LongInt comparisons,
carry increment and Byte calendar tests remain literal. CLI measures
55/56 agreeing shapes, F1 .98; the one-byte gap is explicitly checked.
Generated calling conventions and whole build pass. No raw linked match
or managed byte verdict is claimed.

## 2026-11-13: logical coordinate owner also blocks 10:0074

Claim and confidence: the208-byte blit at10:0074..0144 uses the same
logical DS12C0 coordinate pairs as the withdrawn10:0002 body. The special
index23 path copies640 by25 pixels; other indices copy25 by25 at the
coordinate-table origin. This binding is concretely blocked by the
shared iterated-DGROUP decoding defect, not by an unresolved callee ABI.

Inputs: original/holiday.exe, with the same reference SHA-256 as the
10:0002 logical-coordinate finding above; unchanged Proc10_0074 stub in
src/main/DARSTELL.PAS at a26a07e; Delphi1 Docker profile with S-/R-/I-.
Evidence: the full native body is retained in .scratch/lane-10-0074.asm.
Its bitmap600A, source DC604A, target DC5FE2 and main-image180 accesses
are explicit. Canvas/handle providers28:56AC,28:1F2E and27:0E60 were read
for0002; the imported GDI34 BitBlt uses its ten-word argument contract
and SRCCOPY00CC0020. No replacement drawing provider is needed.

The logical table starts with0,24,25,49,50,74; its encoded-stream bytes
are different. The generated DataVal still owns the encoded stream and
cannot supply this interior view correctly. A256-entry allocation is
not established by a byte-sized index. No candidate is retained against
that false owner. After the coordinator integrates G04's loader repair,
regenerate DataVal and bind an unallocated point-table view to its logical
backing, then rerun complete208-byte probes and the real build.

## 2026-11-13: menu text loader at 16:1141

Recovered eleven line reads from the mutable path view over the existing
23-byte AuktionTxt owner plus the native nine-character umenu.txt name.
The four-byte receiver argument is unused but its cleanup is preserved.
Each ReadLn fills a local255-character ShortString before copying it into
the pointed menu text table. A direct read into each far table element
was rejected because it omitted the native temporary and copy sequence.
Native I- mode, line-finalization order and Close are retained.

Both fresh contexts check the complete602-byte body outside eleven text
root displacements, one path-address immediate and38 direct stock runtime
call operands. The ten-byte filename prefix is literal and its CS pointer
is separately rebased and coupled. Every DS reference is anchored to4E74;
all Text, read-buffer and concat-buffer BP offsets in frame768 are literal.
The stock string-read entry33:0A31 was read through its retf6; it fills the
passed string buffer, leaving the file argument for line finalization.
CLI measures223/223 instructions at F1 1.00. Return conventions and whole
build pass; no raw linked match or managed byte verdict is claimed.

## 2026-11-13: calibration stream write at 10:2EAA

Recovered thirty BlockWrite transfers in native order: the first nine
allocated tables, thirteen Word scalars, six Byte scalars and two larger
allocated tables. Counts sum to3352 records. The var File argument keeps
four-byte cleanup; I- preserves the native unchecked I/O behavior.
Existing MAP fields and allocation roots are reused without storage or
loader changes.

Both fresh contexts check the complete656-byte caller outside eleven
DS root displacements, nineteen scalar-address immediates and thirty
far-call operands. Every global operand is anchored to667E; all counts,
parameter accesses and null result pointers are literal. All thirty
calls resolve to the actual stock write entry, whose97-byte shared-tail
body is separately checked with only its IOResult cells excluded. Its
literal B3 40 mode selects DOS write; B3 3F belongs to the read entry.
The shared native body was read through INT21 and retf14. This rejects
an accidentally swapped read/write operation despite masked call operands.
Calling conventions and whole build pass. No raw linked equality or new
managed byte verdict is claimed.

## 2026-11-13: calibration stream read at 10:313A

Recovered the inverse thirty-transfer BlockRead sequence with the same
3352-record count sum, eleven allocation roots and nineteen scalar
addresses as2EAA. Keep the actual var File argument and I- mode.
Both fresh probes check all656 caller bytes outside the thirty direct
far-call operands and thirty global address/displacement operands; every
global is anchored to667E. All sizes, order, parameter slots and null
result pointers remain literal.

All thirty calls bind the real stock read entry with its literal B3 3F
DOS mode. The104-byte entry/shared-tail span, including the adjacent
write entry and common retf14 implementation, is checked separately with
only IOResult cells excluded. B3 40 is rejected as the wrong entry.
CLI measures334/334 shapes at F1 1.00. Return conventions and whole build
pass; no raw linked equality or new managed byte verdict is claimed.

## 2026-11-13: shared logical data blocks score submission at 1:0512

Claim and confidence: the199-byte near body at1:0512..05D9 has resolved
call contracts, but its title and initial submission flag still bind to
incorrect encoded DGROUP bytes. Keep the stub until the shared loader
repair supplies the logical backing. No score/reporting behavior is
claimed from a mismatched initializer.

Inputs: original SHA-256
dfdfe07f7cc34cc1717c1a1419f2ab773a13d074e8bbcb0d33659c3e6575dd07;
Proc1_0512 in src/main/ABRECHNE.PAS at1efc2fc; Delphi1 Docker profile.
The complete caller is .scratch/lane-1-0512.asm. Own-body review resolved
DATEN2:0FAA(Byte):LongInt (383 bytes), GFX6:11A0(LongInt):ShortString
(570), HIGHSCOR8:1BDF(three value Strings,LongInt,Pointer), retf20 (200),
and SCHLUSS13:1016(Pointer), retf4 (798). SysUtils32:1142 returns Date
as Double and32:1808 consumes that Double and writes a hidden String
result. The actual0297/042B predicates and0C6E balance function are
already recovered. This is not a missing-signature blocker.

Evidence: .scratch/0512-logical-check.json records11641 encoded versus
19074 logical bytes. At DS0071 the encoded initializer is9 versus logical0;
at DS0A02 the logical eight-byte ShortString is length7 plus Holiday,
while the encoded stream contains unrelated bytes. The caller gates on
0071 and passes0A02 directly to the value-String report argument. Forcing
a literal or guessing an interior owner would conceal that discrepancy.

Next action: after G04's coordinator-owned iterated-data repair is
integrated, regenerate DataVal and bind the logical title/flag views.
Then implement the already-resolved return views, measure the complete
caller and retain a candidate only with correct operand identities.

## 2026-11-13: menu presentation at 16:0EA8

Recovered initialization, signed centering, background copy, six object
paint calls, six text regions, selected-mode redraw and actual Form.Show.
A far var record receiver preserves native DI liveness: the initial value-
pointer candidate was760 bytes; the retained candidate is733 versus655.
The only78 added bytes are six explicit DS-relative dispatch views.
Native frame256, all String temporaries, parameter offsets and call order
are preserved. The existing outer view now names width22, height24 and
bitmap736 without changing its layout. The still-empty145F header is
corrected to its evidenced four-byte receiver, not claimed recovered.

Logical DGROUP plus expanded selector chains, cross-checked against145F's
six VMT arguments, show all six paint slots target24:00BA. Its own42-byte
body confirms retf8. This scratch analysis uses expanded logical bytes;
it neither repairs the shared loader nor interprets encoded offsets as
logical addresses. The receipt is .scratch/menu-vmt-logical.json.

Both fresh probes check all733 bytes outside thirteen DS operand sites
and24 direct far-call operands, with all six global cells anchored to54FC.
The five-byte literal prefix (length2 plus _%, length1 plus _) and all
four CS references are separately coupled. The actual near repaint target
is explicitly rebased. The linked203-byte canvas Draw and29-byte Show
providers are checked outside their direct far calls; Left/Top setters
remain literal34-byte bodies. The image Canvas getter has its native
22-byte prefix and four-byte cleanup checked, not a whole-body claim.
Whole build and generated calling conventions pass. No raw linked match
or new managed byte verdict is claimed.

All four published mouse/keyboard checks and sixteen form checks pass
with this shared view. Three probe fixtures now import Graphics for the
named bitmap field; their fresh complete-body checks pass after that
fixture dependency update. The actual MENU unit already imports Graphics.

## 2026-11-13: menu initialization and source VMTs at 16:145F

Recovered the1,733-byte initializer as a1,727-byte candidate with the
native256-byte String frame. Allocate2,816 text bytes and2,004 entry
bytes, load all sixteen bitmap resources in order, initialize the inline
scrollbar and five buttons, reset both native LongInt fields, size form
and image to320 and retain the repeated signed centering. The196-byte
filename/empty-string prefix and all references are checked literally.
The outer view now describes fifteen bitmap pointers and the complete
62-byte scrollbar while retaining the native778h extent. Existing text,
entry, path and shared-bitmap owners are reused as views.

Six symbolic typed constants reconstruct the native old-object VMT span:
one40-byte scrollbar row and five36-byte button rows,220 bytes total.
Size/negative-size fields derive from the62/278-byte views; the two zero
metadata words remain explicitly reserved. Every method pointer names its
actual existing exported provider. The source stores no native selectors
or copied table blob. MENU is the declaration owner of these six rows.
The eight extra constructor-pointer bytes are compiler-support literals,
not additional native game globals or measured data coverage.

Own-body evidence resolves SEG24:09EB (257 bytes, retf38) and083B (144,
retf28), including the value-String and hidden VMT-word arguments. The
source uses typed constant call views for their legacy declarations.
Six four-byte indirect calls replace five-byte direct calls, accounting
for the six-byte code reduction. Six equivalent VMT argument pairs use
DI instead of AX; System33:0468's inspected nonnull-self path reads the
VMT from BP+A and overwrites AX, so no incoming AX contract is lost.
The0E8B no-op header now accepts its evidenced pointer; its literal7-byte
body remains unchanged. The presentation caller uses the matching var
receiver contract, preserving its existing733-byte result.

Fresh complete-body checks cover both compiler contexts, every native
global operand (ten displacements plus eighteen address immediates), all
43 game VMT targets, both constructor bridge bindings and every physical
callee cleanup. Frozen table contracts are tied to the reference SHA-256
and the expanded-logical receipt, rather than the broken encoded loader
view. All sixteen Bitmap constructor calls bind the actual code VMT's
constructor; the code-segment metadata identifies TBitmap and22-byte
instances. Each selector relocation is checked independently before its
chain operand is rebased. Full caller bytes are checked after only the
explicit call/register/address transformations above and normal operand
exclusions. CLI measures647/665 agreeing shapes, F1 .97.

Four targeted checks and all four published event checks pass, along with
sixteen form checks,23 snapshots and metadata1304. Whole build succeeds;
this initializer is still unlinked in the current main image, and no root
was invented to retain it. No raw linked equality or managed byte/data
verdict is claimed.

## 2026-11-13 - menu painting emits native virtual dispatch

MENU16:0EA8 now emits655 bytes, equal to the native extent, after using
an old-object call view with the same nine-byte prefix as the existing
HAUS/OPTION dispatch views. No instance or VMT of this support type is
constructed. Six Slot2 calls preserve the literal VMT offset0C and the
native Self/Control stack order. Both probe contexts lose exactly78 code
bytes and zero initialized-data bytes against the preceding spelling.

Complete-body checks now agree outside verified global/call operands,
four rebased CS string references and the actual near0BFB displacement.
All24 direct far providers, six global cells and thirteen DS operand
sites remain checked. CLI shape agreement is226/226, F1 1.00. This is
normalized agreement, not raw linked equality or a managed byte verdict;
the main image still does not retain this routine.

The checker now distinguishes register-based virtual calls from absolute
DS references: their slot displacements are never masked as globals.
A negative control changes native slot0C to14 and must reject the body.
All71 lane checks pass in four independent groups (68.824 seconds).

## 2026-11-13 - accounting owner-period expiry

ABRECHNE1:4F64 now emits684 versus native686 bytes, preserving frame6,
two global cursor loops, signed year modulo, owner1 negative cost transfers,
state127 updates and option0/1/2 reserve additions100000/50000/10000.
The node fields are Kind0, signed coordinates3/5, State7 and next pointer8.
Cursor advancement reloads the global after callbacks as the native does.

Own-body evidence resolves GELD14:269D112/ret4,2B1141/ret6,141957/ret10
and SEG15:01E7639/ret6; expanded selector fixups bind all twelve calls.
The existing SEG15 declaration is viewed as LongInt amount plus Byte owner
through a static typed constant. Its two four-byte indirect calls replace
five-byte direct calls, explaining the entire two-byte code reduction;
the pointer contributes four support-data bytes. No new native global is
allocated for any data view. Full checks bind all callees and51 native DS
operand sites in both contexts, and compare the complete body with the
explicit call/branch rebases. CLI agrees235/237 shapes, F1 .99. Calling
conventions and the calendar caller checks pass; whole build succeeds.
No raw linked equality or new byte verdict is claimed.

The period Byte table at logical DS1333 is a view at offset69 in existing
DataVal.PadData1200_00CA. Logical owners0..8 contain0,0,1,1,1,1,1,1,1;
the current encoded-source owner instead contains29,1,176,36,157,22,184,36,26.
This is the shared iterated-DGROUP initialization gap, not an unknown type
or missing allocation. The procedure reads the canonical owner faithfully;
it does not replace the data or force assumed constants. Whole-game initial
period behavior remains dependent on the loader/data fix owned elsewhere.

## 2026-11-13 - weighted accounting state update

ABRECHNE1:0F37..15DD now emits1702 bytes, equal to native, with frame236
and near ret4. The nullable receiver view retains signed weighted category
averages, two44-byte accumulator rows, three44-byte temporary row copies,
and the exact nested percentage normalization order. Native behavior is
preserved where the per-group loop overwrites PercentF repeatedly and
where the final calculation reads original receiver rows rather than the
redistributed copies. These observations are not silently corrected.

The category Byte view at logical DS1341 uses offset77 of the existing
DataVal.PadData1200_00CA owner. Logical entries0..8 are0,0,1,1,2,2,2,3,1.
Initial table contents remain subject to the shared iterated-data repair;
the body does not allocate or reset that table. Kind descriptors use the
actual20-byte stride, signed weight6 and category WordA through G7372.
Global cursor4C86 is advanced from its current value after callbacks.

Own-body review of SEG15:0780 (306 bytes, ret4) establishes its44-byte row
redistribution contract. Record assignment selects the native24-byte
System copy provider; explicit Move instead selected a different36-byte
overlap-aware stock provider and was discarded. Complete checks cover
all1702 caller bytes after checked rebases of23 near0D10/0DE9 calls,
all28 far bindings and every DS operand at1341/4C86/4C88/7372.
Stock arithmetic providers are checked over their full61/166-byte spans,
including CPU-cell identity and the actual rebased error path/CS table.
Both compiler contexts pass, as do interface conventions. CLI measures
576/576 instruction shapes, F1 1.00; whole build succeeds. This routine
remains unlinked in main. No raw linked equality or new verdict is claimed.

## 2026-11-13 - redraw helpers use their real near callee

DARSTELL10:2697 (23 bytes),26AE (26) and2700 (14) now call actual
near0E68, replacing the unrelated far StubE68 placeholder. Own bytes prove
near ret6 at0E68's canonical end21B7 and the wrappers' far ret2/ret2/ret0.
Both displacement helpers accept Integer, preserving native signed JLE
rather than the former unsigned test. Each complete probe body agrees
literally after the one checked near-call displacement is rebound; no
operand masking is needed. CLI measures10/10,12/12 and8/8 instruction
shapes, F1 1.00. Whole builds and generated return-convention checks pass.
No raw linked equality or new byte verdict is claimed.

## 2026-11-13 - rotated viewport scrolling

DARSTELL10:0144..075E emits1562 bytes and573 instructions, equal to the
native extent and shape count (F1 1.00). Signed X/Y parameters preserve
four rotation cases, axis-only/absolute-distance gates, the dirty redraw
override, fifteen BitBlt transfers and the final positive-X full-redraw
branch in rotation3. The source retains native32/16-pixel arithmetic and
$00CC0020 ROP without folding the two decrements in redraw bounds.

Dimensions12BC/12BE are two signed Word views within Pair12AA at offset$12;
no cross-allocation view is used. Logical initial dimensions are624/405,
also explicitly established by the existing native early initializer.
Dirty133E is a Byte at offset74 in PadData1200_00CA; its logical initial0
still belongs to the shared data-initialization issue. The mutable owner
is read and cleared faithfully. P6532.image184 and W5FE2 are existing MAP
owners. WinProcs is added only to DARSTELL's implementation imports.

Complete checks compare both probe bodies outside verified call/global
operands, bind all six global cells by anchor, and verify52 physical far
bindings:15 GDI ordinal34 imports,8 image Canvas getters,8 Canvas.Handle
getters,8 range redraws,3 positive shifts,4 negative shifts and6 full
redraws. The Handle getter's complete45-byte normalized body and image
getter entry22/tail4 are checked separately. Native cleanup and generated
interfaces pass. Whole build succeeds; main still omits this unreferenced
routine. No raw linked equality or new byte verdict is claimed.

## 2026-11-13 - menu list rows and selected cost

MENU16:02D9..0BE9 now emits2316 versus native2320 bytes, preserving its
274-byte frame and unused initial Word store. It filters both linked lists
by owner1 and descriptor category, retains the native501-entry capacity
and twelve-row viewport, updates scrollbar LongInt28, draws names and two
percentage atlases, formats balances and displays the selected cost.
Signed Integer versus Byte arithmetic is retained separately, including
the second list's16-bit percent-minus-one division. No extra bounds or
zero-divisor guards are invented. Source still permits the native negative
selected index when the last-index comparison permits it.

The four-byte native table at logical DS337C is two Words9/7, immediately
after the already-reconstructed menu VMT rows. A skip-data disassembly
scan found only eight reads, all in02D9, indexed by Boolean selection;
no writes or interior references appeared. MENU owns the reconstructed
Pascal Boolean-indexed constant; the incomplete encoded DataVal ends at
2D79 and has no overlapping source owner here. Both compiled copies are
checked literally as09000700. This is source reconstruction, not a new
data verdict or raw placement claim.

Own-body review proves GFX6:13DA is String(LongInt),62 bytes/ret4, and
SysUtils32:0764 is the49-byte IntToStr with its hidden String result.
GFX11A0's previously reviewed String return is used through the same
static call-view type. Four four-byte indirect calls replace five-byte
calls, explaining the entire four-byte code gap; their two pointers add
eight support-data bytes. All actual bridge targets and cleanups are
checked. Existing GFX declarations and other units are unchanged.

Complete native-derived checks cover both2316-byte bodies,13 global cells,
eight literal color reads,74 direct far sites and the literal scrollbar
virtual slot14. The full Handle and IntToStr bodies, arithmetic providers,
error paths and the explicit CS/branch rebases are checked separately;
image/bitmap getter entry checks are bounded, not full-provider verdicts.
CLI measures836/840 agreeing shapes (F1 rounded1.00). Whole build succeeds;
this routine remains unlinked. No raw linked equality or new verdict is
claimed. Seventy-seven of78 parallel lane tests passed directly; the one
error was a shared old fixture name. After splitting its names, both
related checks pass. The source checks themselves found no new failure.

## 2026-11-13 - ownership line editing returns its native Boolean

MENU16:3216..3C3C emits2598 bytes and1004 instructions, equal to native
with shape F1 1.00. The former eleven-Word procedure declaration becomes
its evidenced Boolean function: five Byte values, two var Byte endpoint
outputs and one var LongInt newly-owned count. The eight-byte frame holds
the result, Byte X/Y, changed flag and two signed direction Words; far
ret22 preserves the physical argument extent. No existing source callers
required a rewrite.

The normal path walks the dominant axis through2831 and updates cells
through far2B0C; modes2/3 first find a compatible endpoint direction, then
walk through2A82 and use near2E6A. Each path keeps native terrain/ownership
guards, endpoint outputs even for skipped cells, Byte wrap behavior and
counting only previously unowned cells. Owner1 changes trigger sound17;
G634C and the existing DataVal UI flag are reset in native order.

Own-body receipts establish2A82138/ret4,2B0C862/ret4,2E6A448/near ret4,
program3F1568/ret4 and SOUND20:30B6143/ret2. Prior2831 and program getter
receipts are reused. Both probe bodies agree completely outside six
verified global cells,53 selector-bound direct far calls and four checked
near-call rebases. All physical callee cleanups and literal branches,
field widths and result stores are checked. Generated far exposure and
whole build pass after adding DataVal only to MENU's implementation uses.
No raw linked equality or new byte verdict is claimed.

## 2026-11-13 - complete layered tile renderer

DARSTELL10:0E68..21B7 emits4943 bytes and1645 instructions, equal to the
canonical native extent and shape count (F1 1.00). The source preserves
frame12, signed first/last/scroll parameters, near ret6, native terrain,
roof, object, owner and damage layers, the painted-row repeat and final
fifteen-row overlay pass. All twenty BitBlt argument sequences and ROPs
remain literal. Existing MAP/DataVal cells are views, not new allocations.

The24-byte rectangle view retains signed heights and tops, unsigned widths
and source coordinates. Heap transfer evidence bounds owner overlays as
[1..3,1..8] rectangles (576 bytes) and damage overlays as[1..3,0..10]
(792). The one-based owner palette is independently reflected in native
negative field displacements; logical palette73 contains0 through8.
The nine table roots and13 Words/six Bytes reuse the76-byte render-state
span already transferred by the recovered file routines. Height offsets
at AC fit Pair00A4; two half-width Words at1A8A fit the last four bytes of
Data1A00_0000; background selectors/roof constants fit PadData1200_0000.
Height12BE explicitly uses Pair12AA+$14, matching0144; the legacy G12BE
alias points elsewhere and is deliberately not used. Initialized table
contents still depend on the shared logical-DGROUP repair.

All direct native callee bodies/contracts are reviewed, including GFX1418
(255/ret0),208D and1FDB (178/ret4 each), real Canvas getters,075E,0997 and
signed minimum. Complete checks bind every call and its physical cleanup,
all73 global cells and both MOVDI address immediates across both compiler
contexts. Full native-derived bytes agree outside those checked operands.
A complete normalized occurrence also exists in actual HOLIDAY.EXE; the
whole build now contains207063 code and29558 data bytes (336896-byte file).
This does not establish raw linked equality or a managed byte verdict.

The existing discovered4150-byte prefix stops before the final import
call. At1E9D the native opcode is9A; bytes starting1E9E are that call's
operand, whose apparent ENTER20 is not another procedure. The locked
metadata already records4943. The full CLI receipt uses the existing
byte_match API with only this Function.end set from that canonical size
before invoking main (.scratch/measure-e68.py, output e68-cli2.txt).
No loader or discovery code is changed. The convention test uses the same
reviewed end, and a rejecting extent assertion includes the real RET6.

## 2026-11-13: complete accounting phase dispatcher at 1:1BF7

Recovered all48 phases over the complete native13165-byte extent. The Word
argument is the phase selector. Two node types retain their different field10
widths; four contiguous204-byte board views preserve the44-byte prefix copy.
Owner ledgers, map refreshes, proportionate allocations with carried remainders,
wear, rate smoothing, notices and random events keep native order and widths.
The existing board clearer now precedes this near caller in the generator.

Inputs: original SHA-256
`dfdfe07f7cc34cc1717c1a1419f2ab773a13d074e8bbcb0d33659c3e6575dd07`;
Delphi1 Docker profile, S-/R-/I-. The full saved native disassembly and48
phase slices supply the evidence; every game callee's own bytes establish its
physical contract. Six static far call views preserve Byte/LongInt returns
without changing declarations outside this lane;20 call sites cost one byte
less each and the views add24 support-data bytes. No synthetic provider exists.

Storage views allocate nothing: the scratch accounting region is a view from
MAP.MapShift22 through4D50; the financial fixed cost and wear bytes fit the
existing32-byte Pad64F6; the policy root occupies Pad1786+2, and notices use
Pad6536. Category bytes are PadData1200_00CA+$77. Data1400 supplies the two
32-byte sets and owner count. The shared encoded-versus-logical initializer
problem remains; these operand identities do not establish corrected data.

Fresh minimal and Forms probes emit13145 bytes and4368 instructions. The
complete-body check verifies literal instruction bytes after rebasing every
branch to its matching instruction,105 DS cells to an explicit anchor, all13
near providers and30 distinct far providers. It resolves every static pointer
fixup, validates native cleanup sizes, and checks complete arithmetic, set and
random providers including random seed state and multiplication constant.
CLI reports4347/4368 matching shapes; rounded F1 1.00 is not byte equality.
This body remains smart-linked out of the main image. Whole build and NE
comparison succeed as measurements; the images differ. No raw linked equality
or managed byte verdict is claimed. The earlier5307 note's empty1BF7 state is
historical and superseded here.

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
## 2026-11-13: resolved map writer header blocks at 9:2d72

The authorized logical-DGROUP commits provide both formerly absent header
blocks. The DATAVAL storage owner now emits Data2E00/Data3000 contiguously.
A zero-storage packed view in Proc9_2D72 covers logical $2e00..$31d6,
with a 470-byte prefix and two 256-byte Byte arrays at $2fd6/$30d6. The
complete 982-byte span occurs exactly once in the rebuilt DGROUP, proving
that the header views cross the emitted chunk seam without a gap. The
NE header selects the rebuilt data segment, rather than assuming native
segment numbering. No extracted initializer or second allocation is added.

Recovered Assign, Rewrite(record size 1), first BlockWrite, THINTERG
0:0243, second BlockWrite and Close, with native I/O checking disabled and
the by-value filename/local-file $180 frame. The existing THINTERG Word
ABI receives the file segment then offset; its complete body and all
runtime callees were read in the earlier blocker investigation.

`byte_match.py --target 9:0x2d72 --source .scratch/g08-2d72-logical.pas
--tag g08-2d72-logical` measures 129 bytes/57 instructions, 55 positional
agreements, shape F1 .98, 40-byte raw prefix and no exact occurrence. The
Word-pair bridge swaps the independent LEA/PUSH SS order of two native
instructions without changing size or arguments. Full locked build, NE
comparison and header-span/file-order regression pass. The historical
map-header storage blocker is resolved; live file writes and raw linked
operand identity remain unverified.

## 2026-11-13: resolved seven-row track selector at 12:02b7

The seven string[12] rows at logical $31d6..$3231 are now present in the
expanded DATAVAL owner. A packed, nonallocating view over Data3000 has a
470-byte prefix and seven 13-byte elements, continuing into Data3200.
The complete 561-byte backing span occurs exactly once in the rebuilt
DGROUP; every native length byte is at most 12. The music path is a
string[144] view at MAP.Pad4E8C+$7a, logical $4f06. No copied filename
initializer or duplicate storage was introduced.

Recovered all seven deselections in native order, preserving the selected
radio, the enabled-byte gate, stop/rewind/close sequence, zero-based selected
Word, filename concatenation and conditional open/play. The disabled path
only clears the caller Byte. The established N:Word/var Byte near ABI and
all seven callback wrappers remain unchanged. Native callee bodies and MCI
command identities were verified in the earlier blocker receipt.

`byte_match.py --target 12:0x02b7 --source .scratch/g08-02b7-logical.pas
--tag g08-02b7-logical` measures 408 bytes/130 instructions, all 130 shapes
agreeing, 12-byte raw prefix and no exact occurrence. The $100 frame and
ret6 match. Full locked build, NE comparison and selection/order/complete
name-span regression pass. The historical track-name owner blocker is
resolved. Live media execution and raw linked operands remain unverified.

## 2026-11-13: queue category payload corrected after logical expansion

The follow-up audit found that DataVal.G199E deliberately aliases the
source-shifted Tbl199E payload at logical $18d0. Expansion makes that
payload readable, but does not turn it into the native category table at
$199e: 138 of its 180 bytes differ. Native 9:0a54 reads Word entries at
$199e and branches on 0..4; the logical table contains only 0..4 and the
no-action sentinel 255. The prior deferred table-content limitation is
therefore resolved by correcting this consumer, not by changing that
shared generator or its other users.

Proc9_0A54 now has a nonallocating packed view over Data1800_0184: 26
prefix bytes followed by 90 Words, covering $1984..$1a52. The complete
206-byte span occurs exactly once in the rebuilt DGROUP across its
constant-piece seams. The regression rejects the old $18d0 payload and
checks the native $199e offset and complete emitted span. All other direct
DATAVAL views in the recovered HAUS/OPTION bodies use their logical
source offsets; no further source-shift exception was found in this lane.

`byte_match.py --target 9:0x0a54 --source .scratch/g08-0a54-logical.pas
--tag g08-0a54-logical` retains 2215 bytes/661 instructions against native
2197/667, shape F1 .98, six-byte raw prefix and no exact occurrence. Full
locked build, NE comparison and queue/category regression pass. The
previously measured foreign ABI gap remains; no raw operand verdict is
assigned.

## 2026-11-13: chain-emission fingerprint after the imported resolver fix

The first post-integration full check had one new failure: the chain test
expected the old resolver's counts (40 strict pairs, 203 siblings, 773
covered of 1973 chains). A read-only counterfactual on the same logical
image, restoring only the old direct-head skip, reproduces all four old
counts exactly. The authorized resolver produces 20 strict pairs, 23
siblings and 969 covered of the same 1973 chains: 196 existing chains
now have explicit targets instead of requiring inference. Receipt:
.scratch/chain-fingerprint-cause.log. The test fingerprint and explanation
were refreshed; no emission or resolver behavior was changed. All nine
chain/internal-call tests pass, retaining every addend, successor, skipped
node, terminal and no-op-original assertion.

A complete logical DGROUP relocation-chain review finds no patch site in
$2fd6..$3231, so the two header blocks and seven short strings are not
selector placeholders requiring a second provider. Their complete emitted
content checks remain applicable. Receipt: .scratch/header-relocation-review.log.

The smart-link recheck still finds no USER #13 import in the full image
(224 ordinal imports versus native 241), while the retained timer probe
has USER #13. Exact native incoming sites include 0:2f58 in
THintergrund.Timer1Timer, 4:23e1 in THauptschirm.AnimationsTimerTimer and
2:2e3e in DATEN.Proc2_2C8B. None of those outside-lane source units calls
the new HAUS/OPTION entry names. The logical-data change does not supply
those source call edges; no substitute entry roots or out-of-lane units
were introduced. The 65 bodies are measured retained-probe recoveries,
with full-image retention and runtime behavior still separate.

## 2026-11-13: completed logical-data follow-up verification

Final receipt .scratch/check-g08-logical-reviewed.log runs 175 tests with
eight failures and one skip. Comparing failure identities against the
pre-integration .scratch/check-before-library.log gives exactly the same
set: seven native baseline mismatches plus the intentionally restored
status snapshots. The imported chain-fingerprint test is fixed and every
new logical-data/header/name/category regression passes. Ruff, managed
metadata freshness, form freshness and documentation checks pass. The
locked full build and NE comparison completed successfully; the full
image still differs from native.

All former data-owner blockers in this lane are resolved. The audited
disposition is 65 recovered game bodies, ten retired stock TypInfo source
claims and three native no-ops, covering all 78 starting identities.
Measured probe shapes, raw no-op bytes, linked storage contents and full
program retention are kept distinct. Live game/media/file execution and
raw linked operand identity remain unverified. No STATUS.md/status.json,
extracted data, substitute roots or out-of-lane Pascal units were committed.
## SCHLUSS reset recovery (2026-11-12)

**Observation:** reference SHA-256 `dfdfe07f7cc34cc1717c1a1419f2ab773a13d074e8bbcb0d33659c3e6575dd07`.
Native `13:0x19AC..0x19BE` clears the four-byte slot at DGROUP `$6F10`
and Word `$6F1A`. SCHLUSS aliases MAP's existing storage, without allocating
another global. The source remains a candidate, with no stored EXACT verdict.

`uv run --frozen python tools/regen_build_compare.py` built the whole program;
NE file comparison still differs. A scratch copy of the whole source with only
`SCHLUSS.Proc13_19AC;` added to the program's entry retained the body under
Delphi 1.0 `-$S-`: one complete 18-byte match at rebuilt segment 1 offset
`$3A16`, excluding only address bytes 6,7,9,10,14,15. Emitted words are
`$69AC,$69AE,$69B6`, each the native cell minus `$564`. The normal program's
linkage is not established by this reachability control.

`uv run --frozen python tools/byte_match.py --target 13:0x19ac --source
.scratch/reset-probe.pas --tag g09-reset` independently compiled a Pointer/Word
reset: 9/9 instructions agree in shape, F1 1.00, 6/18 raw-byte prefix,
zero complete raw matches. This probe excludes absolute addresses and cannot
establish storage identity. The declaration/control check is
[the reset test](../tools/test_schluss_resets.py).

Kuna check: `kuna disassemble original/holiday.exe 0xd19ac --addr --count 9`
rejected this NE image with “not in recognized object file format: Unknown
MS-DOS file”. The project disassembler handles the image; no raw-image guess
was used. Rebrew signature scan at `$D19AC` reports “No signatures loaded”,
so library attribution remains unresolved by that scan.

Next: recover the two sibling reset bodies, then resolve the retained cells'
linked placement before claiming raw equality.

### Second reset receipt

Native `13:0x19BE..0x19D0` has the same nine-instruction, 18-byte
Pointer/Word reset shape at `$6F14/$6F16/$6F1C`. The source uses an absolute
Pointer alias over `MAP.W6F14` and clears `MAP.W6F1C`. The same isolated
reset probe, targeted at `13:0x19be` with tag `g09-19be`, is measured
separately: 9/9 instructions agree, F1 1.00, 6/18 raw prefix, zero raw
matches. It does not establish normal program linkage or raw equality.
The whole build and reset source tests are rerun for this procedure.

### Native integration baseline control

The five tests in `test_native_recovery.NativeRecoveryTest` report seven
failures with both the changed build and a scratch whole-program build made
with unchanged `SCHLUSS.PAS` and `HOLIDAY.DPR` from the starting revision.
Besides the known menu keyboard failure, the baseline also fails the Kompass
key handler, Fernseher hide handler, DATEN `$2ADE/$2AF5`, and SOUND
`$2453/$254F` subchecks. These are existing native integration failures, not
new matches or successful checks. No masks or unrelated units were changed.

### Third reset receipt

Native `13:0x19D0..0x19E2` clears the four-byte slot `$6F08` and Word
`$6F18`. The candidate aliases `MAP.W6F08` and clears `MAP.W6F18`, retaining
one storage owner. Its isolated Pointer/Word probe uses target `13:0x19d0`
and tag `g09-19d0`: 9/9 instructions agree, F1 1.00, 6/18 raw prefix,
zero raw matches. The whole build and source contracts pass separately.
No normal-linkage or raw-byte verdict is inferred from the shared shape.

### SCHLUSS key callback (2026-11-12)

Native `13:$198A..$199B` loads Self from `[bp+6]`, forwards the far pointer
to fixup-backed `13:$17AD`, and returns with `$0E` bytes of argument cleanup.
The published `TSchlussform.FormKeyDown` now forwards that receiver. The
address expression `@PSlot13(Self)^` preserves the native `les` load without
reading or allocating a pointer slot. Plain `Self` compiled as two memory
pushes, differing from the native `les; push es; push di` sequence.

The actual whole-program published callback is checked by
`tools/test_schluss_resets.py`: all 13 bytes outside its four-byte far-call
operand agree over the complete 17-byte body. Native fixups independently
bind that call to `13:$17AD`; its body remains a stub. This is a forwarding
recovery, not recovery of the transition logic or a raw-byte verdict.
The isolated class probe selected an unrelated `retf 8` routine (7/8 shape
instructions); it is rejected as evidence for this callback. The whole-program
callback lookup is the decisive comparison.

### First SCHLUSS disposal loop (2026-11-12)

Native `13:$2435..$2479` walks the list at `$6F10`, preserving Next from
node offset `+8`, frees `$2C` bytes and then clears `$6F1A`. The source aliases
MAP's existing head; the packed record describes only the observed prefix
and Next view. It allocates no new global or node storage.

The callee's own bytes were reviewed: NE fixups at `$245E` bind
`33:$019C`, which loads size from `[bp+6]`, pointer offset from `[bp+8]`,
selector from `[bp+$A]`, calls `$033C`, and returns with six-byte cleanup.
`33:$033C` checks the heap's `$5054` signature, rounds the freed size, links
the block into the free list, updates the free-byte count, and coalesces
adjacent blocks. This is the runtime `FreeMem(Pointer, Word)` contract.

`uv run --frozen python tools/byte_match.py --target 13:0x2435 --source
.scratch/chain-probe.pas --tag g09-2435` compiles the complete loop with
Delphi 1.0 `-$S-`: 22/22 instructions agree, F1 1.00, 5/68 raw prefix,
zero complete raw matches. Excluded absolute operands and the far-call
operand mean this remains a candidate, not raw equality. The whole program
build and the native allocator/field contract test are checked separately.

### Second SCHLUSS disposal loop

`13:$2479..$24BD` has the same control flow as `$2435`, with head `$6F14`,
Next at `+8`, free size `$1B`, and counter `$6F1C`. The call at `$24A2`
is independently fixup-backed to the reviewed runtime `33:$019C`.
The probe command substitutes target `13:0x2479`, source
`.scratch/chain2479-probe.pas`, and tag `g09-2479`: 22/22 instructions,
F1 1.00, 5/68 raw prefix, zero raw matches. The whole build and four focused
tests pass; linked placement and normal program reachability remain unverified.

### Packed SCHLUSS disposal loop

`13:$24BD..$2501` uses head `$6F08`, an unaligned Next pointer at `+9`,
a `$0D`-byte allocation and counter `$6F18`. Fixups at `$24E6` bind the
same reviewed runtime deallocator `33:$019C`. The packed view retains the
unaligned field; no alignment padding or extra storage is introduced.
The complete target `13:0x24bd` probe (`chain24bd-probe.pas`, tag
`g09-24bd`) agrees on 22/22 instructions, F1 1.00, 5/68 raw prefix,
zero raw matches. Whole build and four focused tests pass.

### SEG15 signed table getter

`15:$057A..$05A0` reads only the low byte of its argument, indexes the
LongInt table at `$6F4C` with stride four, and returns AX:DX via its
four-byte result slot. Callers `1:$0C8C` and `15:$05CD` were inspected:
the former subtracts the result with `sub/sbb`, then signed-compares the
high word; the latter uses the returned high word in a signed comparison.
The old Word-argument procedure declaration discarded this result contract.

The source now declares a Byte-argument LongInt function and uses a packed
view over existing `MAP.Pad6F30`: 28 opaque bytes followed by eight LongInts.
The next table starts at `$6F6C`; the view occupies 60 of the backing's 132
bytes and creates no second allocation. Existing reconstructed Pascal has
no callers requiring edits. Dynamic out-of-range native indexing remains
unchecked under the configured compiler switches; no new guard is invented.

Target `15:0x057a`, source `.scratch/getter-probe.pas`, tag `g09-057a`
with `tools/byte_match.py` gives 13/13 instructions, F1 1.00, 16/38 raw
prefix, zero raw matches. Whole build passes. Focused source/native tests
pass; the Project selection reports only the expected status-freshness
failure while generated STATUS/status.json are intentionally excluded.

DGROUP caveat from integration: segment 34 may be iterated NE data and its
raw loader view may still be encoded. This pass infers cells and strides
from code operands and does not read raw segment-34 bytes as VMTs or data.
The loader correction belongs to another lane; all stored match claims
remain unchanged pending that integration.

### Parent-list disposal

`13:$2CE9..$2D49` preserves Next at `+$360`, clears the embedded lists
at `+$358/+$35C` through the already recovered `$2501/$2549` var-parameter
routines, and frees `$364` bytes through fixup-backed runtime `33:$019C`.
Both nested callee bodies were reviewed; each preserves the next pointer
before freeing its eight-byte node. The packed parent view spans `$364`
bytes and aliases existing `MAP.W6F0C` storage.

Target `13:0x2ce9`, source `.scratch/chain2ce9-probe.pas`, tag `g09-2ce9`
agrees on all 30 instructions, F1 1.00, 5/96 raw prefix, zero raw matches.
Whole build and four focused tests pass. The nested callees still contain
addressless deallocator support stubs, so this restores the parent procedure's
native calls/fields, not complete executable cleanup behavior.

### Signed parent-node lookup

`13:$2591..$25FD` follows Next at `+$360` from `$6F0C`, returning the
matching pointer or nil. Field zero is sign-extended with `cdq`; the Word
argument is zero-extended before a 32-bit equality comparison. In particular,
negative node keys cannot match Word keys `$8000..$FFFF`. The candidate
preserves both conversions instead of narrowing the key to Integer.

The full search probe (`13:0x2591`, `.scratch/search-probe.pas`, tag
`g09-2591`) matches all 38 instructions, including the 10-byte frame and
Boolean/current/result slots: F1 1.00, 9/108 raw prefix, zero raw matches.
The whole build and four focused tests pass. No reconstructed source calls
used the old void declaration; the public function now exposes its actual
pointer result. Names beyond the signed first field and Next remain opaque.

### SEG15 bounded random periods

`15:$075F..$0780` initializes signed words `$6FB0/$6FB2` with
`Random(2000)+2000` and `Random(200)+300`. The existing NE chain helper,
walked from segment-15 atype-2 head `$0041`, binds the calls at `$0765`
and `$0773` to runtime segment 33; their offset is `$1D8C`. The direct-head
map omits these later chain sites, so a missing map entry was not taken as
an unresolved provider or replaced with a prologue guess.

The callee bytes at `33:$1D8C` invoke `$1DE9`, then scale the unsigned
32-bit generated value by the Word bound and return its high product.
`$1DE9` updates the two-word seed at `$4A06/$4A08`. The complete compiler
probe using standard `Random` agrees on 12/12 instructions, F1 1.00,
7/33 raw prefix, zero raw matches (`15:0x075f`, `random-probe.pas`,
tag `g09-075f`). Its absolute record view occupies exactly the existing
132-byte `MAP.Pad6F30` backing. Whole build and four focused tests pass.

### SEG15 `$6F8C` getter and chain-resolved callers

Walking the existing segment-word chain helper exposes callers of
`15:$014C` at `1:$2EAB` and `14:$248F`. The first adds a sign-extended
Integer field to AX:DX with `add/adc`; this is numeric state, not a pointer.
The candidate is a Byte-indexed LongInt getter over `$6F8C`, using a
124-byte packed view within `MAP.Pad6F30`. Its public declaration is corrected
from a void Word-argument procedure; no reconstructed callers need edits.

Target `15:0x014c`, getter probe, tag `g09-014c`: 13/13 instructions,
F1 1.00, 16/38 raw prefix, zero raw matches. An additional complete-byte
check excludes exactly the four table-base displacement bytes (instruction
displacements `$6F8C/$6F8E`): all remaining 34 bytes agree. The same strict
check for `$057A` also agrees on 34/38 bytes; stack and return operands are
included, unlike the broader instruction-shape metric. Whole build and four
focused tests pass.

### SEG15 `$6F6C` getter

`15:$05A0..$05C6` has the same Byte-indexed LongInt return contract.
Native caller `1:$1D50` divides AX:DX by six through runtime `33:$14E1`;
that callee's own bytes use `idiv` and signed-negation fallback logic.
The candidate's packed view consumes 92 of `MAP.Pad6F30`'s 132 bytes.
Target `15:0x05a0`, getter probe, tag `g09-05a0`: 13/13 instructions,
F1 1.00, 16/38 raw prefix, zero raw matches. All 34 bytes outside the four
explicit `$6F6C/$6F6E` table-address displacement bytes agree. Whole build
and four focused tests pass; no raw or normal-linkage verdict is inferred.

### SEG15 numeric table setter and view boundary

`15:$0172..$0191` takes a LongInt at `[bp+8]/[bp+$A]` and Byte index at
`[bp+6]`, then stores the two words at `$6F8C + 4*index`. Chain-backed callers
include `1:$2E68/$2ED8` and `15:$3394`. The first loop explicitly includes
index eight (`1:$2E6D` compares the loop variable with eight).

The candidate exposes those argument widths and stores through the existing
MAP backing. All four table views now include indices `0..8`; these are
bounded interior views, not claims that the original arrays started at zero.
This corrects the initial eight-slot view inference from the 32-byte base
spacing. Their complete view sizes are 64/96/128 bytes for displacement
bases `$6F4C/$6F6C/$6F8C`, within the 132-byte backing. Padding, allocations,
index arithmetic and compiler guards are unchanged. The view test checks
both the observed native limit and all backing extents.

Setter probe (`15:0x0172`, `setter-probe.pas`, tag `g09-0172`): 12/12
instructions, F1 1.00, 21/31 raw prefix, zero raw matches. Exactly the four
`$6F8C/$6F8E` displacement bytes are excluded in the stricter check; all
remaining 27 bytes agree. Whole build and the six focused tests pass.

### SEG15 two-period sine calculation

Native `15:$0692..$075F` takes a LongInt and returns a Byte. Its code
segment constants at `$0686/$068A/$068E` are Single values `90/127/37`.
The runtime callees were inspected: `$055F` divides the x87 stack values,
`$0EE8->$0F2E` is the sine path (zero input stays zero; the cosine entry
uses mode two and returns one), and `$0EA0` applies `frndint/fistp` to
produce a LongInt. The expression is
`Round(Sin(Input/Period1)*90 + 127 + Sin(Input/Period2)*37)`, narrowed to Byte.
Both periods are signed Integer words at `$6FB0/$6FB2`, converted through
six-byte Real locals. Their declaration order and the LongInt rounding
slot are preserved; no host floating-point approximation replaces them.

Probe target `15:0x0692`, `wave-probe.pas`, tag `g09-0692` matches 67/67
instructions with the complete 54-byte frame: F1 1.00, 11/205 raw prefix,
zero raw matches. A strict byte assertion includes every stack displacement,
precision instruction and cleanup operand: all 147 bytes outside the
observed absolute data/constant addresses and 12 far-call operands agree.
The actual whole program builds, and all six focused tests pass. Native
floating-point exception and rounding behavior remains delegated to the
same compiler/runtime; no broad semantic claim over invalid periods is made.

### SEG15 411-byte state disposal

`15:$0903..$0918` frees the pointer at `$6F20` with size `$19B` and
leaves the slot unchanged. Its allocator at `$08B2` was reviewed: it requests
exactly `$19B` bytes and writes the returned AX:DX to `$6F20/$6F22`.
The segment-15 atype-2 chain binds the disposal call to the already reviewed
runtime `33:$019C`; no runtime/prologue guess is used.

The candidate uses the existing six-byte `MAP.Pad1786` backing: two opaque
bytes followed by the pointer. Target `15:0x0903`, `free0903-probe.pas`,
tag `g09-0903`: 8/8 instructions, F1 1.00, 5/21 raw prefix, zero raw
matches. Whole build and six focused tests pass. No extra nil guard, slot
clear or second storage owner is introduced.

### SEG15 136-byte state disposal

`15:$09E1..$09F6` frees `MAP.G6F24` with size `$88` and leaves the slot
unchanged. The allocator at `$0918` was reviewed: it requests `$88` bytes
and writes AX:DX to `$6F24/$6F26`. The same NE System chain binds the free
call to runtime `33:$019C`. Its provider and stack contract are established
from the allocator, deallocator and chain, not from matching offsets alone.

Probe `15:0x09e1`, `free09e1-probe.pas`, tag `g09-09e1`: 8/8 instructions,
F1 1.00, 5/21 raw prefix, zero raw matches. Whole build and six focused
tests pass. Normal execution is not claimed while initialization remains
incomplete elsewhere in the unit.

### SEG15 tile-type gate

`15:$273A..$276F` reads `$5508 + 251*second + first`, and for tile values
`$1A/$0A/$1B/$6D` calls chain-backed `ANIM 17:$2D2A` with the two words.
The callee's own complete body was inspected: it returns a Boolean in AL,
cleans up four argument bytes, and performs the same coordinate comparisons
as the existing ANIM declaration. This caller deliberately discards its result.

A set-membership candidate was behaviorally consistent but compiled two range
branches (`jb/jbe`) rather than native `je/je`. A `case` with the original
value order produces all 21 instructions, F1 1.00, 13/53 raw prefix, zero
raw matches (`15:0x273a`, `tile-case-probe.pas`, tag `g09-273a-case`).
The stricter assertion agrees on all 47 bytes outside the `$5508` data
address and four-byte call operand, including all values and branches.
The whole build and six focused tests pass. The MAP backing is reused.

### First nested-list runtime binding

The actual native call in `13:$2501..$2549` is at `$252E`, bound by NE
fixups to runtime `33:$019C`. `Far2579` was named after the next fixup-chain
word, not an independent function. The recovered loop now calls the
canonical `FreeMem(Head, 8)` directly, completing deallocation through this
nested-list path rather than forwarding to an empty support stub.

Target `13:0x2501`, `sublist-probe.pas`, tag `g09-2501`: 23/23 instructions,
F1 1.00, 46/72 raw prefix, zero raw matches. A strict assertion excludes
only the four-byte far-call operand: all remaining 68 bytes agree. The
actual whole program builds and all six focused tests pass. The native
allocator contract test now includes this call site and its Next-at-4 view.

### Second nested-list runtime binding

`13:$2549..$2591` has the same 72-byte teardown as `$2501`, except for
its encoded far-call chain word. The call at `$2576` is independently
bound to `33:$019C`. Its `Far26A6` placeholder is replaced by direct
`FreeMem(Head, 8)`, so both embedded-list paths in `$2CE9` now reach the
runtime deallocator. The shared complete-loop probe matches all 23
instructions and all 68 bytes outside the single call operand; native
fixup/size/Next-field assertions cover both call sites. Whole build and
six focused tests pass. No copied runtime implementation is introduced.

### Parent-node constructor

`13:$2698..$27A5` increments the Word counter `$552C`, requests `$364`
bytes through runtime `33:$0182`, prepends the node at `$6F0C`, initializes
four `$CC`-byte blocks in native order, clears both embedded heads and
fills the two ten-byte arrays with `$32`. It returns the counter in AX.
The formerly void declaration now exposes that Word result; no reconstructed
source callers require changes.

The complete packed node view retains signed field zero, the numeric
32-bit fields at `$1A/$1E` (their add/adc uses were inspected), four opaque
204-byte blocks at `$22/$EE/$1BA/$286`, the three Words at `$352/$354/$356`,
the heads at `$358/$35C`, and Next at `$360`. `DATEN.Proc2_23D6` owns the
204-byte block initializer; its actual pointer contract and complete body
were reviewed. The casts expose bounded views, with no copied block data or
new global allocations. Existing lookup and teardown offsets are preserved.

Probe `13:0x2698`, `constructor-probe.pas`, tag `g09-2698`: 84/84
instructions, F1 1.00, 6/269 raw prefix, zero raw matches. A strict assertion
retains all frame offsets, fields, loop bounds and constants: every byte
outside observed absolute data addresses and seven far-call operands agrees.
Whole build and six focused tests pass. This is a complete emitted control
probe, not proof that normal program startup retains or executes the body.

### SCHLUSS form cleanup and receiver reload gap

`13:$1593..$1613` hides the form, disables its timer, conditionally stops,
ejects and closes MusikPlayer when byte `$F8D` is nonzero, clears that byte,
then calls DATEN `$29CC`, hides Bild and invokes `$0E1A`. Published component
field offsets and the existing private-byte span supply the receiver layout.
The pointer parameter is now exposed as Pointer, replacing two unrelated Words.

Named stock-library controls independently reproduce the native method bodies:
Stop at `25:$1EE2` (196/208 non-call/data bytes), Close at `25:$1B18`
(236/248), Form.Hide at `30:$56CE` (15/19), and Timer.Enabled at `27:$123D`
(29/33). A seven-method control identifies `25:$28B5` as Eject with zero
non-address byte differences; Next, Previous, Back, Step, Pause and Rewind
are rejecting controls. This establishes reconstruction method choices, not
an original archive provider without its raw link map.

The best cleanup probe is 131 bytes/44 instructions against native
128/43: one extra `les di,[bp+6]` after the flag test. It has shape F1 0.99,
9/128 raw prefix and zero raw matches. An absolute receiver alias does not
remove the reload; an outer `with` is worse (145 bytes/48 instructions).
The retained spelling preserves the flag, calls, field accesses and order;
no fake class method or altered comparison mask is added to remove three bytes.
The source is a candidate with this explicit codegen gap. Whole build and
six focused tests pass. The DATEN callee and remaining object-cleanup support
still limit complete execution behavior; normal reachability is unverified.

### Import comparison after the new links

`rebrew binary imports list ... --json` and public NE relocation records
show the current rebuild has the same 224 ordinal API imports as the unchanged
baseline: none added or removed. The reference has 241, so 17 pre-existing
missing imports remain. There are no name-based import records. This is an
import-set check, not equality of the NE import table or the executable.

### SEG15 tile binding and near scope correction

The `$273A` gate reads DS:`$5508`, which is `MapTileMid`, not `MapTileA`.
The GFX `$1ED7` load at `$550C` anchors `MapTileC`; the four contiguous
PGrid22 declarations place the preceding slots at `$5508/$5504/$5500`.
The earlier probe excluded data operands and therefore did not establish
this symbol binding. The corrected source has a native-slot regression check.
The generator's near marker requires `, near`; restoring it keeps this
helper private with a near return. The existing 53-byte control still
matches all 21 instructions and 47 bytes outside observed data/call operands;
it is not raw equality. Whole build and eight focused tests pass.

### SEG15 random initializer near scope

`$075F` ends in a native near return. Its isolated 33-byte control used near
scope, but the canonical note used the wrong separator and generated far
scope. The corrected `, near` marker keeps it private. A source-generation
check now covers this routine as well as `$273A`; whole build and eight
focused tests pass. The prior 12-instruction control remains a shape match,
not raw byte equality.

### SEG15 first state free near scope

`$0903` also needs the generator's comma near marker. The emitted routine
is now private and near, matching the native return. The 21-byte/8-instruction
near control remains unchanged; source-generation checks cover its scope.
Whole build and eight focused tests pass; raw byte equality is not claimed.

### SEG15 second state free near scope

`$09E1` now uses the same corrected comma near marker. Its native near return,
private emitted declaration and preceding `$F-` directive agree. The unchanged
21-byte/8-instruction control is a shape result only. Whole build and eight
focused tests pass. This finishes the four known note-separator regressions.

### SCHLUSS object cleanup binds to TObject.Free

All four native `$0E1A` calls resolve to runtime `33:$20C4`. Its complete
27-byte body checks for nil, then dispatches the virtual destructor with
AL=1 and returns with `retf 4`. A named `TObject.Free` control reproduces
all 27 bytes at every resolved compiled call target. The fields at
`$19C/$1A0/$194/$198` are therefore TObject references, not pointers to fake
one-word records. Four addressless placeholders and their fake type are removed.

The complete caller control emits 67 bytes/24 instructions, shape F1 1.00,
14/67 raw prefix and zero raw matches. All 51 bytes outside the four call
operands agree exactly, including the four field offsets and order. The
callee proof establishes the reconstruction's library method, without
claiming an original archive provider. Whole build and eight focused tests
pass. This replaces the older unsupported exact-modulo-relocation note.

### SCHLUSS parent tile recount

`13:$25FD` scans X and Y as Bytes from 0 through 250. GFX `$1E62` returns
the Word parent code; nonzero Map0 cells increment the located node's `$352`
count, and MapTileMid value `$0C` also increments `$354`. The native code
has no nil guard after lookup, so none is invented. Both map symbols are
bound by the GFX `$550C` anchor and contiguous pointer declarations.

The complete near control is 155 bytes/54 instructions, shape F1 1.00,
35/155 raw prefix, zero raw matches. All 143 non-call/absolute-address bytes
agree, preserving byte loop slots, unsigned tests, field offsets and bounds.
Whole build and eight focused tests pass. Normal reachability and complete
program behavior remain unverified; this is a source candidate.

### SEG15 money argument widths

`15:$01E7` reads Actor as Byte at BP+6 and Amount as a signed LongInt at
BP+8/+A, then `retf 6`. Native `$05ED..$05F7` prepares that call with two
Word pushes and a Byte load/push. A typed DCC forwarding control reproduces
all ten preparation bytes. A separate witness has the identical formal
stack-offset/width set and cleanup. No reconstructed source caller uses the
old three-Word signature. The header now names those arguments; the body
remains a stub and earns no function match. Whole build and nine focused
contract tests pass. This independently confirms the other lane's hint.

### SCHLUSS complete parent-list initialization

`13:$2BBA` clears the head, allocates one 868-byte node per signed Integer
ID from 1 through the existing Word count, initializes the same four boards
and scalar/byte defaults as `$2698`, then calls near `$25FD` to recount.
The node starts with zero `$352/$354/$356`, unlike the single-node constructor.
The signed outer comparison, hidden bound and with-receiver slots are retained.

The corrected private-near recount control emits 303 bytes/98 instructions,
shape F1 1.00, 7/303 raw prefix, zero raw matches. All 257 bytes outside
observed data operands and calls agree. An earlier control exposed Recount
in its interface and emitted a far call (305 bytes); it was rejected.
Whole build and nine focused tests pass. No raw match or startup execution
is claimed.

### SCHLUSS parent removal and map renumbering

`13:$2A2B` removes the last parent directly, handles the second-last parent
by splicing its node, and otherwise moves the old head into the removed ID's
position. It rewrites the 126-by-251 Word map from the old maximum ID to the
removed ID, then decrements W552C. Four pointer locals and two Word indices
preserve the native frame. No nested list cleanup is added to the native frees.

The complete control emits 399 bytes/118 instructions, shape F1 1.00,
5/399 raw prefix, zero raw matches. All 343 bytes outside observed call and
absolute-data operands agree, including branch directions, node offsets,
map stride and loop bounds. Whole build and nine focused tests pass.
This is a candidate, with normal execution and raw layout still unverified.

### SEG15 411-byte state allocation

`15:$08B2` allocates `$19B` bytes into the existing `$6F20` pointer slot,
initializes two 204-byte boards at offsets 2 and `$CE`, zeros the leading
Word, and stores `$0692(0)` at byte `$19A`. DATEN `$23D6`, GetMem and the
period function were reviewed before selecting these calls. The packed view
has exactly 411 bytes; its alias adds no storage. The unused Word slot and
hidden with-receiver reproduce the six-byte native frame.

The complete near control emits 81 bytes/27 instructions, shape F1 1.00,
8/81 raw prefix, zero raw matches. All 59 non-call/absolute-address bytes
agree. Generated-scope checks now include this helper; whole build and nine
focused tests pass. This remains a source candidate, without raw-layout or
complete execution claims.

### SCHLUSS first binary list writer

`13:$2F73` writes W6F1A as a two-byte count, then each 44-byte allocation,
following Next at offset 8 with a Word loop. Runtime `33:$0CBE` selects DOS
write `$40`, multiplies the count by FileRec record size and returns `retf 14`;
`$0CB7` selects read `$3F`. The common body and file-mode check were read.
A named BlockWrite control matches all 91 non-call/absolute-data bytes in
the 97-byte runtime entry. No archive-provider claim is made.

The complete writer control emits 110 bytes/45 instructions, shape F1 1.00,
5/110 raw prefix, zero raw matches; all 94 bytes outside two call operands,
absolute global operands and the immediate count-address word agree.
The latter is `mov di,$6F1A`, independently the Word passed by reference.
Local I/O checking is disabled to preserve the native error behavior, then
restored for following procedures. Whole build and nine focused tests pass.

### SEG15 signed debt projection

`15:$0466` takes Amount as LongInt and Actor as Byte, stores the amount at
`$6F4C + Actor*4`, then stores `((amount div 24) * Rate) div 50` at `$6F6C`.
The complete runtime `$14A4` multiplies signed 32-bit operands; `$14E1`
divides signed 32-bit operands, including the 16-bit fallback sign handling.
Rate is a LongInt at `$64D2`, a bounded view at offset 16 in existing
MAP.Pad64C2. Input/output views use the already evidenced Pad6F30 backing;
the index-eight overlap is preserved rather than inventing separate tables.

The complete far control emits 104 bytes/35 instructions, shape F1 1.00,
21/104 raw prefix, zero raw matches. All 76 bytes outside observed call
operands and absolute/indexed global-address words agree. Stack argument
widths and `retf 6` agree; there are no existing reconstructed source callers.
Whole build and nine focused tests pass. No raw layout or complete execution
claim is made.

### SCHLUSS second binary list writer

`13:$2FE1` writes W6F1C and each 27-byte node, following offset 8. The same
verified BlockWrite contract applies. The complete near control is
110 bytes/45 instructions, shape F1 1.00, 5-byte raw prefix and zero raw
matches. All 94 non-call/global-address bytes agree, including the allocation
size and Word loop. Whole build and nine focused tests pass; raw equality
and normal execution remain unverified.

### SCHLUSS cleanup forwarder

`13:$0201` loads the form from `$6EEE`, calls `$1593`, then DATEN `$25DC`.
The latter's own bytes and no-argument signature were reviewed; the form
pointer is a bounded view at offset 5 in MAP.Pad1751. The unused incoming
four bytes and `retf 4` remain unchanged. The complete control emits
23 bytes/9 instructions, shape F1 1.00, 5-byte raw prefix and zero raw
matches; all 13 non-call/global-address bytes agree. Whole build and nine
focused tests pass. This is a candidate and retains the documented `$1593`
receiver-reload gap and other callee limitations.

### SEG15 signed debt adjustment

`15:$04CE` adds a signed LongInt to the existing indexed balance, clamps
negative totals to zero, and recomputes the projection through signed
divide/multiply/divide in the same order as `$0466`. The Byte Actor is at
BP+4 and Amount at BP+6/+8; the helper remains private with `ret 6`.
The existing bounded MAP storage views are reused without extra allocations.

The complete control emits 172 bytes/59 instructions, shape F1 1.00,
15/172 raw prefix and zero raw matches. All 132 bytes outside observed call
and global-address operands agree, including the signed high-word branch
and low-word comparison. Whole build and nine focused tests pass. No raw
match or complete program execution is claimed.

### SCHLUSS packed binary list writer

`13:$30D0` writes W6F18 and each 13-byte packed node, following the unaligned
Next at offset 9. The complete near control emits 110 bytes/45 instructions,
shape F1 1.00, 5-byte raw prefix, zero raw matches. All 94 bytes outside
observed call/global-address operands agree, including the odd field offset.
Whole build and nine focused tests pass. Normal execution and raw layout
remain unverified.

### SCHLUSS first nested-list allocation binds to GetMem

`13:$1D05` calls runtime `33:$0182`, the already reviewed Word-size GetMem
entry, for an eight-byte Data/Next node. The old Far1D5E placeholder returned
nil. It is removed and the procedure now calls GetMem directly, with an
actual `with Node^` preserving the hidden receiver instead of a manual Held
copy. The public parameter types and field order are unchanged.

The complete far control emits 80 bytes/25 instructions, shape F1 1.00,
7/80 raw prefix, zero raw matches. All 76 non-call bytes agree, including
all frame, field and argument offsets. Whole build and nine focused tests
pass. This is a candidate, without raw-link or full execution claims.

### SCHLUSS second nested-list allocation binds to GetMem

`13:$1D55` is the measured twin of `$1D05`: runtime `33:$0182` allocates
an eight-byte Data/Next node. The nil-returning Far1F0E placeholder is removed.
The complete control emits 80 bytes/25 instructions, shape F1 1.00,
7/80 raw prefix and zero raw matches; all 76 non-call bytes agree.
The hidden with-receiver, field offsets and `retf 8` are preserved.
Whole build and nine focused tests pass, without a raw-layout claim.

### SEG15 packed placement rectangle lookup

`15:$1995` returns the first 13-byte placement containing the signed input
coordinates, only when MapTileMid is `$1F`. Fields `$1/$3` are signed
coordinates, `$7` is the Byte kind, and `$9` is Next. Existing
GFX.PTileTbl6 supplies the 16-byte Sel10Board record's signed `$6/$8` extents;
MAP already owns that pointer at `$54F2`. No replacement table or allocation
is created. Native strict upper bounds and the scan's final Next load remain.

The complete control emits 209 bytes/68 instructions, shape F1 1.00,
22/209 raw prefix, zero raw matches. All 199 non-global-address bytes agree,
including the 18-byte frame, unused slots and signed comparisons. No existing
reconstructed caller used the old procedure declaration; the header now
returns Pointer. Whole build and nine focused tests pass. Raw layout and
complete execution remain unverified.

### SCHLUSS first binary list reader

`13:$2E05` clears the old 44-byte list, BlockReads its Word count and
allocations, then relinks them in file order. It preserves the native final
serialized Next field; no extra nil write is inserted. BlockRead is independently
bound to runtime `$0CB7`: all 98 non-call/data bytes of its complete 104-byte
control agree. The native FileRec mode check and DOS read path were reviewed.

The complete near caller control emits 183 bytes/71 instructions, shape
F1 1.00, 5-byte raw prefix and zero raw matches. All 143 bytes outside
observed calls/global addresses agree, including count-address immediate,
allocation sizes, frame slots and traversal order. Whole build and nine
focused tests pass; complete execution and raw layout remain unverified.

### SCHLUSS second binary list reader

`13:$2EBC` uses the same reviewed BlockRead contract for 27-byte nodes and
W6F1C, preserving file order and the native terminal-link behavior. The
complete near control emits 183 bytes/71 instructions, shape F1 1.00,
5-byte raw prefix and zero raw matches; all 143 non-call/global-address
bytes agree. Whole build and nine focused tests pass. This is a source
candidate, without raw-layout or complete-execution claims.

### SCHLUSS parent binary list writer

`13:$3244` writes W552C before loading the head, then writes each complete
868-byte node and follows Next at `$360`. The existing verified BlockWrite
contract applies. The complete near control emits 113 bytes/45 instructions,
shape F1 1.00, 10-byte raw prefix and zero raw matches. All 97 bytes outside
observed call/global-address operands agree. Whole build and nine focused
tests pass; raw layout and complete execution remain unverified.

### SCHLUSS image refresh forwarder

`13:$01DF` loads the form through the existing `$6EEE` view, hides Bild
at `$17C`, then forwards that form to `$0E68`. The actual Hide library body
and `$0E68` pointer receiver accesses/`retf 4` were reviewed; the latter's
header now takes Pointer instead of two unrelated Words. Its body remains
a stub, so complete refresh behavior is not claimed.

The complete far forwarding control emits 34 bytes/13 instructions, shape
F1 1.00, 5-byte raw prefix, zero raw matches. All 22 non-call/global-address
bytes agree, including the component offset. Whole build and nine focused
tests pass. This is a candidate, without a raw-layout claim.

### SEG15 guarded debt increase

`15:$05C6` compares Limit minus signed Amount with `$057A(Actor)`, calls
money adjustment then near debt adjustment on success, and sets the actor
flag on failure. Limit is a bounded LongInt view at `$64CE`, offset 12 in
MAP.Pad64C2. Flags reuse MAP.G6F28 with native indices 1..8, yielding the
observed `$6F27 + Actor` operand. No new storage is allocated.

The complete far control emits 85 bytes/33 instructions, shape F1 1.00,
8-byte raw prefix and zero raw matches. All 69 bytes outside observed calls
and global-address operands agree. Whole build and nine focused tests pass.
The money body remains a stub; this result concerns the caller candidate,
not complete game behavior or raw layout.

### SEG15 guarded debt repayment

`15:$061B` checks signed available funds against Amount and positive debt,
passes the negated LongInt to money and debt adjustment in native order,
then clears the existing actor flag. The Byte actor, short-circuit guards,
32-bit negation and near/far call choices are preserved.

The complete far control emits 107 bytes/44 instructions, shape F1 1.00,
8-byte raw prefix and zero raw matches; all 91 non-call/global-address bytes
agree. Whole build and nine focused tests pass. Funds/money implementations
remain stubs, so complete execution and raw equality are not claimed.

### SCHLUSS parent attachment of coordinate lists

`13:$2D49` walks both coordinate lists, asks GFX `$1E62` for each parent
code, finds the parent node, and prepends the child pointer to First (`$358`)
or Second (`$35C`). The coordinate Word fields are at 3 and 5, and Next at
8. Both nested-list allocators now call the verified GetMem provider. The
12-byte local view fits both native allocation sizes without new storage.

The complete near control emits 188 bytes/61 instructions, shape F1 1.00,
5-byte raw prefix and zero raw matches. All 156 non-call/global-address bytes
agree. Whole build and nine focused tests pass. Normal execution and raw
layout remain unverified.

### SCHLUSS packed binary list reader

`13:$304F` clears the old packed list, reads W6F18, then allocates and reads
each 13-byte node and prepends it with Next at offset 9. This native reversal
of file order is preserved. The reviewed BlockRead/GetMem contracts apply;
I/O checking follows the native caller and is restored after the procedure.

The complete near control emits 129 bytes/50 instructions, shape F1 1.00,
5-byte raw prefix and zero raw matches; all 101 bytes outside observed calls
and global-address operands agree. Whole build and nine focused tests pass.
Raw layout and complete execution remain unverified.

### SCHLUSS second image refresh forwarder

`13:$0218` is a separately measured twin of `$01DF`: hide Bild and forward
the form at `$6EEE` to `$0E68` using its reviewed Pointer receiver contract.
The complete far control emits 34 bytes/13 instructions, shape F1 1.00,
5-byte raw prefix and zero raw matches. All 22 non-call/global-address bytes
agree. Whole build and nine focused tests pass. The refresh callee remains
a stub, so neither complete behavior nor raw equality is claimed.

### SEG15 balance guard uses existing code-typed data cells

`15:$0191` reads Byte `$70` and Byte `$1479`, returning the actor's signed
balance only in normal mode for an actor from 1 through the count. The
fallback is LongInt 100000000. The Byte loads and the startup Byte store at
`0:$1F14` establish widths independently of segment-34 contents. Existing
DataVal.Pair0070[0] and DataVal.Data1400[$79] supply these storage views;
no new global is allocated. Their current initial contents are not evidence:
DataVal is still generated from the encoded iterated segment pending its
owner's loader fix. This change makes no assertion about those initial values.

The balances use a 1..8 LongInt view over existing MAP.Pad6F30; the native
indexed displacement is `$6F2C`, so actor one addresses `$6F30`. The complete
control emits 84 bytes/26 instructions, shape F1 1.00, 6-byte raw prefix and
zero raw matches; all 76 non-global-address bytes agree. Whole build and ten
focused tests pass, including native width/storage binding checks. Raw layout,
initial data correctness and complete game execution remain unverified.

### SEG15 construction-transfer argument widths

`15:$1D21` reads two Word coordinate arguments at BP+$12/+$10, three Bytes
at BP+$E/+$C/+$A, and a signed LongInt at BP+6/+8, then `retf 14`.
Native callers `5:$3CE7..$3CFD` and `21:$16A6..$16D8` push exactly those
seven words, with the three one-byte loads remaining Byte arguments.
A separate typed DCC witness reproduces every formal offset/width and cleanup.
Integer coordinates preserve the observed Word ABI; these pushes alone do
not uniquely prove signedness. Amount's negation proves signed arithmetic.

The header now names X/Y, Kind/Actor/Code and Amount. There are no existing
reconstructed callers using the old seven-Word declaration. The body is still
a stub and earns no match. Whole build and ten focused contract tests pass.
This independently confirms the other lane's prototype hint.

### SEG15 packed actor-state initialization

`15:$0918` allocates 136 bytes through the existing G6F24 pointer and
initializes the eight-element packed arrays in native order. The LongInt
arrays begin at 8, `$40` and `$60`; Byte arrays occupy `$28/$30/$38`, and
Boolean flags occupy `$80..$87`. Each flag compares the code-typed actor
count with the signed Integer loop index. The final zero overwrites Kinds[1]
at offset zero, matching native rather than adding a separate field.

The complete near control emits 201 bytes/65 instructions, shape F1 1.00,
8-byte raw prefix and zero raw matches. All 189 non-call/global-address
bytes agree, including frame slots, field biases and Boolean conversion.
Whole build and ten focused tests pass; the generated near-scope check covers
this helper. Initial DataVal contents and complete execution remain unverified.

### Read-only iterated data cross-check

A scratch-only expansion consumed all 11,641 encoded bytes as 257 records
and produced 19,074 logical bytes, SHA-256
`ae8ff2e0ca5d2ad616c367e096586f98b3f774f9b8aeb86010444f66dc50f423`.
Logical `$70` is zero and `$1479` is eight, consistent with the code-typed
mode/count accesses. No loader or generated data unit was patched. The
canonical loader fix remains in its owner's lane; encoded bytes still do
not establish logical VMTs, rectangles or initial values in current DataVal.

### SCHLUSS packed placement insertion

`13:$1C7D` allocates a 13-byte node, stores two zero-extended Byte coordinates
at 1 and 3, chooses Word field 5 from mode or the 20-byte tile record, writes
the remaining Byte arguments at 7 and 8, then prepends and increments W6F18.
The leading byte is intentionally left uninitialized, exactly as native.
Byte parameter widths are established by the callee loads and the `$15D9`
caller's Byte pushes, with unchanged `retf 8`. Existing MAP/DataVal owners
supply all storage; no initialized data contents are inferred from encoded bytes.

The complete far control emits 136 bytes/42 instructions, shape F1 1.00,
7-byte raw prefix and zero raw matches. All 118 non-call/global-address
bytes agree, including the packed fields and mode branch. Whole build and
ten focused tests pass. Raw layout, initial data correctness and complete
execution remain unverified.

### SCHLUSS cleanup and activation callback

`13:$0180` cleans up the form, brings the control at `$6532` to front,
calls DATWIN `$24B7`, then calls BAUFEN `$3850` when form byte `$F8A` is
nonzero. The flag is an existing private-byte view at `$DF6`. The two game
callees' own bytes and no-argument contracts were reviewed.

A named-method control identifies native `29:$201C` as BringToFront: all
18 non-call bytes of its complete 22-byte body agree. Show is rejected;
SendToBack differs in the Boolean argument. The resolved runtime dynamic
dispatch entry `33:$21AF` also matches all 11 bytes. No VMT contents are
inferred from encoded DGROUP data.

The complete callback control emits 51 bytes/17 instructions, shape F1 1.00,
5-byte raw prefix and zero raw matches; all 29 non-call/global-address bytes
agree. Whole build and ten focused tests pass. Existing game callee stubs
and the cleanup reload gap still limit complete execution; raw layout is
not claimed.

### SCHLUSS parent binary list reader

`13:$313E` clears the old parents, reads W552C and the complete 868-byte
allocations, resets each node's nested list heads, relinks in file order,
and clears the final Next at `$360`. The native zero-count dereference is
preserved; no invented guard changes its behavior. BlockRead/GetMem and the
head reset contracts were reviewed before selecting those calls.

The complete near control emits 262 bytes/95 instructions, shape F1 1.00,
5-byte raw prefix and zero raw matches. All 202 bytes outside observed
call/global-address operands agree, including packed fields and frame slots.
Whole build and ten focused tests pass. Initial data, raw layout and complete
execution remain unverified.

### SCHLUSS first coordinate node constructor

`13:$1A08` allocates 44 bytes, initializes the three Byte arguments and
native fields in order, computes the proximity flag, prepends, increments
W6F1A, and attaches the child to its parent's First list. Coordinate slots
remain uninitialized while their count is zero. Existing GFX 16/20-byte
views supply tile fields; the flag view is bounded by MAP.Pad64F6 and starts
at `$64F6+$13=$6509`.

GFX `$1706` was read in full: it returns a radius 1..4 or `$FFFF`. The caller
preserves the unchecked Word-index wrap in the latter case. Its Integer
coordinate arguments, Word result and `retf 8` agree with the declaration.
The other callees' own contracts are already reviewed.

The complete far control emits 310 bytes/96 instructions, shape F1 1.00,
7-byte raw prefix and zero raw matches. All 262 bytes outside observed calls
and global-address words agree. Whole build and ten focused tests pass;
raw layout and complete execution remain unverified.

### SCHLUSS second coordinate node constructor

`13:$1B3E` allocates 27 bytes, computes the reviewed proximity flag, fills
the remaining packed fields in native order, prepends, increments W6F1C,
and attaches the child to its parent's Second list. The three incoming
arguments are Bytes, with unchanged six-byte stack cleanup. Existing GFX
views and bounded MAP storage supply all operands.

The complete far control emits 319 bytes/98 instructions, shape F1 1.00,
7-byte raw prefix and zero raw matches. All 271 bytes outside observed calls
and global-address operands agree. Whole build and ten focused tests pass.
The source is a candidate; raw layout and complete execution remain unverified.

### SEG15 placement and signed actor-state accumulation

`15:$15D9` preserves the Byte from G5514 before inserting the packed
placement, then updates the corresponding actor record for values 2 through
the code-typed actor count. The category is ShortInt: native byte load plus
`cbw` precedes the four-byte index scale. The tile contribution is a signed
Word at offset 6 in a 20-byte record, widened to LongInt before addition.
The four incoming arguments occupy byte slots at BP+$A/$8/$6/$4.

The pointer at `$6512` is an existing view at `$64F6+$1C` in MAP.Pad64F6.
Actor records have a 52-byte stride and thirteen LongInt entries; the lower
actor bound two reproduces the native `$68` bias. These are views, not new
storage allocations. The reviewed `$1C7D` insertion takes the same four bytes.

The complete near control emits 171 bytes/65 instructions, shape F1 1.00,
22-byte raw prefix and zero raw matches. All 157 non-call/global-address
bytes agree, including signed extension and record bias. Whole build and
ten focused tests pass; generated near-scope checks include this helper.
Initial data, raw layout and complete execution remain unverified.

### SCHLUSS packed placement unlink and disposal

`13:$2153` removes the matching pointer from the packed list, retaining the
native head/non-head branches and Boolean found slot. It follows unaligned
Next at 9, frees exactly 13 bytes through the reviewed runtime, and decrements
W6F18 once on a match. Nil heads and missing pointers remain no-ops.
The incoming four bytes are now exposed as Pointer.

The complete far control emits 240 bytes/75 instructions, shape F1 1.00,
5-byte raw prefix and zero raw matches. All 204 non-call/global-address bytes
agree, including frame offsets and branch directions. Whole build and ten
focused tests pass; complete execution and raw layout remain unverified.

### SEG15 dispatch-selected coordinate lookup

`15:$169A` normalizes the coordinates through the fully reviewed GFX `$154C`
contract, reads the tile class Word at `$A` of its 20-byte record, and scans
the first list for dispatch byte zero or the second for bytes one/two. The
native result remains uninitialized if no match is found; no nil default is
invented. The existing DataVal span at `$12CA` supplies a bounded nine-byte
view at `$1341` (offset `$77` in its 128 bytes). Logical scratch expansion
cross-checks the dispatch bytes; current generated initial data is still open.

The complete far control emits 262 bytes/89 instructions, shape F1 1.00,
20-byte raw prefix and zero raw matches. All 244 non-call/global-address
bytes agree. Whole build and ten focused tests pass. No previous reconstructed
caller used the old procedure signature; it now returns Pointer. Raw layout
and complete execution remain unverified.

### SEG15 dispatch-selected node flag update

`15:$1A66` normalizes coordinates through the reviewed GFX `$154C`, selects
the existing `$1341` dispatch byte through the tile class Word, and updates
field 2 of the matching node in the first or second list. The final Next
load executes even after a match, as native does. Two pointer locals, Boolean
found slot and the two-Word coordinate record retain the 14-byte frame.

The two coordinate arguments occupy Words and the flag occupies Byte BP+4,
with unchanged `ret 6`. The complete near control emits 248 bytes/83
instructions, shape F1 1.00, 20-byte raw prefix and zero raw matches. All
230 non-call/global-address bytes agree. Whole build and ten focused tests
pass, including generated near scope. Current initial data, raw layout and
complete execution remain unverified.

### SCHLUSS first nested removal binds to FreeMem

Both `$2243` frees resolve to the reviewed runtime `33:$019C` and release
eight-byte Data/Next nodes. Two addressless no-op placeholders are removed.
An outer nonempty guard retains the original receiver across the initial
branch; the earlier Exit spelling emitted an extra three-byte LES reload
(252 bytes/80 instructions) and was rejected.

The complete corrected far control emits 249 bytes/79 instructions, shape
F1 1.00, 102-byte raw prefix and zero raw matches. Every one of the 241
non-call bytes agrees, including all frame/field offsets, pointer comparisons
and branches. Whole build and ten focused tests pass. Raw equality and
complete execution remain unverified.

### SCHLUSS second nested removal binds to FreeMem

`13:$233C` is independently measured with both calls bound to runtime
`33:$019C`, releasing eight-byte nodes by their Data key. Its two no-op
placeholders are removed. The same outer guard preserves the native receiver.

The complete far control emits 249 bytes/79 instructions, shape F1 1.00,
102-byte raw prefix and zero raw matches. All 241 non-call bytes agree.
Whole build and ten focused tests pass; raw layout and complete execution
remain unverified.

### SCHLUSS first coordinate node removal

`13:$1E6D` removes a child by its two Byte coordinates, deletes its
parent's First backreference using the now-bound nested remover, then
unlinks and frees the 44-byte allocation. It decrements W6F1A once on
a match and preserves the native head/non-head branches and found slot.
All eight direct callees resolve to the reviewed GFX lookup, parent lookup,
nested removal and runtime free identities.

The complete far control emits 371 bytes/115 instructions, shape F1 1.00,
5-byte raw prefix and zero raw matches. All 303 bytes outside observed call
and global-address operands agree. Whole build and ten focused tests pass;
raw layout and complete execution remain unverified.

### SCHLUSS second coordinate node removal

`13:$1FE0` removes a child by its two Byte coordinates, deletes its
parent's Second backreference using the now-bound nested remover, then
unlinks and frees the 27-byte allocation. It decrements W6F1C once on
a match and preserves the native head/non-head branches and found slot.
All eight direct callees resolve to the reviewed GFX lookup, parent lookup,
nested removal and runtime free identities.

The complete far control emits 371 bytes/115 instructions, shape F1 1.00,
5-byte raw prefix and zero raw matches. All 303 bytes outside observed call
and global-address operands agree. Whole build and ten focused tests pass;
raw layout and complete execution remain unverified.

### SCHLUSS near text line-skip helper

#### Claim and confidence

`MAIN 0x000D023A` is a 48-byte near helper that repeats ReadLn. The native
caller at `$03E1` pushes BP as a lexical-parent frame word. The helper never
reads that word: its count is BP+6 and Text pointer BP+8, with `ret 8`.
The source reifies the unused physical word as ParentFrame, rather than
claiming recovery of the original nested declaration. The old malformed
near note, far scope and Far2A0 no-op binding are corrected. The existing
retention-call template uses the corrected argument order; no root is added.

#### Inputs

- Reference: `original/holiday.exe`, SHA-256 `dfdfe07f7cc34cc1717c1a1419f2ab773a13d074e8bbcb0d33659c3e6575dd07`.
- Canonical unit: `src/main/SCHLUSS.PAS`, SHA-256 `64f31a7f962adbb7993b519607a8322f536ccd6fca311a58ba6cde64f1b3608c`.
- Probe: `.scratch/read-lines-probe.pas`, SHA-256 `834eba2f7ab09ad40c4c0b2ce5405dbe97382a9426f5e4f5501d9583200cf42e`.
- Compiler: pinned Delphi 1.0 Docker profile, `-$S-`, private `{$F-}`, local `{$I-}`.

#### Evidence

`tools/byte_match.py --target 13:0x023a --source .scratch/read-lines-probe.pas
--tag g09-023a` emits 48 bytes/18 instructions, shape F1 1.00, a 32-byte
raw prefix and zero raw matches. All 44 non-call bytes agree. The typed
ReadLn control resolves to the reviewed runtime `33:$08EF`; its 35-byte
entry agrees in all 29 non-call/code-address bytes. Its line parser agrees
in 30/34 bytes, and both excluded continuation pointers resolve to the
corresponding parser entries. Receipts are `.scratch/023a-measure.log` and
`.scratch/readln-provider.json`. Whole build and eleven focused tests pass.

#### Interpretation and next action

This proves the reconstruction's runtime choice and physical helper ABI,
not original source nesting, raw linked identity or complete execution.
Local I/O checking matches native and is restored afterward. When `$0288`
is reconstructed, retain its observed parent-frame push and measure that
caller's complete body separately. Current initial-data correctness remains
an integration dependency.

### SCHLUSS stored slots are coordinate pairs

The full `2:$122F` callee uses Word BP+6 as the row multiplier and Word
BP+8 as the column, then returns `retf 4`. The `$267E` caller pushes the
two adjacent Words from each four-byte slot. These are coordinate values,
not callback addresses. The constructor's F17 view now uses GFX.TCoord6;
the prior callback wording is corrected. Five four-byte slots at `$17`
still end at count byte `$2B` in the 44-byte allocation.

The revised complete constructor control remains 310 bytes/96 instructions,
shape F1 1.00, with all 262 non-call/global-address bytes agreeing. All 310
emitted control bytes are also raw-equal to the prior constructor control:
this corrects an unused field's interpretation without changing code.
Whole build and twelve focused tests pass, including the native coordinate
payload check. This is not raw equality with the original executable.

### SEG15 coordinate-slot cleanup and record ABI gap

`15:$267E` handles tile classes zero/one, finds the node by coordinates,
and clears each stored coordinate pair through the reviewed `2:$122F`.
That callee indexes row BP+6 and column BP+8 as Words and returns four bytes.
The current DATEN declaration exposes two Words. Passing them separately
recomputes the slot index and expands branches: 205 bytes/70 instructions
against native 188/64. Direct procedural casts are rejected by Delphi 1.

The retained nested-with spelling emits 191 bytes/65 instructions, shape
F1 0.96, a one-byte raw prefix and zero raw matches. It adds one
`add di,19`, changes the two push offsets from 21/19 to 2/0, and reserves
four unused frame bytes (16 versus 12). The original local offsets remain
unchanged. A structural assertion maps every original instruction and branch,
checks identical coordinate payloads and all remaining operand identities,
and confirms the extra frame space is never addressed. This assumes valid
stack space and is not a formal PROVEN verdict. Receipt:
`.scratch/267e-with-check.json`; control log `.scratch/267e-with-measure.log`.

A rejecting/interface control changes the callee to one four-byte record
by value. It emits exactly 188 bytes/64 instructions, shape F1 1.00, with all
176 non-call/global-address bytes agreeing. That declaration belongs to
DATEN and was not changed in this lane. The retained source calls the existing
two-Word interface correctly and records the three-byte/four-frame-byte gap.
Whole build and twelve focused tests pass, including private near scope.
The bounded follow-up is to unify that coordinate-record declaration and
remeasure the caller. Initial data and complete execution remain unverified.

### SEG15 nested cell-clear helper

`15:$276F` is nested in `$280B`: BP+4 is the lexical-parent frame word,
BP+6/+8 are coordinate Words, and the return pops six bytes. It updates
LongInt parent slot `-$1C`, clears five map planes in native order, and
forwards coordinates to ANIM `$6975/$6C5A`. Both callee bodies were decoded:
`$6975` compares the two Word arguments with slot coordinates; `$6C5A`
ignores their values; both return four bytes.

The enclosing native frame is 36 bytes. A bounded packed frame view puts
Accum eight bytes into that frame, exactly at BP-$1C. Its other 32 bytes
remain opaque. The source now uses a real nested procedure and compiler
static link, with a binding-only row pointing at its single definition.
The parent's main body is still empty. An assertion confirms metadata counts
the helper as a candidate and the parent main as an empty stub; no root or
extra parent call is introduced.

The complete nested control emits 156 bytes/47 instructions, shape F1 1.00,
10-byte raw prefix and zero raw matches. All 134 non-call/global-address
bytes agree, including SS-relative parent accesses and near cleanup.
Whole build and twelve focused tests pass, including private scope.
The parent main and the first ANIM callee remain stubs; complete execution,
initial data and raw layout remain unverified.

### SEG15 placement footprint mutation

`15:$1B5E` looks up the parent, walks the footprint with Byte loop variables
and truncated Byte bounds, accounts for old subtype `$0C`, writes `$1F`,
selects its variant from the first Word of shape record 31, and stores the
actor. It preserves per-cell draw order, both region redraw calls and the
final packed placement insertion. Kind/Actor are Bytes, coordinates are
16-bit integers, and Code is passed to the reviewed signed category input.
The private routine returns ten bytes; its frame is eight bytes.

GFX `$1D10`, DARSTELL `$21F9` and UEBERMAP `$1624` bodies were reviewed for
argument widths and cleanup. The latter receives four Words and a far
receiver; the existing typed-dereference address form preserves its native
LES/push pair without creating a wrapper or allocation. Existing GFX/SCHLUSS
views provide shape fields and the parent's Word counter at `$354`.

The complete near control emits 451 bytes/164 instructions, shape F1 1.00,
11-byte raw prefix and zero raw matches. All 397 bytes outside observed calls
and global-address operands agree, including loop slots, bounds, random
record offset and draw order. Whole build and twelve focused tests pass.
Raw layout, initial data and complete execution remain unverified.

### SCHLUSS highscore activation callback

`13:$01B3` enables the highscore receiver, disables the current form stored
at `$6EEE`, and forwards the receiver at `$6EE0` to HIGHSCOR `$2579`.
The latter's own body loads one far receiver from BP+6 and returns four
bytes. Its current two-Word declaration belongs to another unit; the local
view passes the same segment/offset payload without allocating storage.
Both existing form-pointer views remain bounded by their MAP storage.

The named Enabled setter control matches all 38 non-call bytes of the
42-byte native setter at `29:$1CB8`. The complete pointer-interface callback
control emits 44 bytes/18 instructions, shape F1 1.00, with all 26 bytes
outside calls/global operands equal. The retained two-Word interface emits
46 bytes/17 instructions, a seven-byte raw prefix and zero raw matches.
Its two direct memory pushes replace the native LES/push pair; an assertion
checks identical far-pointer payload and remaining instruction operands,
with no additional locals. This is a two-byte code gap, not a byte match.
Whole-program build and twelve focused tests pass. HIGHSCOR prototype
unification is the next step for closing the gap; initial data, raw layout
and complete execution remain unverified.

### SCHLUSS form display setup

`13:$0F52` calls DATWIN `$24A0`, HAUS `$077A`, DATEN `$2970(14)`,
Forms.Application.ProcessMessages, receiver preparation `$09A5`, TForm.Show
and receiver refresh `$0E68` in native order. The three game callees' own
bytes establish no-argument/no-argument/one-word cleanup; `$2970` uses the
argument's low byte. `$09A5` reads a far receiver at BP+6, so its declaration
now takes Pointer, preserving both existing caller payloads and cleanup.

The native initializer `29:$6E9E` calls `30:$5E6A` with class reference
`30:$0D6E` and stores its result at `$74CA`. The class reference contains
TApplication and Forms names. The named ProcessMessages control agrees in
all 19 non-call bytes of its full 23-byte body; HandleMessage rejects that
identity. The named Show control agrees in all 21 non-call bytes of its
complete 29-byte body, including its two distinct calls. Canonical Forms
storage supplies Application; no new global or substitute library body is
introduced.

The complete callback control emits 65 bytes/24 instructions, shape F1 1.00,
four-byte raw prefix and zero raw matches. All 35 non-call/global-operand
bytes agree. Whole build and twelve focused tests pass. Preparation and
refresh bodies remain stubs; raw layout, initial data and full execution
remain unverified.

### SEG15 map removal bookkeeping

`15:$0D00` reads four bounded neighbors, resolves the current parent ID,
and removes an isolated parent with at most one tile. Otherwise it decrements
the parent's Word count at `$352` and conditionally clears the shared half-map
ID. The odd/even row branches preserve signed Integer remainder and the
native 250-row boundary, including the native odd-row predecessor access.
Coordinates are Byte parameters with unchanged four-byte far cleanup.

The three callees are the reviewed GFX tile lookup and SCHLUSS parent lookup
and removal. Existing MAP grids and SCHLUSS parent layout own every operand;
no storage or helper is added. The complete control emits 474 bytes/180
instructions, shape F1 1.00, 29-byte raw prefix and zero raw matches.
All 444 bytes outside direct calls/global-address operands agree, including
branch displacements, local slots and field offsets. Whole build and twelve
focused tests pass. Raw layout, initial data and complete execution remain
unverified.

### SCHLUSS mouse press dispatch and private geometry

`13:$1613` is the published BildMouseDown method. It calls Slot6 on five
embedded 278-byte objects in short-circuit order, refreshing Bild only after
a successful Boolean result. The existing OPTION dispatch type supplies its
nine field bytes, near VMT pointer at +9 and Boolean slot at VMT+$1C.
The unused numeric alias is removed; the published method owns the body.

The constructor at `24:$083B` was decoded, and five native constructor sites
pass VMTs `$2522/$2546/$256A/$258E/$25B2` for fields `$1A4/$2BA/$3D0/$4E6/$5FC`.
Scratch expansion of iterated DGROUP gives 278-byte VMT extents. Walking its
logical segment-word relocation chains resolves all five Slot6 entries to
DATEN `2:$14C1` and Slot7 entries to `2:$14F7`. Both callee bodies read the
same coordinate/pointer payload, return Boolean and pop twelve bytes.
Encoded segment-34 offsets were not used as logical data.

Private form storage now names the first five dispatch blocks after the
16-byte reference prefix. The opaque tail starts at `$712`; its old flag
indices are adjusted by `$57E`, preserving `$F8A/$F8D` and the original
3578-byte private extent. OPTION is visible in SCHLUSS's interface for that
shared type. No constructor, allocation or extra call is introduced.
Record/cast views emitted five redundant LES reloads; direct class fields
remove them without a helper frame.

The complete method control emits 205 bytes/70 instructions, shape agreement
1.00, 197-byte raw prefix and zero raw matches. All 201 bytes except the one
direct call's operands agree, including every indirect slot, field, branch
and argument offset. The complete stock Refresh callee at `29:$22C6` matches
all nineteen bytes. Whole build and thirteen focused tests pass; the new
linked-method regression checks those operands and the resolved stock callee.
Raw placement, initial data and complete execution remain unverified.

The generated layout inventory currently labels all 35 segments code=false,
including code segments whose native flags have bit 0 clear. The bounded
scratch scans used native flags, not that label; the shared loader remains
untouched in this lane.

### SCHLUSS mouse release dispatch

`13:$16E0` is the published BildMouseUp counterpart of `$1613`, using
Boolean VMT slot `$20` on the same five embedded objects. Expanded VMT
relocation chains resolve each entry to DATEN `2:$14F7`; its own body
forwards the coordinate/pointer payload, returns Boolean and pops twelve
bytes. The existing OPTION Slot7 declaration supplies that ABI. Bild is
refreshed only after the first successful short-circuit result. The unused
numeric alias is removed.

The complete method control emits 205 bytes/70 instructions, all instruction
shapes equal and all 201 bytes except the final direct-call operands equal.
Every indirect slot, field, branch and parameter operand is checked. There
are zero raw matches; raw prefix is 197 bytes. The linked-method regression
now checks both callbacks and the complete nineteen-byte stock Refresh
callee. Whole build and thirteen focused tests pass. Initial data, raw
placement and complete execution remain unverified.

### SEG15 ten-category matrix projection

`15:$0780` projects ten signed LongInt inputs through a 10-by-10 signed
16-bit matrix at `$6502`, dividing by signed LongInt `$64FE`. A single
LongInt carry persists across all one hundred products. Each quotient
updates its output category; each signed remainder updates the carry,
with one-unit correction when carry reaches the divisor. A total precedes
the ten output values, and the completed 44-byte record replaces the input.
All 56 local-frame bytes, loop widths and native arithmetic ordering are
preserved. The sixteen-byte parameter view stays within MAP.Pad64F6;
no new global is allocated.

The named LongInt arithmetic controls bind the existing stock multiply and
divide routines. Multiplication has 59/61 non-call bytes equal. Division
has 162/166 equal outside one call and its external error-branch operand;
both error paths dispatch code 3 through the same error-handler structure
(27/37 prefix bytes equal outside global/code-table addresses). The target
of its indexed error table moves with the handler. Explicit Move was
rejected: it selects an overlap-aware library routine. Record assignment
selects the native forward-copy helper, whose complete 24-byte body is
raw-byte identical in the control. This helper is library evidence only.

The complete caller control emits 306 bytes/105 instructions, shape F1 1.00,
67-byte raw prefix and zero raw matches. All 272 non-call/global-operand
bytes agree. Whole build and thirteen focused tests pass. Raw layout,
initial data and complete execution remain unverified.

### SCHLUSS media-finish mode dispatch

`13:$17AD` clears its active Byte guard at `$F8C`, dispatches modes 0/1
from `$F8B`, stops/ejects/closes Filmplayer and hides Panel1. Mode 0 forwards
the receiver to `$1340`; mode 1 cleans the current form, calls GFX shutdown
`6:$3974`, then Halt(0). The common tail resumes SOUND `$254F` only when the
guard was active. The GFX callee's complete body was read and returns no
argument bytes; `$1340`'s own entry reads the same far receiver at BP+6.

A packed reference view spans `$000..$F8C`, within the existing form extent.
Its fields resolve Panel1 `$180`, Filmplayer `$184`, mode and active guard.
A var record formal keeps the same far-pointer ABI and removes the three
redundant LES loads produced by the Pointer/cast spelling. All four local
callers now pass typed receiver references. Published key and panel-click
forwarders are both checked against their complete native non-call bytes.
No object, wrapper, frame padding or global storage is added.

Named stock controls match 196/208 bytes for Stop, 234/246 for Eject and
236/248 for Close, excluding direct call operands only. Control Hide matches
15/19 outside its setter call, and every indirect operand remains checked.
The complete game control emits 197 bytes/66 instructions, all shapes equal,
40-byte raw prefix and zero raw matches. All 143 bytes outside direct calls
and the one current-form address agree. Whole build and thirteen focused
tests pass. Shutdown/next-state callees remain incomplete; raw layout,
initial data and complete execution remain unverified.

### SCHLUSS ending movie startup

`13:$0E68` sets Height=330 and Width=442, shows Image1, clears media active
and selects mode 1, drains messages, focuses/enables the form at `$6624`,
pauses SOUND, assigns the ending AVI path, opens/plays Filmplayer, marks it
active, drains messages again, then shows/raises Panel1. Named controls
prove the complete 34-byte Height and Width setters raw-byte identical;
reversing their identities was rejected by their argument/field operands.
Control Show agrees in 54/58 bytes outside its one direct call. The native
`$6624` CreateForm site passes class reference `0:$3B2D`; its VMT slot `$78`
resolves to `30:$56FE`. That callee's visible/enabled gates were read, and
the named TForm.SetFocus control emits the same virtual slot and payload.

The movie view now names Timer1/MusikPlayer/Image1 inside its former opaque
gap, preserving all offsets and its `$F8D` extent. All three local callers
pass the same typed receiver reference. The path at `$502A` is a string[144]:
both native assignments at `0:$1A84/$1AAD` pass limit `$90`. Its complete
145-byte extent ends at `$50BB`, crossing the generated MAP layout boundary
from Pad4F9C into the first 43 bytes of TileAnchorA. The read-only pointer
view uses those existing contiguous layout spans; it allocates no object
and does not infer native object ownership from their generated names.
The code literal is exactly the native length-prefixed ABEnde.avi string.

Named MPlayer controls agree in 370/394 bytes for Play outside calls. Open
agrees in 700/776 outside calls, indexed device-table addresses and the
exception reference. Logical DGROUP relocation walks prove both complete
52-byte tables contain the same thirteen device names, from empty through
WaveAudio; the first string begins exactly after each table. The exception
reference names EMCIDeviceError in both images. Thus excluded data operands
have independent contents/provider evidence. The shared loader is untouched.

The complete game control emits 234 bytes/80 instructions, shape agreement
1.00, thirteen-byte raw prefix and zero raw matches. All 166 bytes outside
calls/global/code-string operands agree, preserving every virtual slot,
field, stack offset and flag write. Whole build and thirteen focused tests
pass. The latest broader check ran 143 tests with the same seven baseline
native-recovery failures, expected generated-status failure and one skip;
Ruff passed. Initial data, raw layout and complete execution remain unverified.

### SCHLUSS playback completion and music loop timer

`13:$187F` is the published Timer1Timer handler. When the movie-active guard
is set and its position reaches its length, it forwards the form reference
to `$17AD`. The music guard independently checks the same completion
condition. On music completion, a differing filename triggers Eject, path
assignment and Open; Play runs whether the filename already matched or was
changed. Getter call order remains Position before Length. The named getter
controls agree in 90/94 and 96/104 bytes outside direct calls, respectively;
their native status item values are 2 and 1. Both complete callees were read.

The music prefix at `$4F06` is bounded by the native `0:$18F4` assignment's
`$90` limit. Its 145-byte view starts at Pad4E8C+$7A and fits within that
268-byte MAP span. Both code constants are the exact native length-prefixed
endeloop.mid string. The native filename comparison remains case-sensitive,
and the two concatenations retain the full 512-byte temporary frame.
The unused numeric alias is removed; the published method owns the body.

The complete control emits 267 bytes/101 instructions, all shapes equal,
23-byte raw prefix and zero raw matches. All 203 bytes outside direct calls
and independently checked path/literal addresses agree. The linked-method
regression checks the complete branch/stack/field operands and both literal
payloads. Whole build and fourteen focused tests pass. Initial data, raw
layout and complete execution remain unverified.

### SEG15 periodic list event checks

`15:$0002` walks the 44-byte and 27-byte lists rooted at `$6F10/$6F14`.
The first schedule compares the signed day with `(LongInt(X)+Y) mod 30`;
its event threshold is `LongInt(F10)*100 div Shape20.S6`. The second uses
`LongInt(X)*Y mod 30` and Byte F15 against Random(100). F10 and Shape20.S6
are read as signed 16-bit values. Callback coordinates are pushed Y then X,
and each Next pointer is read after its possible callback, exactly as native.

Both resolved callbacks target EREIGN `18:$1A25`, not an identically offset
routine in another unit. Its complete own body was decoded: entry/callers
use the two coordinate words independently and its far return pops four
bytes. The existing declaration supplies that ABI. Packed read views retain
the allocator-established 44/27-byte extents and Next at +8. Heads reuse MAP,
and the 20-byte shape view reads the existing `$7372` pointer; no allocation
or substitute callee is introduced. Two pointer locals and the compiler's
reused with-record slot retain the twelve-byte frame.

The complete control emits 330 bytes/123 instructions, all shapes equal,
five-byte raw prefix and zero raw matches. All 284 bytes outside direct calls
and absolute globals agree, including signed extensions, division/remainder,
threshold order, fields, branches and cleanup. Whole build and fourteen
focused tests pass. Event dispatch and the larger simulation caller remain
incomplete; initial data, raw placement and complete execution are unverified.

### SEG15 state block writer

`15:$33E5` performs nine BlockWrite transfers in native order: the 411-byte
state at `$6F20`, 136-byte state at `$6F24`, eight actor flags, four 32-byte
numeric tables at `$6F30/$6F50/$6F70/$6F90`, then two period words at
`$6FB0/$6FB2`. The pointer views reuse MAP.Pad1786 and G6F24; every direct
buffer extent fits G6F28 or the 132-byte Pad6F30 span. The previously reviewed
allocators establish both pointed-to state extents. There is no allocation,
new storage, result-variable argument or I/O check inserted. The local
`{$I-}` scope is restored with `{$I+}`.

All nine native calls resolve to System `$0CBE`;
all nine control calls share its corresponding named compiler builtin.
The stock writer agrees in 91/97 non-call/global bytes and the reader in
98/104. Thus identical caller instruction shapes are not mistaken for a
read/write identity. The complete game control emits 200 bytes/103
instructions, all shapes equal, 10-byte raw prefix and zero raw matches.
All 146 bytes outside calls and independently bound buffer addresses agree.
Whole build and fourteen focused tests pass.

Initial data, raw placement and complete save/load execution remain unverified.

### SEG15 state block reader

`15:$34AD` performs nine BlockRead transfers in native order: the 411-byte
state at `$6F20`, 136-byte state at `$6F24`, eight actor flags, four 32-byte
numeric tables at `$6F30/$6F50/$6F70/$6F90`, then two period words at
`$6FB0/$6FB2`. The pointer views reuse MAP.Pad1786 and G6F24; every direct
buffer extent fits G6F28 or the 132-byte Pad6F30 span. The previously reviewed
allocators establish both pointed-to state extents. There is no allocation,
new storage, result-variable argument or I/O check inserted. The local
`{$I-}` scope is restored with `{$I+}`.

All nine native calls resolve to System `$0CB7`;
all nine control calls share its corresponding named compiler builtin.
The stock writer agrees in 91/97 non-call/global bytes and the reader in
98/104. Thus identical caller instruction shapes are not mistaken for a
read/write identity. The complete game control emits 200 bytes/103
instructions, all shapes equal, 10-byte raw prefix and zero raw matches.
All 146 bytes outside calls and independently bound buffer addresses agree.
Whole build and fourteen focused tests pass.

The original reader has 199 physical bytes and a 200-byte virtual instruction
extent. NE minimum allocation is 13685 against 13684 encoded code bytes;
the final RETF high byte is the loader's one zero-filled byte. Comparison
uses the existing public procedure decoder's virtual tail and checks the
complete cleanup immediate 4. The two dedicated virtual-tail tests pass,
including rejection of a nonzero high byte. Physical inventory size remains
199; neither file nor linked raw identity is claimed.

Initial data, raw placement and complete save/load execution remain unverified.

### SEG15 initial finance and list state

`15:$3271` seeds actors 2..8 and their projections from the old initial
funds before its mode case. Mode 0 doubles the limit, mode 1 retains it
including the native self-assignment, and mode 2 halves it; each selected
case derives initial funds by signed division of the resulting limit by 2
and writes the two Byte flags. Other mode values preserve those cells.
Actor one is seeded afterward. The following loop clears all eight debts
and flags, then resets periods, three list heads, parent state and both
allocated state blocks in native order. The loop variable retains its
two-byte frame and native Byte narrowing at actor calls.

All operands reuse bounded views: the 24-byte Pad64C2 parameter record,
32-byte balance prefix of Pad6F30, eight-byte G6F28 flag array, two-byte
Data0000_008C mode, and existing DataVal Byte cells `$65/$133C`. No storage
or callee is introduced. Every game callee was previously recovered and
measured in this lane; their near/far scopes and prototypes are preserved.
The complete control emits 341 bytes/100 instructions, all shapes equal,
fifteen-byte raw prefix and zero raw matches. All 199 bytes outside direct
calls and global operands agree, including case branches, bounds, narrowing
and the self-assignment. Whole build and fourteen focused tests pass.
Initial data, raw placement and complete execution remain unverified.

### SEG15 saturated balance updates

`15:$01E7` preserves the mode/actor guards, signed positive/negative saturation
at LongInt limits, ordinary mixed-sign addition and actor-one display. For
other actors, negative changes receive the native late mode-1/mode-2 rebate
using signed division by 6/3, after saturation; no new final clamp is added.
Balances reuse the 32-byte Pad6F30 prefix, guards use the established Byte
cells `$70/$1479`, and the mode uses the bounded two-byte `$8C` view.
The pointer at `$7352` is read through the bounded eight-byte
Pad734E view (four opaque prefix bytes then its pointer). It supplies the length-prefixed currency text, as proven
by its direct short-string append operand; no initial contents are inferred.

Both GFX callees' complete own bodies were decoded. `$11A0` is a
`function(Value: LongInt): string`: it reads BP+6/+8, writes the hidden
result destination at BP+$A and returns four argument bytes. `$2211` is a
`procedure(S: string)`: it value-copies the BP+6 string into its 256-byte
frame and returns four bytes. Current declarations in that foreign unit
still take two Words. Those entries remain its sole code owners; local
four-byte variant call views use their exact addresses and the verified
native string ABIs. No wrapper, substitute callee, global or root is added.
A direct procedural type cast was rejected by the compiler. The retained
view explicitly records the integration shortcut beside its assignments.

The direct-interface control emits 639 bytes/223 instructions, all shapes
equal; all 537 non-call/global/code-string bytes agree. The retained control
emits 659 bytes/231 instructions with a 264-byte frame instead of 256.
Its eight added instructions initialize two local code pointers; two far
indirect calls replace the corresponding direct calls. An assertion maps
every original control-flow edge and operand, verifies both pointer targets
and selector fixups against the direct control, checks the single eight-byte
temporary-buffer shift and exact space literal, and confirms that the extra
writes stay in the two local pointer slots. All original arithmetic/field/
argument operands and call payloads are preserved. Raw prefix is one byte;
there are zero complete raw matches.

This is a measured twenty-byte code/eight-byte frame gap, not byte identity.
Unifying the GFX string declarations permits direct calls and removes this
gap; their bodies remain stubs in this branch. Whole build and fourteen
focused tests pass. Initial data, raw layout and full execution remain
unverified.

### SEG15 placement purchase dispatch

`15:$1D21` dispatches kind `$0C` to DATEN `$1129`, all other kinds to the
reviewed private footprint helper, then debits the supplied amount. Actor
one receives the negative nominal metadata price message and finance refresh,
followed by ANIM `17:$0153` with coordinates and the original amount words.
The latter's own body stores the two packed coordinate words at entity +0
and the LongInt amount at +$1A, returning eight bytes. A parameter alias
preserves those exact four words without stack locals or a new wrapper.
The DATEN callee's own body independently reads both coordinate words and
returns four bytes. Every call target was resolved by its segment fixup.

A Word metadata flag at +$0C in the established 20-byte record controls the
actor-one BAUFEN `3:$26B9` update, action Byte `$16` and DATEN redraw.
The BAUFEN callee's complete body reads Kind only as Byte at BP+$A and its
receiver by reference at BP+6, returning six bytes. Its current public Kind
declaration is Word. The retained caller therefore adds `xor ah,ah`; the
high argument byte is never read, and the callee's own first flag-setting
instruction precedes any conditional branch. Existing P6516/G6F04 storage,
GFX's canonical 16-byte price type and a bounded 20-byte flag view supply
all operands. No storage, helper or frame is added.

The direct Byte-interface control emits 200 bytes/74 instructions, all
shapes equal, with all 158 non-call/global bytes equal. The retained Word
interface emits 202 bytes/75 instructions. A complete instruction/edge
mapping proves the sole insertion is the two-byte widening, with every
other field, argument, branch and call payload preserved. Raw prefix is
sixteen bytes and there are zero complete raw matches. Whole build and
fourteen focused tests pass. The two-byte gap closes when BAUFEN's Kind
formal is unified; raw placement, initial data and full execution remain
unverified.

### SEG15 dispatch extent correction for $169A

The $169A lookup's earlier nine-byte dispatch view covered only classes
0..8. Reading DATEN `2:$2493` and the placement statistics caller establishes
class 11 as a native lookup input too. The consumed view now covers bytes
`$1341..$134C`, without adding storage or a range guard. Its 119-byte opaque
prefix plus twelve bytes spans all 128 bytes of PadData1200_00CA and the
first three bytes of adjacent Pair134A; their combined backing spans are
160 bytes. Expanded logical DGROUP confirms the class values 0..11 are
`0,0,1,1,2,2,2,3,1,2,2,2`; encoded offsets are not used as logical data.
This corrects the earlier claim that the complete lookup fit one 128-byte
fragment. Original allocation semantics of the split data blobs remain
unspecified, and no initial-data placement claim is added.

The enlarged-view control still emits 262 bytes/89 instructions, all
shapes equal, and all 244/262 non-call/global bytes agree. Whole build
and fourteen focused tests pass. The type-bound correction leaves the
measured algorithm unchanged; full execution and raw identity are unverified.

### SEG15 dispatch extent correction for $1A66

The $1A66 flag update's earlier nine-byte dispatch view covered only classes
0..8. Reading DATEN `2:$2493` and the placement statistics caller establishes
class 11 as a native lookup input too. The consumed view now covers bytes
`$1341..$134C`, without adding storage or a range guard. Its 119-byte opaque
prefix plus twelve bytes spans all 128 bytes of PadData1200_00CA and the
first three bytes of adjacent Pair134A; their combined backing spans are
160 bytes. Expanded logical DGROUP confirms the class values 0..11 are
`0,0,1,1,2,2,2,3,1,2,2,2`; encoded offsets are not used as logical data.
This corrects the earlier claim that the complete lookup fit one 128-byte
fragment. Original allocation semantics of the split data blobs remain
unspecified, and no initial-data placement claim is added.

The enlarged-view control still emits 248 bytes/83 instructions, all
shapes equal, and all 230/248 non-call/global bytes agree. Whole build
and fourteen focused tests pass. The type-bound correction leaves the
measured algorithm unchanged; full execution and raw identity are unverified.

### SEG15 placement statistics registration

`15:$0EDA` preserves the unused owner read, duplicate tile-ID lookups,
parent counter updates, dispatch-selected 44/27-byte node construction,
parent/global statistic additions, class-9/10 first-presence counts and final
draw. Its three arguments are Bytes in near slots BP+8/+6/+4. Word counters
at parent +$354/+$356 receive the native signed 16-bit shape contribution
through a LongInt sum, with the native truncation on store.

The allocator-established 204-byte statistic region is represented by four
44-byte groups (LongInt value plus ten entries), indexed -1..2, followed by
seven LongInts indexed 3..9. This gives the exact biased category addresses
parent +$4E/global +$2E and detail addresses parent +$C6/global +$A6. Parent
views retain the 868-byte extent and the global count/two-region/value view
retains 411 bytes. All storage stays with SCHLUSS/MAP. Twelve dispatch reads
cover classes 0..11 over the existing adjacent DataVal spans. No invalid-index
guard or change to the native default index 10 behavior is introduced.

DATEN `2:$2493` was completely decoded: it reads a Byte kind at BP+6,
returns a signed Byte in AL and pops two bytes; callers immediately sign
extend it. Its table and class-11 cases establish grouped indices 0..2 and
detail indices 3..9, retaining default 10. The foreign public declaration
is still a one-Word procedure. A four-byte local call view uses that exact
entry with the verified far function ABI, repeated at all eight native
sites. Its type is declared under F+ inside the near procedure and F- is
restored, so it cannot silently become a near callback. No helper code,
substitute entry or global is added.

The direct-interface control emits 884 bytes/322 instructions, all shapes
equal, and all 788 bytes outside calls/global operands agree. The retained
control emits 880 bytes/326 instructions with a sixteen-byte frame instead
of twelve. Four pointer-initialization instructions replace no native work;
eight indirect far calls shorten the call sites. A complete edge/operand
mapping verifies the callback target and selector fixup, all original
arithmetic/field/argument operands and the one four-byte capture-slot shift.
The original unused owner local, duplicate queries and repeated index calls
remain. Raw prefix is one byte and there are zero raw matches.

This four-byte frame/call-form gap is a measured candidate, not a raw match.
Direct DATEN signature unification removes it. Whole build and fourteen
focused tests pass; initial data, raw placement and full execution remain
unverified.

### SEG15 packed placement footprint completion

`15:$1DE9` is a near receiver routine over the established 13-byte packed
placement node. It chooses the native variant only when signed shape count
exceeds one: kinds 0/$0C/$15 multiply the signed shape contribution by the
unsigned Random result in LongInt arithmetic, kind $3B tests MapTileA at
the origin, and all other paths select zero. It retains the case order,
random call and Byte truncation.

Two Byte loops retain their truncated bounds and order. Each tile first
erases subtype $1F, restores the node's Kind and reconstructs its plane
index using the native unsigned 16-bit multiply before Byte truncation.
It then registers the completed tile statistics, redraws the full region,
updates the overview and refreshes the menu. The overview callee is
UEBERMAP `23:$1654`, whose own body reads four words and a receiver and
returns twelve bytes; MENU `16:$0123` returns no argument bytes. Both own
bodies were read. Existing GFX/DARSTELL bindings supply the other calls.
The caller intentionally narrows node coordinates at the Byte registration
boundary, while redraws retain their original signed 16-bit words.

The complete control emits 596 bytes/205 instructions, all shapes equal,
24-byte raw prefix and zero raw matches. All 542 non-call/global bytes
agree, including unsigned MUL, field widths, loop temporaries and near
cleanup. The fourteenth frame byte is retained through an explicit opaque
five-byte local span; no meaning is invented for unused native slots.
No allocation, helper or new storage is added. Whole build and fourteen
focused tests pass. Initial data, raw placement and full execution remain
unverified.

### SEG15 completion bookkeeping and notifications

`15:$203D` first completes the footprint, then reads the owner and subtracts
the signed 20-byte metadata contribution from the owner's 52-byte record
only for owners 2..count. The packed node's signed Code selects the LongInt
cell; negative/native out-of-range indices receive no new guard. It invokes
animation, routes kinds $6F..$7C to sound, otherwise tests the exact 32-byte
set at `$1458` before increasing the actor-state Byte by 30 capped with the
existing signed LongInt minimum helper. Finally it unlinks/frees the original
13-byte node. The two-byte owner slot and with capture remain in native order.

Read views fit existing allocations: 52-byte player records via Pad64F6+$1C,
136-byte actor state with C at +$30, 20-byte metadata, and the kind set inside
Data1400+$58 (120 bytes including its prefix, within 512). The native sound
callee `20:$02AD` reads both complete coordinate words at BP+$A/+8 and Byte
kind at BP+6, returning six bytes. Its current public first argument is Byte,
so a direct call would wrongly truncate one coordinate. A local four-byte
far call view instead uses the same entry and verified word/word/Byte ABI.
ANIM `17:$6BAC` also reads kind only as Byte; its current SmallInt declaration
merely adds an ignored high-byte zeroing. Both complete callee bodies and the
LongInt minimum helper were decoded. No global, helper or substitute entry
is introduced.

The direct-interface control emits 315 bytes/109 instructions, all shapes
equal, with all 277 non-call/global bytes equal. The retained control emits
327 bytes/114 instructions and a ten-byte frame instead of six. A complete
mapping verifies every original edge and operand, the one capture shift,
animation's unused high byte and the sound pointer/selector target. The four
pointer assignments plus widening account for all twelve added code bytes;
only sound becomes indirect. Raw prefix is one byte, with zero raw matches.
Whole build and fourteen focused tests pass. Signature unification removes
the gap; initial data, raw placement and full execution remain unverified.

### SCHLUSS static ending renderer

`13:$1340` hides the overlay, centers the 432 by 320 form using signed
screen dimensions, loads `schluss.bmp` through the existing bounded path,
and draws it through the image canvas. It renders five 278-byte and eight
271-byte embedded dispatch objects, preserving both byte-flag gates, then
shows/enables the image and focuses the enabled form. The expanded DGROUP
VMTs at $1492/$2522/$2546/$256A/$258E/$25B2 all resolve slot $0C to
`24:$00BA`; that complete callee reads one far-pointer argument and receiver
and returns eight bytes. Native VMT size words prove both object strides.

The form view now names these existing fields, including bitmaps at $194,
first large object $1A4, first small object $712 and final flags $F8A..$F8D.
Its 3982-byte extent agrees with the existing form allocation; no storage is
added. The existing movie-finish caller passes the same reference ABI.
The path view uses MAP.G4F98 plus the existing following padding; native
writers cap it at 90 characters, within the 144-character bounded view.

The rebuilt procedure is 595 bytes and 200 instructions, matching every
instruction boundary and all 533 non-call/address bytes. The four additional
masked immediate bytes are the verified path and code-string pointers;
the emitted length-prefixed literal is exactly `schluss.bmp`. Indirect VMT
operands and all thirteen receiver offsets compare unchanged. Whole-program
build and NE comparison completed; images differ. Fourteen focused tests
pass. This is structural agreement, not a raw byte match: data layout,
absolute call placement and complete execution remain unverified.

### SCHLUSS parent merge and borrowed board result

`13:$27A5` returns a Word, with target at BP+8 and source at BP+6. Zero,
identical and trivial merges retain the native early exits. Otherwise it
looks up both 868-byte parents, adds the byte/LongInt/Word counters, sums
four 204-byte boards, joins the two lists, resets the byte arrays to 50,
rewrites source ids across the 126 by 251 half-map and removes the source.
All three native callers in `15:$09F6` consume the returned AX; that body
remains pending. No currently recovered caller used the old procedure-only
prototype. Naming the board record changes no extent or field offset.

The complete native `2:$2225` body copies both 204-byte value parameters,
adds their cells and writes a hidden result at BP+$E. Its RETF 8 leaves
that destination pair for the caller's following 204-byte Move. The native
Move at `33:$148C` reads that stack pair and returns ten bytes. Thus a
record-return function reproduces the existing borrowed stack convention;
an ordinary three-pointer procedure would clean up the wrong stack.
The current external entry has four Word parameters and no declared return,
so a local four-byte function slot names that exact existing address with
the verified record-result ABI. No replacement body or global is introduced.

A direct-signature control reproduces 646 bytes/214 instructions and all
590 non-call/global bytes. The retained typed-call control is 650 bytes/218
instructions, with a 226-byte frame rather than 222. An assert-based mapping
checks every original edge, field, loop limit and stack operand: four code
pointer assignments add twelve bytes, four indirect calls save eight, and
the capture/result temporary move down four stack bytes. Whole-program
build/NE comparison and fourteen focused tests completed; images differ.
No raw match is claimed. The external summing implementation, initial data,
raw placement and complete game execution remain outside this proof.

### SCHLUSS ending playback selection

`13:$1016` now names its single far receiver, shows the overlay, saves the
prior music flag, closes the active building playback/help display, prepares
and shows the ending form, then chooses the native music/movie pair. The
winning branch uses `gewonn.mid` and maps seven signed byte values to
ABrente, ABgeld, ABleute, ABking, ABluxus, ABsurfer and ABoeko AVI files.
The other branch uses `pleite.mid` and `ABPleite.avi`. Both streams open/play,
with music and movie flags set in native order around message processing.
The existing pause and panel methods retain their receivers and order.

The help pointer at $7342 is a view at TileAnchorB+$FC: that allocation
starts at $7246 after two four-byte coordinate records and spans 260 bytes,
so the four-byte pointer is within its last eight bytes. Complete callee
`8:$3EAD` only zeros receiver Height when nonzero; the existing legacy object
method retains its four-byte Self ABI. `3:$38C5` was independently decoded
and consumes no arguments. Path views remain within existing storage.

A focused build forcing this otherwise unused entry to link emits exactly
798 bytes and 284 instructions with every boundary and all 546 non-address
bytes equal. An assert-based check compares all ten length-prefixed literal
contents and all seven body-relative case targets; indexed VMT operands,
field offsets, flag writes and branch edges remain identical. Signed byte
extension is retained explicitly. Whole build/NE comparison and fourteen
focused tests completed; images differ. This does not claim raw equality
or execution: foreign setup bodies, initial data and placement still limit
the complete ending sequence.

### SEG15 line placement refresh

`15:$2178` preserves its near four-word ABI with signed coordinates. It
looks up the first endpoint's parent and adds Chebyshev line length plus one
to F356 outside modes 2/3. Both scan axes retain the native sequence of
signed LongInt min/max calls and +/-5,+1,-4 operations before narrowing the
bounds. Eligible cells have subtype below $7F and zero active-plane value;
the existing actor-area helper selects their byte flag for near `$1A66`.

The mode byte is Pad7044+$A, inside twelve bytes. Actor flags begin at
Pad64F6+$13, eight bytes within its 32-byte allocation. Shape records retain
the native 16-byte stride with signed dimensions at +6/+8. Existing parent,
min/max, actor and placement helper ABIs were checked against native code;
no new storage or guards alter the original valid-input assumptions.

The direct control emits 542 bytes/212 instructions and all 458 non-call/
global bytes agree, including every indexed shape field and branch. Whole
build and NE comparison completed; fourteen focused tests pass. No raw match
is claimed, and data placement and full execution remain unverified.

### SEG15 typed placement inspection

`15:$17A0` has two signed coordinate words followed by six far-reference
outputs: kind Byte, total LongInt, unit value LongInt, signed count word,
state Byte and extra Byte. The native RETF $1C agrees. It normalizes the
tile origin through the existing GFX coordinate record, zeros only count,
and uses the verified twelve-byte class dispatch to choose the 44-byte or
27-byte linked list. Both scans advance Next even after finding a match.

The 44-byte record has signed count at +$10, LongInt value +$12 and extra
Byte +$16; total is their signed product. The 27-byte record uses Byte count
+$15 and LongInt value +$16, with signed product divided by 100. It leaves
the extra output untouched. Missing records clear kind and total only;
other outputs retain their native untouched values. No extra initialization
or range guards are introduced. Local record sizes and all used offsets
agree with the existing allocation/free and constructor evidence.

The control emits 501 bytes/160 instructions with all 471 non-call/global
bytes unchanged. It preserves the 14-byte frame, all output-reference stack
slots, signed multiply/divide sequence and native branch boundaries. Whole
build/NE comparison and fourteen focused tests completed; images differ.
No raw equality, initial-data agreement or complete execution is claimed.

### SEG15 line placement and budget caller

`15:$2396` returns Boolean and takes four signed coordinate words, one
four-byte coordinate output reference, and one actor Byte (RETF $E). It
retains both coordinate guards, the actor-one budget check, signed maximum
extent pricing, drawing, clipped line refresh, overview/redraw order and
negative balance/finance notifications. Native failure diagnostics and the
set at $13F8 remain in their original branches. The output coordinate bytes
remain uninitialized on native paths where drawing never produces them;
this reconstruction does not silently change that behavior.

The complete `16:$3216` entry reads five Byte values at BP+$1A/$18/$16/$14/
$12, two byte-output pointers at +$E/+$A, and a LongInt output pointer at +6;
it returns AL Boolean and RETF $16. A four-byte local function slot invokes
that existing entry despite its current eleven-Word procedure declaration.
Money and redraw receivers use the existing canonical declarations. Rate
is Pad64EA+4. The set view starts at PadData1200_018A+$6E and spans into the
first 24 Data1400 bytes, within the existing combined storage. No allocation
or replacement callee is added.

A direct control is 744 bytes/299 instructions with all 610 non-call/global
bytes unchanged. A focused full-source build emits 754 bytes/303 instructions
and a 16-byte rather than 12-byte frame. Assert-based mapping accounts for
all differences: four code-pointer assignments and one indirect call add ten
code bytes, while every original stack slot, field and branch is unchanged.
Whole build and fourteen focused tests pass. Broader `make check` ran 144
tests: the same seven previously reproduced out-of-lane native failures,
expected generated-status freshness failure and one skip remain; Ruff passes.
There is no raw match or complete execution claim. The foreign drawing body,
initial data and placement remain incomplete.

### SEG15 placement removal statistics

`15:$124E` now implements the near three-Byte removal twin of registration.
It retains the unused owner read and repeated parent lookup, subtracts the
signed shape capacity from the class-specific Word counter, removes the
appropriate 44/27-byte list entry, and subtracts the signed metadata value
from parent/global statistics. The twelve-byte dispatch and 204-byte board
views are reused with their verified biased group/detail indices. Class 9
and 10 decrement the parent byte count and global Word count only when the
parent reaches zero. The final redraw keeps mode one.

A direct-signature control emits 907 bytes/341 instructions, with all 811
non-call/global bytes equal. The retained control emits 903 bytes/345
instructions with a 16-byte rather than 12-byte frame. The same four-byte
Byte-to-ShortInt classifier slot as registration replaces eight far calls;
a complete assert-based mapping checks every original edge and operand,
the target selector relocation and the single four-byte capture shift.
Whole build/NE comparison and fourteen focused tests pass; images differ.
No raw byte match, initial-data agreement or full execution is claimed.

### SEG15 map-cell parent registration

`15:$09F6` takes two Bytes, reads four guarded cardinal neighbors, and
creates a new parent when all are zero. Otherwise it replaces present
neighbors with their native Byte-truncated parent ids and selects their
maximum through three signed LongInt maximum calls. Equal/zero neighbor
ids increment one parent's tile count; mixed ids use the three native merge
calls and repeated current-id lookups before incrementing the final parent.
Each intermediate result is written to the existing 126 by 251 half-map.

The 778-byte/308-instruction control matches every boundary and all 688
non-call/global bytes. It retains the ten-byte frame and the original
difference between guarded neighbor reads and unconditional later merge
lookups at C-1/C+1. No new guard or id widening changes native behavior.
All direct callees now have recovered bodies or existing verified helpers,
including the Word-return parent merge at `13:$27A5`. Whole build/NE
comparison and fourteen focused tests pass; images still differ. Raw
placement, initial data and complete execution remain unverified.

### SEG15 removal forwarder ABI annotation

The existing `15:$1684` body was already decoded correctly, but its note
used a semicolon before `near`; the generator recognizes comma-near and
had therefore exported/emitted a far procedure. The demolition caller at
`15:$2997` uses a near call. No external reconstructed unit references this
forwarder. Correcting the annotation retains the same body and makes its
three byte slots BP+8/+6/+4 with RET 6, as the native requires. A standalone
near control reproduces all 22 bytes except the two call-displacement bytes:
20 unchanged bytes and eleven identical instructions. Whole build and
fourteen focused tests pass; absolute placement remains unverified.

### SEG15 complete demolition dispatcher

`15:$280B` now implements all native branches: completed footprints,
pending 13-byte placements, ordinary road cells and linked strips. The
existing Pointer formal is retained for callers in SOUND/BAUEN, but a local
four-byte signed coordinate view reads its low/high words without pointer
dereference, exactly as the native does. Owner and actor-one budget checks,
messages, signed demolition costs/refunds, finance/animation calls, map
layer writes and redraw receivers remain in their original order.

The 36-byte frame names the native local bytes, cost, signed origin,
coordinate cursor/start records, placement pointer and running total.
The nested `$276F` helper now captures that named total at BP-$1C; its body
and static-link ABI are unchanged. Linked strips retain the native two case
walks, endpoint corrections, unchecked neighbor accesses and unused running
total. They receive no invented budget/balance update. Completed origins
use a signed local view through the existing GFX coordinate ABI, avoiding
incorrect widening caused by the public unsigned coordinate fields.

Set views fit existing combined storage: $1378 is Pair136A+$E and its next
14 bytes, while $1418 is Data1400+$18. Metadata count is signed word zero,
prices retain the canonical 16-byte record, and pending placements retain
signed coordinates/count at +1/+3/+5 within 13 bytes. Complete new direct
callee bodies `16:$302A` and `22:$3199` were decoded along with the existing
helpers; no replacement entry or storage is introduced.

The direct and retained full-source controls both emit 2662 bytes/952
instructions with all 2270 non-call/global bytes equal. The nested helper
independently matches 156 bytes/47 instructions and all 134 non-address
bytes, including its captured stack offset. Whole build/NE comparison and
fourteen focused tests pass; images differ. There is no raw byte or execution
claim: foreign implementations and initial data/placement remain incomplete.

### SCHLUSS ending text loader and lexical skip

`13:$0288` opens the bounded data path plus `Schluss.txt` with native
unchecked text I/O, loads the embedded label strings, preserves both flag
branches and the eight-way goal-line selection, then appends the balance,
finance and LongInt counter strings with the native separating spaces.
The case table's physical clause order is 0,7,1,2,3,4,5,6. The first skipped
line in the second clause is a direct ReadLn; subsequent skip counts retain
the helper calls. No file line is added, omitted or reordered.

The 48-byte `$023A` helper now resides lexically in its actual parent,
preserving the compiler-pushed parent BP rather than a guessed integer.
The existing views name the string fields at +$14 in 278-byte objects and
+$B in 271-byte objects, with no layout/allocation change. The path view
spans AuktionTxt and 122 following padding bytes; complete writer
`0:$17BC` writes at most $90 characters there. Complete `1:$0C6E` returns
LongInt from one low-byte actor argument. Local four-byte call views invoke
it and the existing GFX LongInt-to-money-string entry despite their owning
units' incomplete prototypes. Finance uses the canonical GELD declaration;
other conversions use stock IntToStr.

The direct control emits 1783 bytes/688 instructions with all 1299 non-call/
address bytes equal. An assert-based check compares all literal contents,
eight case destinations and the 48-byte/18-instruction helper (44 unchanged
bytes). The retained full-source control is 1809 bytes/696 instructions and
a 1032-byte rather than 1024-byte frame: eight code-pointer assignments take
28 bytes at the large stack offsets, and two indirect calls save two bytes.
A complete mapping verifies all original operands/edges and the two string
temporary shifts. Its lexical helper still matches independently. The
focused regression now checks the nested declaration and every native
caller-pushed parent BP, replacing the obsolete reified-frame spelling.
Whole build/NE comparison and fourteen focused tests pass; images differ.
No raw match or full execution is claimed; initial data and foreign bodies
remain incomplete.

### SCHLUSS bitmap and embedded-object setup

`13:$09A5` constructs four stock TBitmaps, loads the three native bitmap
filenames, initializes five 278-byte and eight 271-byte embedded objects,
sets all image/panel/form bounds, centers the form with signed arithmetic,
loads the ending text and enables the timer. Its two existing callers now
pass the same typed far reference. The bitmap string literals, empty
constructor labels and all geometry/receiver offsets are retained.

Complete constructors `24:$083B` and `$02A2` return $1C/$16 bytes, taking
respectively two bitmap-reference pointers/string/five Words/VMT/self, or
string/six Words/VMT/self. Their base constructor `$0002` and runtime
`33:$0468` were decoded: the latter installs the supplied DS near VMT at
receiver+9 and consumes its size word only if allocation is needed. Two
local four-byte call views invoke those exact existing SEG24 entries despite
their Word-only declarations. Ofs binds the native VMTs to existing storage:
Data2400+$122/$146/$16A/$18E/$1B2 and Data1400+$92. Each 36-byte table fits
its 512-byte owner. Expanded native tables independently prove sizes and
slot-$0C targets; no invented VMT, allocation or replacement method is added.
These views rely on the shared logical DGROUP generator; its current encoded
initialization and native relocation contents remain unverified here.

The typed-constructor control emits 1141 bytes/465 instructions and all
877 non-call/address bytes agree. Its literals and thirteen VMT identities
are checked separately. The retained full-source control emits 1139 bytes/
473 instructions with a 264-byte rather than 256-byte frame. A complete
assert-based mapping accounts for eight pointer assignments (+24 bytes),
thirteen indirect calls (-26), a DI rather than AX VMT load/push and the
eight-byte capture/string temporary shifts. Every original field, argument
and edge remains unchanged. All VMT source offsets share the measured $40
placement bias, not raw native equality. Whole build/NE comparison and
fourteen focused tests pass; no complete execution or raw match is claimed.

### Lane closure: unused addressless aliases

Removed SCHLUSS Far2579/Far26A6 and SEG15 Forward15/Stub124E after a
whole-tree reference search found no native or external users. The two
free aliases had already been replaced by the stock allocator; the two
placement aliases formed only an unused forward-to-empty pair. Their
removal earns no native coverage or byte-match credit. Each deletion was
built and checked separately with the fourteen focused tests. All native
procedure bodies in both assigned units are now nonempty; remaining shared
initialization and external prototype/body gaps stay documented above.

### G09 final lane verification, 2026-11-13

The eleven remaining native empty bodies were committed separately, along
with the necessary near-forwarder correction. Direct controls match their
native byte sizes/instruction boundaries: SCHLUSS $0288 1783/688, $09A5
1141/465, $1016 798/284, $1340 595/200, $27A5 646/214; SEG15 $09F6 778/308,
$124E 907/341, $17A0 501/160, $2178 542/212, $2396 744/299 and $280B 2662/952.
These are code-shape/non-address comparisons, not raw byte-match verdicts.
Five retained call views have separately measured code/frame differences,
recorded in their findings. No free body in either unit remains empty.

The final whole-program build and NE comparison complete with differing
images. Fourteen focused tests pass. The final broader run executes 144
tests with the same seven previously reproduced native failures (build-menu
keyboard, compass key, television hide, two DATEN flag refreshes and two
sound volume functions), one expected generated-status freshness failure,
and one skip; Ruff passes. Metadata reports 1304 current native procedure
bindings, all 23 form layouts and the 27-page documentation index validate.
The separate status freshness check fails as expected: generated status
files are left unchanged for coordinator integration.

Public NE loader/relocation APIs show 224 distinct imported module/ordinal
pairs, exactly equal to the saved baseline. The reference has 241; all 17
missing APIs predate this lane continuation, and no new API is introduced.
Module-only import listing was insufficient and was cross-checked against
ordinal relocations. No game execution or raw placement/initial-data proof
is claimed; the shared iterated DGROUP generation and foreign declarations/
bodies remain integration limits. No stub-recovery blocker remains here.
## 2026-11-13: logical backing unblocks button press at 10:0002

The authorized G04 fixes7060484/1e435ed are integrated. Their only conflict
was the appended findings; G04's loader finding is preserved alongside the
existing lane evidence. Logical-segment tests pass: physical11641 bytes expand
to19074, and generated DataVal now supplies the original initialized bytes.
This supersedes the earlier0002 logical-data blocker.

Read-only G03/G05 generator snapshots were checked before declaring views.
G05 creates6006/600A through PPtr6(@MAP.Pad5FE4[$22/$26])^ and loads
button.bmp/buttoff.bmp. Reuse that existing owner and pointer-view approach.
No new DGROUP allocation, raw address cast or negative array view is added.

| Native cell | Existing backing and evidence |
| --- | --- |
| 6006, four bytes | MAP.Pad5FE4+$22; G05 bitmap creation/load/free and native LES before Canvas getter. |
| 604A, two bytes | Existing MAP.Pad604A[0]; native stores the Canvas.Handle Word then pushes it as source DC. |
| 5FE2, two bytes | Existing MAP.W5FE2; native target Canvas.Handle store and BitBlt destination. |
| 6532, four bytes | Existing MAP.P6532; native dereferences the TImage pointer at heap offset180. |
| 12C0..131B,92 bytes | Existing DataVal.Pair12AA+$16 followed by PadData1200_00CA;23 logical Left/Right pairs, each Right=Left+24. First origins0/25/50 and last577/615 are checked against generated initializers. |

Proc10_0002(ShortInt) emits114/native114 bytes,44/44 instruction shapes in
both fresh contexts, with native far ret2. The complete normalized body checks
all five DS bindings, signed index extension,25x25 dimensions, SRCCOPY and all
five VCL/GDI calls. The stock bitmap getter's143 bytes are checked after
resolved far calls, its51-byte TBitmapCanvas VMT/name and two real callbacks;
stock image/handle providers and imported GDI34 BitBlt remain bound.
Whole build and NE comparison run; images still differ. No raw linked equality
or managed byte verdict is claimed.

## 2026-11-13: logical backing unblocks button release at 10:0074

Recovered the208-byte far body with its ShortInt index and ret2. Index23
copies the full640x25 toolbar from source origin0; other indices retain25x25
and the logical table's signed four-byte indexing. Both branches preserve
separate Canvas/Handle acquisition and ten actual calls, rather than factoring
out work across the native branch. This supersedes the earlier0074 blocker.

The only additional accessed cell is600A, four bytes at MAP.Pad5FE4+$26.
G05's read-only generator snapshot establishes its existing bitmap owner,
creation, buttoff.bmp load and release. Reuse that pointer-view approach;
604A,5FE2,6532 and12C0 retain the per-cell evidence in the preceding0002
finding. No new allocation, raw absolute cast or negative view exists.

Fresh minimal/Forms probes emit208/native208 bytes,79/79 instruction shapes.
Complete normalized checks verify both branches, all five DS cells, all ten
VCL/GDI call bindings,640/25 constants and literal SRCCOPY. Logical-segment
and routine checks pass. Whole build and NE comparison run; images differ.
No raw linked equality or managed byte verdict is claimed.

## 2026-11-13: logical backing unblocks score submission at 1:0512

Recovered the complete199-byte near procedure with its original512-byte frame
and two compiler string temporaries. Gate71, predicates0297/042B, score68,
report flag6C, settings6F/70, DateToStr(Date), number formatting, report target
and both show paths retain native order. The title is the logical eight-byte
ShortString at0A02, length7 plus Holiday; gate71 initializes to0. Both are
checked against generated DataVal, superseding the earlier0512 blocker.

Read-only G05 uses PLong11(@Pair0068[0])^ and Pair0068[4]; reuse that six-byte
owner for the LongInt score and report flag. Pair006E[1], Pair0070[0/1],
Data0A00[2] and MAP.G6EE0 remain their existing owners. The title's typed view
is string[7], wholly inside Data0A00. No new storage is allocated.

G03 uses a pointer view at Pad1751[5] for its Schluss receiver. Reuse its
pointer-view approach, but the fresh anchored fixture proves index5 selects
6EEF, one byte above this caller's native6EEE. DCC aligns the26-byte array
after G6EE8; index4 selects6EEE. This routine uses index4, with a complete
relative-anchor check against6EE0. G03's source is unchanged; the coordinator
should review that one-byte discrepancy before integrating its receiver view.

Four static call views bind actual DATEN0FAA, GFX11A0, HIGHSCOR1BDF and
SCHLUSS1016 without changing out-of-lane declarations. Five sites save one
byte each;16 support-data bytes are explicit. GFX's570-byte native formatter
returns a String with retf4, retaining its result pointer for the enclosing
report's String argument. Date and DateToStr are actual stock SysUtils
providers; DateToStr's format pointer is checked against the compiler's
ShortDateFormat global rather than masked without an identity.

Both fresh contexts emit194/native199 bytes and70 instructions. Every
branch target, all eight DS cells, the0A02 address, both near predicates and
all eight far sites are checked; CLI reports65/70 matching shapes, F1 .93.
Logical-segment, return-convention and routine checks pass. Whole build and
NE comparison run; images differ. No raw linked equality or managed byte
verdict is claimed. All three formerly blocked game stubs are recovered.

## 2026-11-13: integration assertions after logical DGROUP growth

The expanded data moves linked globals above8000. Capstone exposes indexed
16-bit displacements as signed values but absolute displacements as unsigned;
the keyboard and mouse-down checks now compare their encoded16-bit addresses.
The previously failing two integration checks pass without changing Pascal,
masked operands, expected field relationships or native bytes.

G04's direct-headed call-tail resolution also supersedes the chain census:
1973 chains remain, with969 covered,20 strict split pairs and23 ambiguous
sibling chains instead of773/40/203. Updated only the fixed test counts and
explanation. All three chain tests pass, including independent expectations
for every rewritten offset/link word and the original-image no-op assertion.
The interrupted suite using the old counts is not a completed verification.

Both recovered blit bodies also occur completely in rebuilt HOLIDAY.EXE:
segment3:1AA8 (0002,114 bytes) and3:1B1A (0074,208 bytes). These are normalized
matches after checked operands, not raw linked equality.
