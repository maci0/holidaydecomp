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
