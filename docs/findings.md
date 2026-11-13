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
