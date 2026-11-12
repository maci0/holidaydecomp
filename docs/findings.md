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
