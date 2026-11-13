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

## 2026-11-12: construction selector 21:2CC1

**Reproduced (masked body):** native 21:0x2CC1, complete 57-byte extent,
reference SHA-256 `dfdfe07f7cc34cc1717c1a1419f2ab773a13d074e8bbcb0d33659c3e6575dd07`.
`Proc21_2CC1(A0, A1: Byte)` writes 1 to G70CA[A1], A0 to G70DA[A1],
and 2 to G70C6[A1]. The byte parameters follow AL/DL loads and retf 4;
all three arrays retain their existing index origin of 2.
Generator: `tools/gen_tree.py`; snapshot: `src/main/BAUEN.PAS`.
`uv run --frozen python tools/byte_match.py --target 21:0x2cc1 --source .scratch/2cc1.pas --tag g06-2cc1 --call 'Run(2, 2);'`
with Delphi 1 and both stack-check settings found 20/20 instruction shapes,
57 candidate bytes, raw prefix 10/57, zero exact occurrences. Only the three
absolute global operands differ. The whole-program search does not retain this helper; the measurement is
limited to the isolated probe, whose globals are declared in probe order.
No raw equality or managed EXACT verdict is claimed. Next action: establish
whole-program DGROUP placement before requesting a raw verdict.

Kuna control: `kuna disassemble original/holiday.exe 0x14314c --addr --count 8`
rejects the NE input as "Unknown MS-DOS file" / unrecognized object format.
Use the existing NE disassembler for this target. The Rebrew library signature
scan also cannot classify these procedures locally: no FLIRT signatures loaded.

Baseline control: regenerating/building unchanged main with the copied local
reference reproduces seven native test failures (menu keyboard, both key/hide
subtests, both flag-refresh subtests, both volume/activation subtests), rather
than only the one previously documented. The 2CC1 edit produces the same seven. An added whole-program assertion
found no retained copy of 2CC1 and was removed; it is not a linked match.

## 2026-11-12: wave cleanup 20:2577

**Reproduced (isolated masked body):** native 20:0x2577, complete 114 bytes,
reference SHA-256 `dfdfe07f7cc34cc1717c1a1419f2ab773a13d074e8bbcb0d33659c3e6575dd07`.
`SOUND.Proc20_2577` restores the saved LongInt volume at native 6340, flushes
WAVEMIX ordinal 8 when the session is nonzero, releases nonzero handles 1..42
through ordinal 10, then closes the session through ordinal 11. The existing
MAP.TileAnchorB allocation backs the wave-state view: handles start at +72,
the session remains +244, active +246, volume +248. MAP.Pad633C[4] backs 6340;
no storage was added. Import ordinals were read from NE fixups, not names.

Generator/source: `tools/gen_tree.py`, `src/main/SOUND.PAS`; Delphi 1, `-$S-`.
`uv run --frozen python tools/byte_match.py --target 20:0x2577 --source .scratch/2577.pas --tag g06-2577-guard`
measures 34/34 instruction shapes, F1 1.00, 114 emitted bytes, prefix 7/114,
zero exact occurrences. `.scratch/check2577.py` asserts complete equality
outside global displacement and far-call operand bytes, preserves every
wave/session-relative offset, and verifies the emitted WAVEMIX 8/10/11 fixups.
This also checks the exact loop bound and both native session-guard branches.
The initial plain-if control emitted 112 bytes and F1 0.96; the two-label
control emitted 116 bytes. The zero-session goto emits the native 114 bytes.
A fresh whole-program build/NE comparison succeeds with differing images;
the same seven baseline native test failures remain. The 130-test suite
reported those seven plus stale lane status, one skipped. Next: establish
retained linkage and final DGROUP placement; no raw or managed EXACT claim.

## 2026-11-12: compass gate 7:3682

**Reproduced (isolated masked body):** 7:0x3682, all 32 bytes, reference hash
as above. Generator and KOMPASS snapshot now pass the far record at BP+6 to
SEG24.Proc24_0409 and, on true, pass the existing MAP.G6ED0 object by reference
to Proc7_3A95. The latter declaration takes var TObs7, preserving retf 4;
its body remains unrecovered. Following native internal segment-fixup chains
at 368D and 369C identifies providers 24:0409 and 7:3A95 respectively.
The former's own body reads signed words +1B/+1D, matching TRec409; the latter's
body dereferences BP+6 as a far object pointer, not two scalar arguments.

`uv run --frozen python tools/byte_match.py --target 7:0x3682 --source .scratch/3682.pas --tag g06-3682-var --call 'Run(nil);'`
with Delphi 1 and `-$S-` measures 14/14 shapes, F1 1.00, 32 candidate bytes,
prefix 9/32, no raw occurrence. `.scratch/check3682.py` asserts the entire body
outside the one G6ED0 operand and two direct call operands. A scalar Pointer
forwarding control measured F1 0.85; the typed reference retains les/push es/di.
Whole build succeeds, files differ. Next: recover 7:3A95 and establish linked
placement; this gate's probe result does not establish that callee's behavior.

## 2026-11-12: compass subobject gate 7:3836

**Reproduced (isolated masked body):** native 7:0x3836, complete 37 bytes,
same reference SHA-256 and Delphi profile as the gate above. The body uses
SEG24.Proc24_0409 on the existing G6ED0 object's inline subobject at +180,
then passes the owning object to 7:3A95 only on true. Native fixup chains at
3846/3855 resolve to 24:0409/7:3A95. The already-read callee bodies establish
the same record contracts as 7:3682; no interface dependency was needed.
`uv run --frozen python tools/byte_match.py --target 7:0x3836 --source .scratch/3836.pas --tag g06-3836 --call 'Run(0, 0);'`
measures 15/15 shapes, F1 1.00, 37 bytes, prefix 5/37, no raw occurrence.
`.scratch/check3836.py` asserts complete agreement excluding only the two
G6ED0 operands and direct calls. The unused callback arguments retain retf 4.
Whole build succeeds and differs; focused byte-match/generator/form checks pass.
Next: recover shared callee 7:3A95; its runtime behavior remains unverified.

## 2026-11-12: compass text-list clear 7:385B

**Reproduced (isolated masked body):** 7:0x385B, complete 66 bytes, same
reference hash/profile. Its own loop reads the next pointer at +100, frees
104 hexadecimal bytes, and stores the saved pointer back to DS:6ED4. The
insertion callee 7:389D independently allocates 104 bytes and copies a 255-byte
Pascal string before that pointer. `TTextNode7` therefore has string[255] plus
one far next pointer, size 260; the existing MAP.Pad6ED4 allocation supplies
its head pointer through a zero-allocation absolute alias.
The native SYSTEM provider at 33:019C reads a size at BP+6 and a far pointer
at BP+8/+A, calls its internal heap routine and returns retf 6, agreeing with
FreeMem(Node, 260). Allocation provider 33:0182 takes a size and returns AX:DX.

`uv run --frozen python tools/byte_match.py --target 7:0x385b --source .scratch/385b.pas --tag g06-385b`
measures 20/20 shapes, F1 1.00, 66 candidate bytes, prefix 5/66, no raw occurrence.
`.scratch/check385b.py` asserts all 66 bytes except the 6ED4/6ED6 global operands
and the FreeMem far-call operand, retaining the near return and complete loop.
Whole build succeeds with differing images; 54 focused byte-match, patch and
form tests pass. Next: retain/verify linkage and DGROUP placement before a raw
claim; the native free routine's heap implementation was not reconstructed.

## 2026-11-12: compass text-list insertion 7:389D

**Reproduced (isolated masked body):** native 7:0x389D, complete 103 bytes,
same hash/profile. The string value parameter produces the native 256-byte
entry copy; GetMem allocates the independently established 260-byte node,
Next receives the old head, Text receives the copied argument, and head is
replaced. Locals retain the 104-hexadecimal-byte frame and near ret 4.
`uv run --frozen python tools/byte_match.py --target 7:0x389d --source .scratch/389d.pas --tag g06-389d`
measures 36/36 shapes, F1 1.00, 103 bytes, prefix 31/103, zero raw occurrences.
`.scratch/check389d.py` checks complete equality excluding only the head's
absolute operands and GetMem/string-copy call operands. Whole build succeeds
and differs; 54 focused checks pass. Next: recover string lookup 7:390D and
establish retained linkage. No runtime or raw equality is claimed.

## 2026-11-12: iterated DGROUP caution

The coordinator reports an iterated-data loader correction in progress outside
this lane. Native DS operands in these findings come from code disassembly;
raw offsets in Image.segments[34].data are not evidence for logical initial
contents or VMT values. In particular the earlier proposed Data1400[121] view
for native 1479 is withdrawn pending that correction: the current DataVal
chunk is encoded data and cannot establish that cell's contents or ownership.
Likewise isolated masked-body results above establish code shape and explicit
relative layouts, not present whole-build DGROUP binding. The copied baseline's
seven native failures remain the control until the loader/data regeneration
is integrated. No loader changes were made here.

## 2026-11-12: compass Boolean wrapper 7:36A2

**Reproduced (isolated masked body):** native 7:0x36A2, all 51 bytes, same
reference hash/profile. The seven-word stack contract is two Words, a Byte,
two Words and a far reference; the wrapper returns a normalized Boolean.
The callee's own 24:0431 body and retf E establish the same argument slots and
AL result. An implementation-local pointer to the existing TRectState24 view
allows the typed var argument without introducing an interface uses edge.
The old source note claiming that this interface edge was required is retired.

`uv run --frozen python tools/byte_match.py --target 7:0x36a2 --source .scratch/36a2.pas --tag g06-36a2 --call 'Run(0,0,0,0,0,nil);'`
measures 19/19 shapes, F1 1.00, 51 bytes, prefix 26/51, no raw occurrence.
`.scratch/check36a2.py` asserts all bytes except the single far-call operand,
including the two-byte frame, byte argument and result, branches and retf E.
Whole build succeeds and differs; 54 focused checks pass. Next: recover the
callee's dispatch behavior separately; its current stub does not establish a
working event path, and this measurement does not claim linked/raw equality.

## 2026-11-12: compass string lookup 7:390D

**Reproduced (isolated masked body):** native 7:0x390D, complete 112 bytes,
same reference hash/profile. This is a Pascal string-returning function with
one Integer index, not a procedure taking a borrowed caller frame. Its hidden
far result destination is at BP+6, while near ret 2 consumes only the index.
Locals are the Integer traversal count at BP-2 and far node at BP-6. Negative
indices return the head string; traversal stops at the requested index or nil.
The nil fallback is the code-segment Pascal literal `Fehler!!` at 7:3904.
No DGROUP literal interpretation is used here.

`uv run --frozen python tools/byte_match.py --target 7:0x390d --source .scratch/390d.pas --tag g06-390d`
measures 42/42 shapes, F1 1.00, 112 bytes, prefix 10/112, no raw occurrence.
`.scratch/check390d.py` checks every byte except the head operands, string
literal address and two string-copy call operands; it independently verifies
the emitted literal contents. The native hidden-result stack slots, signed
loop comparison and near cleanup all agree. Whole build succeeds and differs;
54 focused checks pass. Next: recover the population caller 7:3A13; no linked
or raw equality claim is made for this isolated result.

## 2026-11-12: wave play request 20:30B6

**Candidate with measured codegen gap:** native 20:0x30B6, complete 143 bytes,
same hash/Delphi profile. The body honors logical DS gates 62/61, maps commands
43 to 3 and 44 to 2, and skips a command with a nonzero Word cooldown. It writes
an 18-byte request (Word offsets 0/2/4/10/12/14/16, LongInt offset 6), calls
WAVEMIX ordinal 7, then copies the command's delay into its cooldown slot.
Uninterpreted request fields retain offset names. The table extents follow
the independently read 20:2F5E initialization loop, indices 1..42: cooldowns
start at native 723E, waves at 7292. Existing MAP.SwapP22A and subsequent
storage provide a view of the cooldown region; the existing wave-state view
provides the handles. No allocation or claimed original source owner is added.
The existing SOUND.W3DCE block provides the delay view. Initial contents and
whole-link placement remain subject to the iterated-DGROUP caveat above.

`uv run --frozen python tools/byte_match.py --target 20:0x30b6 --source .scratch/30b6.pas --tag g06-30b6-lines --call 'Run(1);'`
measures F1 0.97, 142 bytes/46 instructions against 143/45, prefix 6/143, no
raw occurrence. The sole instruction substitution is `xor ax,ax; mov [bp-4],ax`
for native `mov [bp-4],0`; the next instruction overwrites the flags before
any observation. A signed-Word declaration control produces the same gap and
is not used. `.scratch/check30b6.py` normalizes only that zero-store pair and
explicit address bindings, then asserts all 45 remaining instructions and
branch destinations, wave/session-relative offsets and WAVEMIX ordinal 7.
Whole build succeeds and differs; 54 focused checks pass. Next: try a justified
request-field declaration to recover the immediate-zero store, then check linked
operand placement. No raw, EXACT or whole-runtime claim is made.

## 2026-11-12: compass form close helper 7:3DFA

**Reproduced with callee controls:** native 7:0x3DFA, all 42 bytes, same
reference hash/profile. Native segment fixup chains identify 30:56CE,
33:20C4, 30:54BD. Their own complete bodies identify form Hide, nil-safe
TObject.Free and form Close. The helper hides the receiver, frees its child
object pointer at +5F9, then closes the form. The public declaration takes
one far TObs7 reference (retf 4); a local field view adds no allocation.
The same far receiver is converted to TForm for its stock methods.

`uv run --frozen python tools/byte_match.py --target 7:0x3dfa --source .scratch/3dfa-var.pas --tag g06-3dfa-var --call 'Run(Obj);'`
measures 17/17 shapes, F1 1.00, 42 bytes, prefix 9/42, no raw occurrence.
`.scratch/check3dfa-var.py` checks all wrapper bytes outside three direct
call operands, follows each emitted fixup, and compares complete provider
bodies against native Hide (17 bytes), Free (27), Close (242), excluding
only their own call/global operands. This distinguishes the callees from
unrelated wrappers with matching push shapes. The class-by-value spelling
has the same helper body but gives its caller a different pointer-push form;
the reference spelling agrees with both native receiver contracts.
Whole build succeeds and differs; 54 focused checks pass. Next: recover the
close callback 7:3817 and verify retained linkage; no raw/EXACT claim is made.

## 2026-11-12: compass close callback 7:3817

**Reproduced with callee control:** 7:0x3817, complete 31 bytes, same
reference hash/profile. The callback sets Enabled on the existing object
pointer at logical DS:66CA, then forwards the far object reference at 6ED0
to recovered 7:3DFA. Native fixup chains identify setter 29:1CB8 and 7:3DFA.
The setter's own 42-byte body compares/stores the Boolean at +2A and sends
its enabled-change notification; the compiled TControl.Enabled setter agrees.
`uv run --frozen python tools/byte_match.py --target 7:0x3817 --source .scratch/3817-var.pas --tag g06-3817-var --call 'Run(0,0);'`
measures 13/13 shapes, F1 1.00, 31 bytes, prefix 7/31, no raw occurrence.
`.scratch/check3817.py` compares every non-address callback byte and the
complete setter provider outside its internal call/global operands. The
class-value forwarding control gives 33 bytes/F1 0.80; the evidenced far
record reference preserves les/push es/di. Existing MAP storage supplies
both receivers without new allocation. Whole build succeeds and differs;
54 focused checks pass. Next: establish callback linkage; no raw verdict.

## 2026-11-12: compass list population 7:3A13

**Reproduced (isolated masked body):** 7:0x3A13, complete 125 bytes, same
reference hash/profile. The native +180 inline subobject is now a typed with
receiver. Previously opaque bytes +17..+1A within TSub7 hold the far string
array pointer; +1D is the signed count and +1F the selected row. The record
remains 33 bytes, retaining all prior field offsets. Each row is string[255]
with origin 1 and stride 256. Native 6ED4/6ED8/6EDA form the existing list
head, signed count and lazy-load flag, viewed inside MAP.Pad6ED4 without new
storage. The body loads through 7:3983 once, fills rows from recovered string
lookup 7:390D, then sets count and selection. The loader itself remains a stub.

`uv run --frozen python tools/byte_match.py --target 7:0x3a13 --source .scratch/3a13-with.pas --tag g06-3a13-with --call 'Run(Obj);'`
measures 43/43 shapes, F1 1.00, 125 bytes, prefix 6/125, no raw occurrence.
`.scratch/check3a13.py` compares the complete body outside its two global
identities and near/far call operands. The 108-hexadecimal-byte frame retains
I, the with temporary, the for bound and a hidden string result. Explicit
pointer-local controls emitted 131 and 128 bytes; the natural with block
reproduces the native frame and pointer setup. Whole build succeeds and differs;
54 focused checks pass. Next: recover 7:3983 and verify retained linkage; this
caller does not establish correct initial list contents or a raw match.

## 2026-11-12: sound state read 20:23C9

**Reproduced with stock-provider checks:** native 20:0x23C9, complete 138
bytes, same reference hash/profile. The far parameter is a file reference.
Six BlockRead operations cover the 50-byte slot buffer, a 350-byte reserved
local, state at logical 7050 (4 bytes), 7054 (1), 7056 (4), and the 24-byte
slot buffer. Existing MAP.G705A/G705C and G705E/G7060[0] supply the native far
buffer pointers through non-allocating aliases. These are existing split
storage views, not new global owners. The valid native file contract needs
record size 1; its opening caller has not been validated here.

The SYSTEM callee at 33:0CB7 selects DOS read 3F and shares the block-I/O body
through retf E at 0D1C; its own bytes establish the far file/buffer pointers,
Word count and optional result pointer. Native calls pass nil for the result
and have no compiler I/O checks. A local I- directive preserves that behavior
and restores I+ after the routine; no new error-suppression policy is inferred.
The default I+ control emitted six additional check calls and 168 bytes.

`uv run --frozen python tools/byte_match.py --target 20:0x23c9 --source .scratch/23c9-io.pas --tag g06-23c9-io --call 'Run(Handle);'`
measures 69/69 shapes, F1 1.00, 138 bytes, prefix 11/138, no raw occurrence.
`.scratch/check23c9.py` checks every wrapper byte outside global/call operands,
follows all six emitted fixups, and compares each complete 104-byte BlockRead
provider against the native body outside its internal call/global operands.
Whole build succeeds and differs; 54 focused checks pass. Next: recover the
write counterpart and verify the caller's file setup; no linked/raw verdict.

## 2026-11-12: sound state write 20:232F

**Reproduced with stock-provider checks:** native 20:0x232F, all 154 bytes,
same reference hash/profile and file contract as 20:23C9. Six BlockWrite calls
serialize the same buffers/fields in order. The 350-byte reserved local is
zeroed by FillChar before its write; no uninitialized padding is serialized.
The local I- / restored I+ pair reproduces the native lack of automatic I/O
checks. Default I+ emitted 184 bytes, six extra checks; that control is rejected.

`uv run --frozen python tools/byte_match.py --target 20:0x232f --source .scratch/232f-io.pas --tag g06-232f-io --call 'Run(Handle);'`
measures 75/75 shapes, F1 1.00, 154 bytes, prefix 11/154, no raw occurrence.
`.scratch/check232f.py` checks the entire body outside globals/direct calls,
follows all seven emitted fixups, compares each complete 97-byte BlockWrite
provider to 33:0CBE, and checks the complete 20-byte FillChar provider against
33:203D. Those native providers were read directly: write uses DOS 40, and
FillChar consumes a far buffer, Word size, byte fill and retf 8. Whole build
succeeds and differs; 54 focused checks pass. Next: validate the file-opening
caller and retained linkage; record size 1 is not newly enforced by this body.

## 2026-11-12: building eligibility 21:03A6

**Reproduced (isolated masked body):** native 21:0x03A6, all 381 bytes,
same reference hash/profile. Parameters are an unsigned building byte and
signed rule-row byte, with near ret 4. G70EE rows have stride 7; G7372 rows
have stride 20 and Word fields at +8/+A. No original data contents are read
from encoded DGROUP to infer these layouts. The rule's first byte either
matches +8 or is FF. Its second/third bytes match +A or are FF. At least
one of bytes 3..6 must match the building byte or be FF. These groups are
conjoined with native short-circuit order; unknown field semantics keep
neutral offset names. The independently read 21:37DA initializer has 13 rule
rows; the Byte-indexed building view does not claim an allocation owner.

`uv run --frozen python tools/byte_match.py --target 21:0x03a6 --source .scratch/03a6.pas --tag g06-03a6`
measures 138/138 shapes, F1 1.00, 381 bytes, prefix 13/381, no raw occurrence.
`.scratch/check03a6.py` compares the complete body excluding only the two
logical global pointer identities; every field offset, sentinel, branch,
signed/unsigned extension and cleanup agrees. Whole build succeeds and differs;
54 focused checks pass. Next: recover 21:0523's eligibility-bucket caller,
then establish linked global placement; no raw/EXACT verdict is claimed.

## 2026-11-12: eligibility bucket insertion 21:0523

**Reproduced (isolated masked body):** native 21:0x0523, complete 95 bytes,
same reference hash/profile. The building parameter is a Byte. A signed-byte
local visits rule kinds 0..10 and calls recovered 21:03A6. Each accepted row
increments its byte count and appends the building at that count. Native
stride 41 gives a count byte plus 40 item bytes; the existing pointer at
logical 70EA is viewed inside MAP.Pad70E2 at +8, without allocating storage.
Unsigned count wrap and unchecked indexing retain the native behavior.

`uv run --frozen python tools/byte_match.py --target 21:0x0523 --source .scratch/0523.pas --tag g06-0523 --call 'Run(0);'`
measures 37/37 shapes, F1 1.00, 95 bytes, prefix 22/95, no raw occurrence.
`.scratch/check0523.py` checks every byte outside the 70EA pointer operands
and near-call operand, including loop endpoints, byte extension, row stride,
count update, append offset and far ret 2. The eligibility callee's complete
381-byte body was independently recovered before this caller. The initial whole build timed out during Docker startup; a serialized retry
with a temporary 900-second runtime budget succeeds and reports differing
images. The configuration is restored to 300 seconds; 54 focused checks pass. Next:
recover the building-selection dispatcher and verify linked placement.

## 2026-11-12: form sizing and placement 7:1CCF

**Reproduced with stock-provider controls:** native 7:0x1CCF, complete 436
bytes, same reference hash/profile. Its receiver is mutable, and its two
coordinate words have signed Integer comparisons. The existing TObj7 view
now names Image +17C, size pointers +189/+18D, stored height/width +19D/+19F,
and flag +1E6 while preserving the old B180 and L1E2 offsets. The minimum
referenced span is 487 bytes; this does not establish original allocation or
class ownership. The field geometry comes from code, not encoded DGROUP.
The receiver's saved value and flag are set, the image is sized, 7:1B92 is
called, and the window is positioned directly or relative to the main client
area before being raised and restored to its stored height. The 1B92 formal
now names the same far mutable receiver; its body remains a stub.

`uv run --frozen python tools/byte_match.py --target 7:0x1ccf --source .scratch/1ccf-qualified.pas --tag g06-1ccf-qualified --call 'Run(0,0,0,Obj);'`
measures 149/149 shapes, F1 1.00, 436 bytes, prefix 33/436, no raw occurrence.
Explicit receiver qualifications avoid the extra 4-byte with temporary;
the with control emitted 465 bytes/F1 0.87. `.scratch/check1ccf.py` checks the
complete body outside the main-form global and direct calls, follows all 19
calls, and compares the 18 stock calls against complete Left/Top/Width/Height
setters (34 bytes each), ClientWidth/ClientHeight getters (37 each), and
BringToFront (22), excluding only their own call/global operands. It also
retains the existing TObj7.SetFlag facade in a compile-only harness, checks
its full native-shaped 41-byte body against 7:1E83, and follows its call back
to this implementation. No new native binding or verdict is assigned to that
already-existing facade. Whole build succeeds and differs; 54 focused checks
pass. Next: recover 1B92 and the positioning entry 1EAC; no linked/raw claim.

## 2026-11-12: positioning entry 7:1EAC

**Reproduced (isolated masked body):** native 7:0x1EAC, complete 52 bytes,
same reference hash/profile. Signed coordinate words, a LongInt value and
mutable TObj7 receiver are forwarded to recovered 1CCF. The entry clears
receiver byte +180 and conditionally disables other controls through 2:2970
with selector 7. That callee's complete 92-byte body reads the low parameter
byte and has far ret 2; its current Word declaration preserves this call.

`.scratch/position-entries` uses the public Delphi compiler with the configured
S- profile and existing byte_match candidate scoring: 18/18 shapes, F1 1.00,
52 bytes, no raw occurrence. `.scratch/check-position.py` compares all bytes
outside the 64B8 flag and two direct call operands; all constants, fields,
branches and retf 12 agree. Whole build succeeds and differs; 54 focused tests
pass. Next: recover the collapse entry and establish retained linkage. No
raw or stored EXACT claim.

## 2026-11-12: form collapse entry 7:1EE0

**Reproduced (isolated masked body):** native 7:0x1EE0, complete 51 bytes,
same reference hash/profile. Set Height to zero, clear receiver byte +1E6,
conditionally call 2:29CC using logical flag 64B8, then raise the main form
at 6532. The 64-byte control-restoration callee was read independently and
has no arguments. Existing TObj7 supplies the receiver view; no allocation
or VMT claim is added.

The same `.scratch/position-entries` compiler probe measures 18/18 shapes,
F1 1.00, 51 bytes, no raw occurrence. `.scratch/check-position.py` compares
all body bytes except those two globals and three direct calls. Stock
SetHeight (34 bytes) and BringToFront (22) were independently checked in the
1CCF provider controls. Whole build succeeds and differs; 54 focused tests
pass. Next: recover the shared drawing helper; linked placement remains open.

## 2026-11-12: nested construction budget helper 21:0167

**Behavioral recovery with measured gap:** native 21:0x0167, 186 bytes,
same reference hash/profile. The near ret 2 consumes a hidden parent-frame
link, not a standalone Word argument. Parent +8 is the unsigned player byte;
+4/+6 is the budget LongInt. The helper computes available funds as
15:0191(player) minus 15:057A(player) plus logical LongInt 64CE. It returns
zero when budget exceeds available; otherwise it returns budget plus
Random(1000) times (Min(available, budget*3)-budget) div 999, with native
signed arithmetic and evaluation order. It is nested in the typed 0221
scaffold; the outer body is still incomplete in this commit.

Both getter bodies were read: 15:057A is a pure 38-byte indexed LongInt read
at 6F4C+4*player; 15:0191 has an unsigned byte formal and 84-byte body. The
shared 057A declaration incorrectly discards its result and belongs outside
this lane. This helper therefore uses an existing MAP.Pad6F30+$1C view for
the pure read, with a shortcut comment. A function-pointer constant control
was rejected because it would add a non-native compiler literal. No new
storage owner or root is introduced. The 64CE view is MAP.Pad64C2+12; these
are code-derived addresses, not conclusions from encoded DGROUP contents.

`.scratch/0167-commute` public compiler/byte_match probe measures 193 bytes,
66 versus 65 instructions, F1 0.9313, no raw occurrence. `.scratch/check0167.py`
checks the complete 140-byte arithmetic/control suffix outside direct calls,
plus the inline getter's byte extension, stride, word order, subtraction and
parent slots. The seven-byte growth is the inlined getter gap. Whole build
succeeds and differs; 54 focused tests pass. Next: implement 0221, then 0373;
restore the direct getter call once its owning signature is corrected.

## 2026-11-12: construction budget selection 21:0221

**Behavioral recovery with measured gap:** native 21:0x0221, 338 bytes,
same reference hash/profile. Byte player and LongInt budget have near ret 6.
Players 2..logical byte 1479 are gated by G6F24[player+127], mode Word 656E,
G70D6[player-2] and tile ownership. Mode 15 uses the form pointer at 6536,
Word fields +204/+206, bounds helper 6:1FC2 and G5514's 251-byte row stride.
Mode 16 bypasses the latter flag. Four branches call nested 0167. Player 1
uses 15:0191 directly, except a bounded owned tile in mode 15 yields zero;
other players yield zero. Parent locals and signed LongInt results preserve
the native eight-byte frame. Callee bytes and the nested helper were read
before recovering this caller.

6536 is viewed through existing MAP.Pad6536, 656E through Pad653E+$30.
1479 is the intended logical DataVal.Data1400+$79 byte view; the iterated
DGROUP decoding issue means its current initialized value/linked placement
is not verified. No ownership or content inference uses raw encoded bytes.

`.scratch/0221-probe` compiler/byte_match scoring measures 346 bytes,
113 versus 111 instructions, F1 0.9911, no raw occurrence. The typed form
view emits one redundant LES between the two bounds-call arguments at each
of two sites; no call or store intervenes. `.scratch/check0221.py` removes
exactly those two loads and compares all 111 instructions and branch targets,
retaining field offsets, stride, signedness, global aliases and four hidden
parent-frame pushes. All agree. Whole build succeeds and differs; 54 focused
tests pass. Next: recover the eight-player 0373 caller; the eight-byte caller
gap and seven-byte nested getter gap remain explicit, without EXACT claims.

## 2026-11-12: eight-player budget update 21:0373

**Reproduced (isolated masked body):** native 21:0x0373, complete 51 bytes,
same reference hash/profile. One LongInt amount occupies +6/+8 and far ret 4.
An Integer loop visits players 1..8, passes each low byte plus the amount to
near 0221, and writes AX/DX at logical 654A+4*player and +2. The existing
MAP.Pad653E+$10 is a 32-byte view of entries 1..8 starting at 654E; no
independent allocation or unused index-zero storage is invented.

The coordinator's signature hint was independently reproduced from this
callee and auction caller 5:0DDE at 0DE8, which pushes high +6 then low +4.
`.scratch/0373-probe` compiler/byte_match scoring measures 17/17 shapes,
F1 1.00, 51 bytes, no raw occurrence. `.scratch/check0373.py` checks all body
bytes except the near call and two adjacent result displacements, including
loop bounds, byte conversion, stride, amount pushes and cleanup. Whole build
succeeds and differs; 54 focused tests pass. Next: recover sound dispatch;
0221/0167's recorded gaps and logical DGROUP placement remain unresolved.

## 2026-11-12: sound building-selection dispatch 20:0691

**Behavioral recovery with measured gap:** native 20:0x0691, 188-byte body
and owned 16-byte switch table at 0681, same reference hash/profile. The
coordinator's Code/Actor Byte hint is independently confirmed by the low-byte
reads at +8/+6 and auction 5:08E7 calls (096F, 09A3, 09D7, 0A0B, 0A68,
0A9C, 0AD0, 0BAD, 0BE1, 0C15, 0C48, 0C7B): code literal then actor 6548.
Actor 0 selects via 3:23F8 and updates eligibility: codes 60/64/68 update
four consecutive codes, 2C/2E/30/32 update two, others one. Actor 1 selects
only; actors 2..7 call recovered 21:2CC1. Other actor bytes return directly.

The complete 705-byte 3:23F8 body reads Byte +A and far receiver +6, retf 6.
Its out-of-lane declaration currently has three Words. Direct Seg/Ofs
arguments preserve that ABI and avoid adding any non-native function-pointer
literal/root. They add an AH clear and redundant receiver LES at each of two
selector calls. The other callees, 21:0523 and 2CC1, were already recovered.

`.scratch/0691-direct` compiler/byte_match probe measures 200 bytes,
82 versus 78 instructions, F1 0.975, no raw occurrence. `.scratch/check0691.py`
removes exactly those four unobserved adapter instructions and compares all
78 instructions, branch targets and all eight switch destinations. All agree;
constants, field widths and retf 4 stay checked. Whole build succeeds and
differs; 54 focused checks pass. Next: replace the adapter when the selector's
owner fixes its prototype; no raw or managed EXACT claim is made.

## 2026-11-12: native empty callback 20:314C

**Verified native no-op:** native 20:0x314C contains push bp, mov bp/sp,
leave, retf 4. The initialized segment ends at 3152; allocation ends at 3153,
so the high zero byte of the cleanup immediate is in the loader's zero-filled
tail. The current six-byte inventory extent is not a complete instruction
extent. No parser or inventory patch is made in this lane. This routine
needs no invented operation; its Pascal body stays empty with an explanatory
comment. Its generic pointer-sized payload contract remains uninterpreted.

`.scratch/hint-abi/MAIN.EXE` empty four-byte-cleanup procedure at SEG0:0072
has bytes 55 89 E5 C9 CA 04 00: all six initialized reference bytes agree,
and appending the single allocation-zero byte gives all seven logical bytes.
This is not a seven-initialized-byte or whole-linked match, and earns no
managed EXACT verdict. Whole build succeeds and differs; 54 focused tests
pass. Next: record the adjacent initialized seven-byte no-op separately.

## 2026-11-12: native empty callback 20:3145

**Verified native no-op:** native 20:0x3145, complete seven initialized
bytes, same reference hash/profile. The body is push bp, mov bp/sp, leave,
retf 4, with no field access, global or callee. Its existing two-Word
signature preserves four-byte cleanup; the payload's semantic grouping is
unknown and irrelevant to its empty behavior. The body gets an explanatory
comment, with no invented statement or metadata verdict upgrade.

The compiled empty four-byte-cleanup control at SEG0:0072 of
`.scratch/hint-abi/MAIN.EXE` equals all seven native bytes (55 89 E5 C9 CA
04 00) without masking. This isolated raw control does not establish a native
identity at the rebuilt whole-program address. Whole build succeeds and
differs; 54 focused tests pass. Next: recover the state-buffer initializer.

## 2026-11-12: sound state-buffer initialization 20:0F6C

**Reproduced with stock-provider controls:** native 20:0x0F6C, complete
128 bytes, same reference hash/profile. Allocate 50 and 24 bytes into logical
705A/705E, clear each block, then clear the last byte of each of five 10-byte
rows and three 8-byte rows. The redundant post-FillChar stores are native.
Buffer pointers use existing MAP.G705A/G705E absolute views, spanning the
already-recorded adjacent words rather than allocating new pointer owners.
The three-row layout reuses TRec20Arr; the five-row local view names only
the trailing byte at +9, leaving other meanings unresolved.

`.scratch/0f6c-probe` public compiler/byte_match probe measures 42/42 shapes,
F1 1.00, 128 bytes, no raw occurrence. `.scratch/check0f6c.py` compares all
body bytes except its four global words and four direct calls. It follows
the compiled call fixups and compares both complete 26-byte SYSTEM allocator
controls at native 33:0182 and both 20-byte FillChar controls at 33:203D,
excluding only their internal call operands. Strides, field offsets, loop
bounds, allocation sizes and returns agree. Whole build succeeds and differs;
54 focused tests pass. Next: recover state-buffer users; linked/global data
placement remains open and no EXACT verdict is claimed.

## 2026-11-12: compass entry height/flag update 7:0AFE

**Reproduced (isolated masked body):** native 7:0x0AFE, complete 66 bytes,
same reference hash/profile. A signed-byte entry index and mutable TObj7
receiver occupy six argument bytes. The logical table pointer 65EC selects
43-byte rows. A with block stores receiver height +19D into row Word +29,
sets row byte +27 to 1 and +28 to 0, then calls 7:098D with the same index
and receiver. The complete 183-byte 098D body was read before refining its
formal signature: it likewise sign-extends +A, takes receiver +6 and retf 6.
No existing source caller used either old three-Word declaration.

The local record leaves the first 39 bytes opaque; the table pointer is a
view at MAP.Pad65E8+4, with no new allocation or initialized-content claim.
`.scratch/0afe-probe` compiler/byte_match scoring measures 22/22 shapes,
F1 1.00, 66 bytes, no raw occurrence. `.scratch/check0afe.py` checks every
body byte outside the table pointer and direct call, including the four-byte
with temporary, signed extension, stride, fields and cleanup. Whole build
succeeds and differs; 54 focused checks pass. Next: recover 098D's drawing
body; no linked/raw claim is made. The smaller 7:3557 free scaffold is not a
missing native body: its canonical binding is the already-recovered
TKompassform.FormKeyDown, so no duplicate implementation was added.

## 2026-11-12: construction actor-cycle counter 21:302E

**Reproduced (isolated masked body):** native 21:0x302E, complete 82 bytes
and eight-byte owned code literal at 3026, same reference hash/profile.
Reset G70F2 to 'Gar nix', initialize the low byte of an otherwise unused Word
stack slot, increment logical LongInt 70C2 and, when byte 1478 is positive,
call near 2D5A with counter mod that byte plus 2. The complete 716-byte 2D5A
callee was read before using its existing Byte formal; it has near ret 2.
Counter storage is an existing MAP.Pad7080+$42 view. Byte 1478 is the logical
DataVal.Data1400+$78 view; initialized contents remain unverified under the
iterated-data loader issue.

`.scratch/302e-probe` compiler/byte_match scoring measures 30/30 shapes,
F1 1.00, 82 bytes, no raw occurrence. A Byte-only local control used BP-1;
the native BP-2 byte write requires a Word local with an absolute low-byte
view. `.scratch/check302e.py` checks the complete body outside calls, globals
and literal-pointer operands, then separately checks all eight literal bytes.
Long increment, signed modulo, unsigned divisor extension, local slot and
near/far cleanup agree. Whole build succeeds and differs; 54 focused tests
pass. Next: recover the compass bounds predicate; no EXACT claim is made.

## 2026-11-12: compass entry bounds predicate 7:2478

**Reproduced (isolated masked body):** native 7:0x2478, complete 76 bytes,
same reference hash/profile. Two signed Integer coordinates and a signed-byte
entry index have near ret 6. The existing 43-byte table at logical 65EC
provides signed left +0, width +2, height +4 and top +29. Both rectangle edges
are included, with native 16-bit unchecked addition and signed comparisons.
The with block retains the native six-byte frame and one table address walk.

The row definition is shared with recovered 0AFE, replacing its opaque first
39 bytes with these three evidenced Words and an opaque 33-byte remainder;
its flags +27/+28 and height +29 stay at the same offsets. No allocation or
initialized table-content claim is added. `.scratch/2478-probe` measures
26/26 shapes, F1 1.00, 76 bytes, no raw occurrence. `.scratch/check2478.py`
checks all 76 bytes outside the table pointer, and rechecks 0AFE's complete
66-byte body with the same shared type outside its two address operands.
Whole build succeeds and differs; 54 focused checks pass. Next: recover
sound-location lookup. No raw or stored EXACT claim.

## 2026-11-12: comparison helper argument grouping 20:0002

**Raw isolated control reproduced:** native 20:0x0002, complete 36 bytes,
same reference hash/profile. The existing near helper compares two four-byte
values as low-word equality then high-word equality, with near ret 8 and a
two-byte result frame. Its four-Word source spelling forced callers that
read packed row values to split them. The signature now groups each pair
into a LongInt with absolute TFar4_20 views for the two comparisons. This
states transport width, without claiming signed arithmetic or point ownership.
The sole current source caller is the existing initialization control;
(1,2,1,2) becomes ($00010002,$00010002), preserving its pushed word values
and retention role. No new root, literal-pointer owner or wrapper is added.

`.scratch/0002-probe` public compiler/byte_match probe measures 14/14 shapes,
F1 1.00, 36 bytes, one raw occurrence. A separate full 36-byte equality
assertion passes without any masking, including both branches and ret 8.
The prospective 0EC8 caller independently resolves its near call to the same
raw-identical helper. Whole build succeeds and differs; 54 focused tests
pass. Next: recover 0EC8 and 0E17. This isolated raw equality is not a stored
or linked EXACT verdict, and does not establish placement at native 0002.

## 2026-11-12: normalized sound-location lookup 20:0EC8

**Reproduced (isolated masked body):** native 20:0x0EC8, complete 164 bytes,
same reference hash/profile. One four-byte packed location and an actor Byte
use far ret 6. Unless MapTileMid at its two words belongs to Set1358, 6:154C
normalizes the location into a local coordinate. The complete 134-byte
normalizer body confirms its signed coordinate arguments, var output and
far ret 8. The function scans five 10-byte rows at logical 705A, comparing
LongInt +3 with the normalized value through near 20:0002 and matching actor
byte +2. It returns the found Boolean and preserves the ten-byte frame.

The shared TSlot5 now names bytes +0/+1 neutrally, actor +2, location +3,
Word +7 and trailing byte +9. The recovered allocator uses the same row type
without changing its 50-byte block or stores; no new storage is allocated.
`.scratch/0ec8-probe` measures 54/54 instruction counts, 164 bytes, shape
F1 0.9815, no raw occurrence. The sole shape discrepancy is the tool's decimal
`call 2` versus relocated hexadecimal near-call formatting, not an opcode
change. `.scratch/check0ec8.py` compares the entire body outside explicit
calls and globals and resolves the near call to all 36 raw native helper
bytes. `.scratch/check-lookup.py` repeats this with the shared-type control
and rechecks all 128 allocator bytes outside their approved operands.
Whole build succeeds and differs; 54 focused tests pass. Next: recover 0E17's
marking caller. Set1358 initialized contents and retained placement remain
unverified under the data-loader issue; no EXACT verdict is claimed.

## 2026-11-12: normalized sound-location marking 20:0E17

**Reproduced (isolated masked body):** native 20:0x0E17, complete 177 bytes,
same reference hash/profile. A four-byte packed location has far ret 4.
Normalization uses the same Set1358 membership and 6:154C coordinate output
as recovered 0EC8. The loop stops at the first of five rows whose location
matches and actor byte equals 5; it sets that row's Word +7 to 1. A failed
probe increments the index; a successful one preserves it for the store.
The native eight-byte frame, Boolean local and signed coordinate words stay
at their original relative slots.

`.scratch/lookup-probe` compiler/byte_match probe measures 57/57 instruction
counts, 177 bytes, shape F1 0.9825, no raw occurrence. As for 0EC8, its only
shape discrepancy is decimal-versus-hex near-call address formatting.
`.scratch/check-lookup.py` compares the complete 177-byte body outside three
global operands and its direct calls, verifies the near target's full raw
36-byte helper body, and rechecks the 164-byte lookup and 128-byte allocator
with the same shared row definition. Whole build succeeds and differs;
54 focused tests pass. Next: recover the infobox mouse callbacks. Initialized
set contents and linked placement remain open; no EXACT verdict is claimed.

## 2026-11-12: infobox mouse-down callback 7:2742

**Reproduced with stock-provider control:** native 7:0x2742, complete
114 bytes, same reference hash/profile. Its canonical source is
TInfobox2.InfoimageMouseDown, not the duplicate free scaffold. A signed-byte
local visits entries 0..8. Each enabled row (+27) containing the mouse point
calls 0A44 with the same index and mutable receiver, refreshes Infoimage,
plays command 8 through recovered SOUND 30B6 and sets row byte +28 to 1.
The complete 186-byte 0A44 body was read before refining its formal signature
to ShortInt plus var TObj7, preserving retf 6; its renderer body remains open.
The bounds callee 2478 and sound wrapper were recovered earlier.

`.scratch/2742-probe` mirrors the actual unit imports and class visibility.
The final probe measures 41/41 shapes, F1 1.00, 114 bytes, no raw occurrence.
`.scratch/check2742.py` checks all body bytes outside the table pointer and
four calls, then follows Refresh to all 19 raw native provider bytes at
29:22C6, including virtual slot +48. Signed indexing, frame 2, component
+17C and retf 16 agree. Whole build succeeds and differs. The obsolete test
requiring an empty callback was replaced by a signature check and a native
regression anchored to its published method, including both table-operand
aliases and the full Refresh provider. All 55 focused/native checks and lint
pass. Next: recover keyboard forwarding and the renderer callees. No linked
or stored EXACT verdict is claimed.

## 2026-11-12: status test has a second baseline expectation mismatch

**Reproduced (tooling control):** regenerating STATUS.md/status.json makes
both equality assertions at test_project.py:65/67 pass, but the same test
then fails at line 68 because it requires the literal phrase 'not a percentage
decompiled'. The current gen_status.render output instead explains that
non-empty candidates are not necessarily complete, correct or byte-matched.
`.scratch/test-status-control.log` records this fresh-generator control;
the two generated files were restored immediately as required for this lane.
Thus this baseline test is not solely a stale-file issue. No status generator
or test was edited, and this finding does not justify changes to native bodies.
The earlier full run still has eight baseline failures and no new failures.

## 2026-11-12: infobox keyboard callback 7:284B

**Behavioral recovery with measured adapter gap:** native 7:0x284B, 116
bytes, same reference hash/profile. The canonical TInfobox2.FormKeyDown
reads popup byte +29 through logical G6628. If set, it forwards sender,
key pointer, modifier byte and popup pointer to 9:26F6. Otherwise modifier
values 0/1 close on keys 0D/1B; modifier 2 with key 73 writes FF to the key
and closes. Modifier meanings remain numeric rather than guessed enum names.
The complete 373-byte popup handler reads only the low modifier byte and
retf 14; its 63-byte nested helper does not read the parent link, and its
118-byte 034F callee uses globals rather than parent parameters.

The shared popup declaration outside this lane has seven Word arguments.
Its direct adapter clears AH and reloads the popup pointer once, adding six
bytes. An absolute sender-word view preserves the original sender pushes.
The address expression @PObject7(Self)^ preserves native ES:DI receiver
pushes while retaining 1EE0's Pointer contract: DATWIN has an existing caller,
so a mutable-formal control was rejected without editing that unit.

`.scratch/284b-probe` measures 122 bytes, 46 versus 44 instructions, shape
F1 0.9778, no raw occurrence. `.scratch/check284b.py` removes exactly the
AH clear and repeated popup load, then checks all 44 instructions and branch
targets, including byte +29 and key writes. Both close calls resolve to the
complete native-shaped 51-byte 1EE0 body outside its explicit address operands.
Whole build succeeds and differs; all 55 focused/native checks pass. Next:
recover 098D/0A44; replace the popup adapter when its owner fixes the prototype.
No linked or stored EXACT claim is made.

## 2026-11-12: compass entry renderer 7:098D

**Reproduced (isolated masked body):** native 7:0x098D, complete 183 bytes,
same reference hash/profile. A signed entry index selects the shared 43-byte
row. Its +6 region is viewed as string[30], followed by signed bitmap indices
+25/+26, preserving flags +27/+28 and top +29. TObj7's existing opaque region
now exposes nine Graphics.TBitmap pointers at +1BE..+1DE, with the prior
+1E2/+1E6 fields unchanged. These are code-derived views, not new allocations
or initialized VMT claims. Dest/source HDC locals and the row with temporary
preserve frame 8. Copy the selected +25 bitmap at row bounds with SRCCOPY,
then draw its text at left/top+2 through 6:23D3. That callee's string-copy
prologue, stack-parameter accesses and retf 20 confirm the existing declaration.

`.scratch/renderers-probe` measures 66/66 shapes, F1 1.00, 183 bytes,
no raw occurrence. `.scratch/check-renderers.py` checks all caller bytes
outside the row pointer and six calls, follows both complete 45-byte
TCanvas.GetHandle controls outside their direct call operands, and verifies
the BitBlt import as GDI ordinal 34. The other getter controls (27:0E60,
247 bytes; 28:56AC, 143) retain explicit VMT/code-literal binding differences;
in particular 56CD's 4D2B and callback offsets 3DBE/554B are not silently
masked into a full-provider claim. Their segment/owner cannot be inferred
from those literal values alone. Whole build succeeds and differs; all 55
focused/native checks pass. Next: recover the pressed renderer 0A44 and
resolve those remaining getter operands; no stored or linked EXACT claim.

## 2026-11-12: pressed compass entry renderer 7:0A44

**Reproduced (isolated masked body):** native 7:0x0A44, complete 186 bytes,
same reference hash/profile. It uses the same mutable receiver, signed entry
index, frame 8 and shared row/bitmap views as 098D. Select bitmap byte +26
instead of +25; preserve SRCCOPY bounds and draw the text at left+1/top+3.
The complete existing 6:23D3 declaration remains consistent with its observed
parameter slots and retf 20.

`.scratch/renderers-probe` measures 67/67 shapes, F1 1.00, 186 bytes,
no raw occurrence. `.scratch/check-renderers.py` checks every caller byte
outside the table pointer and six calls, both complete 45-byte handle getter
controls outside call operands, and GDI#34. The previously recorded getter
VMT/code-literal bindings remain unresolved; this is not a full-provider or
whole-link claim. Whole build succeeds and differs. The native mouse-down
regression now follows its actual drawing call to all 186 non-address bytes
and confirms that caller and renderer use the same table cell, so it cannot
pass by finding an unrelated copy. All 55 focused/native checks and lint pass.
Next: recover mouse-up dispatch and its action callee; no EXACT verdict.

## 2026-11-12: infobox mouse-up callback 7:27B4

**Reproduced with stock-provider control:** native 7:0x27B4, complete
151 bytes, same reference hash/profile. For signed indices 0..8, enabled
and pressed rows redraw through 098D, refresh, and play sound 10. A point
inside that row dispatches 24D6; the pressed byte is then cleared. Table
addresses are recomputed after calls, retaining the native behavior if a
callee changes the table. Button, modifier and sender remain unused.
The complete 620-byte 24D6 body confirms byte +A, mutable receiver +6 and
retf 6 before its declaration is refined; that action body remains a stub.

`.scratch/27b4-probe` measures 55/55 shapes, F1 1.00, 151 bytes, no raw
occurrence. `.scratch/check27b4.py` checks all non-address bytes and the
complete 19-byte Refresh provider. The permanent native regression now anchors
both published mouse callbacks, follows their actual 183/186-byte drawing
callees, and checks the same table cell throughout each path. Whole build
succeeds and differs; all 55 focused/native checks and lint pass. Next:
recover the common 1B92 surface layout and the remaining action helpers.
No linked or stored EXACT claim.

## 2026-11-12: infobox surface and border layout 7:1B92

**Reproduced (isolated masked body):** native 7:0x1B92, complete 317 bytes,
same reference hash/profile. Copy bitmap pointer +1DE (existing Bitmaps[8])
to the image using width/height references +189/+18D, refresh the descriptor
through 1899, reset stored width/height to 0/3, call 1A75, and add two to
height. Two further SRCCOPY calls copy the right/bottom four-pixel border
strips from source x=11B and y=CB before Refresh. Dest/source HDC locals
preserve frame 4. Both complete 1899/1A75 bodies were read before refining
their four-byte receiver declarations; no other source caller used those
old two-Word signatures. Their bodies remain open in this commit.

`.scratch/1b92-probe` measures 112/112 shapes, F1 1.00, 317 bytes,
no raw occurrence. `.scratch/check1b92.py` compares every byte outside the
14 direct calls, retaining every pointer/member offset, signed dimension,
border coordinate, raster operation, local slot and retf 4. It also resolves
the final call to all 19 raw native Refresh bytes. Explicit qualifications
avoid adding a with temporary. Whole build succeeds and differs; all 55
focused/native checks pass. Next: recover descriptor selection 1899 and
entry enabling 1A75. No linked or stored EXACT verdict is claimed.

## 2026-11-13: infobox entry enabling 7:1A75

**Reproduced (isolated masked body):** native 7:0x1A75, complete 285 bytes,
same reference hash/profile. Clear enabled bytes for entries 0..8, then
visit 17 label-mask columns and call 014B for nonzero cells. With flag 64B8
set, bounded tiles owned by at most player 1 and not tile 2 select button-mask
columns 0..7; other tiles select button group 7. The receiver overlay is an
absolute packed view of the existing object, exposing pointer +181, signed
mode +1A4 and coordinate words +1E2/+1E4 without allocating storage.

The three signed local bytes retain slots -1/-2/-3 and frame 4. Mask row
counts remain unresolved: zero-based unchecked views state only a row's
17/8-byte width, with a shortcut comment pending initializer recovery.
014B's entry, parameter accesses, sign extension and retf 6, and 0D3A's
complete 181-byte body, confirm their refined ShortInt/mutable-receiver
contracts. No other source caller used those three-Word declarations.

`.scratch/1a75-probe` measures 98/98 shapes, F1 1.00, 285 bytes, no raw
occurrence. `.scratch/check1a75.py` compares all bytes outside five logical
globals and five calls, including the absolute receiver alias, all index
strides and signedness, loop endpoints, branches and cleanup. Whole build
succeeds and differs; all 55 focused/native checks pass. Next: recover 0D3A's
layout groups and remaining descriptor helpers. No EXACT claim.

## 2026-11-13: infobox button-group layout 7:0D3A

**Reproduced (isolated masked body):** native 7:0x0D3A, complete 181 bytes,
same reference hash/profile. A signed group selects nine mask columns at
logical 65F0; nonzero cells call recovered 0AFE. A 65-byte layout row at 65E8
conditionally calls header/footer helpers for bytes +4/+3C, adds its height
+2 to the stored height, and takes the signed maximum of widths +0/+19F.
The local index and with pointer preserve frame 6. The byte/receiver arguments
and retf 6 are confirmed in both complete 0B40/0C00 callees before their
formal declarations are refined. Their bodies remain open here.

Views use existing MAP.Pad65E8 cells at +0/+8. Row-count uncertainty remains
explicit; no storage owner or initialized-data content is invented. Layout
fields preserve the observed offsets through +3F, including the +5 string
region. `.scratch/0d3a-probe` measures 67/67 shapes, F1 1.00, 181 bytes,
no raw occurrence. `.scratch/check0d3a.py` checks all bytes outside two global
pointers and four calls, then resolves the final call to all 58 raw native
MaxLong bytes at 6:0F19. Whole build succeeds and differs; all 55 focused/native
checks pass. Next: recover header/footer rendering and descriptor selection.
No linked or stored EXACT verdict is claimed.

## 2026-11-13: infobox descriptor selection 7:1899

**Behavioral recovery with measured bridge gap:** native 7:0x1899, 476
bytes, same reference hash/profile. A packed absolute view names the existing
receiver's flag +180, kind/owner/tile/mode +1A1..+1A4, descriptor outputs
+1A5..+1B1, three pointer results +1B2/+1B6/+1BA and coordinates +1E2/+1E4.
The minimum view spans 486 existing bytes; it allocates nothing. Bounded
coordinates either select a 13:2591 record in mode 14, classify map/tile data,
or populate descriptor outputs and select 15:169A/1995 records. Invalid
coordinates retain native mode 12, tile 2 and owner 0.

The complete shared callees were inspected: 13:2591 (108 bytes), 15:169A
(262) and 15:1995 (209) return AX:DX pointers, while their current declarations
discard results. Three short inline register-to-field bridges preserve those
actual calls without new functions, pointer literals or storage. This also
preserves 169A's uninitialized result on its unmatched paths instead of
inventing nil. The 501-byte 15:17A0 has two coordinate words plus six far output
references, retf 28; a direct 14-Word adapter preserves its existing shared
ABI. Shortcut comments identify the eventual declaration fixes. No other
unit is edited. DataVal imports expose the intended logical Set1378/177D
views, with no claim about currently encoded initialized contents.

`.scratch/1899-probe` measures 479 bytes, 134 versus 133 instructions,
F1 0.9513, no raw occurrence. `.scratch/check1899.py` removes exactly one
redundant receiver LES and commutes six PUSH ES/ADD DI pairs whose operands
are independent and whose final flags/stack are identical. All 133 remaining
instructions and branch targets agree, including every field width and the
three returned-pointer stores. The three-byte growth is the receiver reload;
commutations change bytes but not size. Whole build succeeds and differs;
all 55 focused/native checks pass. Next: recover group captions and correct
shared signatures at integration; no linked or stored EXACT claim.

## 2026-11-13: infobox group header rendering 7:0B40

**Behavioral recovery with measured ABI gap:** native 7:0x0B40, 190 bytes,
same reference hash/profile. The shared 65-byte layout view now names its
+5 string[50], header coordinates +38/+3A and footer flag/coordinates
+3C/+3D/+3F, preserving 0D3A's existing offsets. Normal groups draw their
stored header. Group 2 selects a string[25] row through the selected record's
kind and the 2:2493 lookup, with the native image, style 9 and dimensions.

The complete 186-byte lookup reads only its byte argument and tables; its
only writes are to its own result slot and it calls nothing. Its shared
procedure declaration discards AL. A short bridge saves AL in the already-dead,
by-value mode parameter after the layout row is selected. This adds no local
storage or root and cannot modify the caller's index. It permits evaluating
the pure lookup before loading drawing arguments; the old selected-pointer
temporary is no longer needed. Replace this bridge when the lookup owner
publishes its byte result.

`.scratch/0b40-probe` measures 189 versus 190 bytes, 63/63 instruction counts,
shape F1 0.9048, no raw occurrence. `.scratch/check0b40.py` verifies both branch
targets, the unchanged drawing argument block and else path, the explicit
AL spill/reload, and the lookup's absence of heap writes/calls. The eight-byte
frame remains. This is semantic/ABI recovery, not full masked byte equality.
Whole build succeeds and differs; all 55 focused/native checks and lint pass.
Next: recover footer formatting and its hidden result buffers; no EXACT claim.

## 2026-11-13: infobox group footer rendering 7:0C00

**Behavioral recovery with measured ABI gap:** native 7:0x0C00, 314 bytes,
same reference hash/profile. Group 1 formats selected-record LongInt +12
 divided by four; group 2 formats (+16 * 100 div 30) divided by the signed
rule word +6. Both append a space and text block 5 and draw at the layout's
footer coordinates. Packed variant locals preserve the 264-byte native frame
and the two lifetime-overlapped string buffers.

Complete formatters 6:11A0 (570 bytes) and 6:13DA (62 bytes) take a LongInt
and a hidden far string-result destination, returning with retf 4. Their
shared procedure declarations discard that destination. Explicit caller
bridges supply it and remove its remaining four stack bytes. Both callees
only write the destination, allowing its first four bytes to hold the input
before the call. No callee or other owning unit is changed. In-place Insert
appends preserve bounded short-string behavior without an extra 256-byte
temporary; they do not reproduce native concatenation code.

`.scratch/0c00-probe` measures 441 versus 314 bytes, 153/106 instructions,
F1 0.5637, no raw occurrence. `.scratch/check0c00.py` checks frame and buffer
slots, hidden-result stack setup/cleanup, signed arithmetic, bounded append
setup and formatter output-only accesses. This is not masked byte equality.
Whole build succeeds and differs; all 55 focused/native checks pass. A global
shape search of the full linked image selects an unrelated 186-byte routine,
so its score is not attributed to this footer. Next: repair shared formatter
signatures at integration and reduce the 127-byte isolated gap. No EXACT claim.

## 2026-11-13: infobox bitmap pair initialization 7:17F3

Native 7:0x17F3 (166 bytes, same reference hash/profile) writes the nine
43-byte entry rows through DS:65EC, setting signed-byte offsets +25/+26 to
(0,1), (2,3), (4,5), (0,1), (0,1), then four (6,7) pairs. The caller at
7:22DD passes one unused far receiver; the recovered Pointer parameter keeps
that retf 4 contract. Existing TEntry7 and the MAP interior pointer view are
reused, without allocating storage or assuming encoded segment-34 contents.
`.scratch/17f3-probe` measures 38/38 instructions, F1 1.00, 166 bytes, no raw
occurrence. `.scratch/check17f3.py` checks every byte except the nine pointer
operands and proves those operands all reference one cell. Whole build succeeds
and differs; all 55 focused/native checks pass. No linked EXACT claim.

## 2026-11-13: map-name enumeration 7:3983

Native 7:0x3983 (144 bytes, same reference hash/profile) frees the old list,
searches the map-path string plus `*.map` with attribute mask 3F, removes the
last four filename characters and inserts each name, then stores the count.
TSearchRec preserves the 44-byte search buffer and name offset 30; the native
302-byte frame comprises that buffer, a count word and a concatenation string.
DS:50BC is an interior string[145] view at MAP.TileAnchorA+2C, reusing its
existing storage. No initialization contents are inferred from segment 34.
Complete FindFirst 32:0940 (67 bytes) and FindNext 32:0983 (42 bytes) establish
DOS find-first/next behavior, return status and filename conversion at +30.
`.scratch/3983-probe` measures 61/61 instructions, F1 1.00, 144 bytes, no raw
occurrence. `.scratch/check3983.py` verifies all bytes outside actual address
operands, the owned `*.map` literal and both complete stock provider controls
outside their near-call operands. Whole build succeeds and differs; all 55
focused/native checks pass. No raw-link or stored EXACT claim.

## 2026-11-13: compass dragging callback 7:346F

Canonical TKompassform.BildMouseMove at native 7:0x346F (141 bytes, same
reference hash/profile) drags only while flag +71A and Shift bit 3 are set.
GetCursorPos writes the existing +71F point; each position is clamped between
zero and the screen extent minus form extent, using the +71B origin point.
The absolute packed view names existing class storage only. Screen words
54FC/54FE must be cast to Integer before subtraction: the native subtracts
in 16 bits and sign-extends afterward, whereas unsigned Word arithmetic
promotes to LongInt and changes both semantics and bytes.
`.scratch/346f-probe` measures 57/57 instructions, F1 1.00, 141 bytes, no raw
occurrence. `.scratch/check346f.py` checks all bytes outside two globals and
seven calls plus complete MinLong/MaxLong (58 bytes each) and position setter
(34 bytes each) controls outside their own call operands. The new native
regression resolves the published callback and repeats those checks against
the actual linked helpers. Whole build succeeds and differs; all 56 focused
checks and lint pass. No linked or stored EXACT claim.

## 2026-11-13: nearby sound-event placement 20:10C6

Native 20:0x10C6 (168 bytes, same reference hash/profile) makes five attempts
to find nearby coordinates through 2:20E0, chooses event 32/33 using Random(2),
and increments the DS:551C byte grid on successful placement. Complete callee
2:20E0 (325 bytes) establishes its five signed words, two far output references
and FFFF failure result. Complete 17:2C04 (55 bytes) returns Boolean in AL,
consumes five words and tests its 7040 result against FFFF; its current shared
procedure declaration discards AL. Two short bridges save AL in an already-dead
coordinate output, without changing the six-byte frame or adding roots/storage.
The outputs are overwritten by the next successful search before reuse.
`.scratch/10c6-probe` measures 178 versus 168 bytes, 64/62 instructions,
F1 0.9524, no raw occurrence. `.scratch/check10c6.py` verifies all 62 native
instructions and branch targets after the two five-byte spill/test bridges.
Whole build succeeds and differs; all 56 focused/native checks pass. Next:
repair the shared Boolean declaration at integration to remove the ten bytes.
No linked or stored EXACT claim.

## 2026-11-13: construction choice affordability 21:0927

Native 21:0x0927 (96 bytes, same reference hash/profile) returns Boolean and
consumes two LongInts, a signed choice byte and its caller's static-link word.
It reads the player's 52-byte cost row through DS:6512, adds Extra, compares
signed against Limit and writes the choice through DS:70CE on success. Caller
21:0987 pushes the two LongInts, choice and BP explicitly. DS:6512 is the
existing pointer view at MAP.Pad64F6+1C, not a new global allocation.
The explicit SS:ParentFrame view preserves the native +4 player slot while
its enclosing caller remains unrecovered; move it into that caller's lexical
scope when recovering 0987. No segment-34 initialized bytes were interpreted.
`.scratch/0927-probe` measures 112 versus 96 bytes, 41/33 instructions,
F1 0.7027, no raw occurrence. `.scratch/check0927.py` verifies all 33 native
instructions and branch destinations after replacing two explicit far SS
pointer constructions with their native near-frame accesses and renaming the
equivalent scratch registers. The frame remains two bytes. Whole build
succeeds and differs; all 56 focused/native checks pass. No EXACT claim.

## 2026-11-13: construction borrowing and repayment 21:2A60

Native 21:0x2A60 (126 bytes, same reference hash/profile) repeatedly borrows
while balance is negative and the player's flag is clear, then repays while
balance exceeds the charge and the debt is at least the charge. Complete
15:05C6 (85 bytes) and 15:061B (107 bytes) establish their LongInt amount,
byte actor and retf 6 contracts. Their existing three-Word declarations are
retained with explicit high/low amount words. Charge 64CA is an interior
variant view of MAP.Pad64C2+8; flags at 6F28 reuse MAP.G6F28 as array[1..8].
The already-inspected pure 15:057A getter reads the player's LongInt at
6F4C+4*actor; its void shared declaration requires the same explicit inline
view used by 21:0167. No storage or root is added and no encoded initialized
data is used to establish these types.
`.scratch/2a60-probe` measures 139 versus 126 bytes, 50/45 instructions,
F1 0.9053, no raw occurrence. `.scratch/check2a60.py` checks all 45 native
instructions and branches after one nine-byte getter expansion and two
two-byte high-byte clears for the legacy Word arguments. The frame stays
empty and charge order, signed comparisons and flag offset agree. Whole
build succeeds and differs; all 56 focused/native checks pass. Next: correct
the shared getter/actor declarations at integration. No EXACT claim.

## 2026-11-13: construction terrain and neighborhood gates 21:11F7

Native 21:0x11F7 (114 bytes, same reference hash/profile) starts true, rejects
choice 10 when the coordinate lookup is below 180, and rejects rule tags 11/9
when the nested neighborhood scan returns true. The parent's +4 static link
reaches its outer frame, whose +8 actor and -5 kind are distinct from the
parent's +8/+6 coordinate words. Explicit SS views preserve these slots.
Complete 6:180D (80 bytes) confirms a bounded byte lookup on a half-resolution
126-column grid. Complete 21:1098 (351 bytes) confirms a Boolean conflict scan
with a single static-link word and ret 2. Its otherwise-empty declaration is
made to consume that word; its body remains pending. A short caller bridge
pushes the current BP and saves AL in the unused byte of the existing frame.
`.scratch/11f7-probe` measures 175 versus 114 bytes, 66/38 instructions,
F1 0.50, no raw occurrence. `.scratch/check11f7.py` verifies all 38 native
instructions and branch targets after three explicit SS frame bridges, an
equivalent folded byte comparison and a five-byte result bridge. Frame size
stays two. In particular, a true conflict result rejects placement. Whole
build succeeds and differs; all 56 focused/native checks pass. Next: recover
1098 and restore lexical nesting as the enclosing bodies become available.
No linked or stored EXACT claim.

## 2026-11-13: sound-triggered tile-area clearing 20:1000

Native 20:0x1000 (198 bytes, same reference hash/profile) saves the tile kind,
calls 17:6975, 15:280B and 17:6C5A with the original coordinates, then applies
effect DB across the kind's width/height rectangle when outside Set1358.
An absolute Pointer view of the adjacent X/Y parameters preserves the existing
15:280B declaration's four-byte argument without claiming these coordinates
are a dereferenceable pointer. Callee entry/stack/return evidence establishes
6975's two words (567 bytes), 280B's two coordinates and byte actor (2662),
6C5A's unused two-word contract (49) and 0324's three-word/effect contract
(10464); no claim is made to have reconstructed these shared bodies.
`.scratch/1000-probe` measures 67/67 instructions, F1 1.00, 198 bytes, no raw
occurrence. `.scratch/check1000.py` verifies all bytes outside three identified
globals and five calls, including repeated shape-pointer identity, the ten-byte
frame, signed bounds and byte effect. Whole build succeeds and differs; all
56 focused/native checks pass. No linked or stored EXACT claim.

Full `make check` after 21:11F7 ran 132 tests: eight failures and one skip,
identical to the previously isolated baseline set (menu helper, two key/hide
subtests, two flag-refresh subtests, volume/activation and generated status).
Lint passed. The unit-test failure stops the later Makefile check stages;
managed-source refresh and docs checks are run separately. No new failure
is attributed to these recovered procedures.

## 2026-11-13: same-owner neighborhood conflict scan 21:1098

Native 21:0x1098 (351 bytes, same reference hash/profile) scans a two-cell
margin around the proposed footprint, stopping once it finds a bounded tile
outside Set1358 with the same owner and rule tag 0/1. Coordinates belong to
its grandparent frame; kind and actor belong to the next enclosing frame.
Explicit SS views preserve this static-link chain, the signed arithmetic and
native result/I/J/found slots in an eight-byte frame. The declaration now
returns Boolean while retaining ret 2, completing the result contract used
by recovered 11F7. Existing shape, map, owner and rule allocations are reused.
`.scratch/1098-probe` measures 527 versus 351 bytes, 203/117 instructions,
F1 0.575, no raw occurrence. `.scratch/check1098.py` checks all 96 normalized
operations and control-flow destinations after seven exact SS-frame bridge
patterns, two commutative bounds, commuting pure actor/grid reads and branch
expansion. It also checks the native reused DI frame reference before the
inner-loop initializer. This is a structural semantic check, not byte equality.
Whole build succeeds and differs; all 56 focused/native checks pass. Next:
recover the footprint predicate and restore lexical nesting with its callers.
No linked or stored EXACT claim.

## 2026-11-13: construction footprint validity 21:0F67

Native 21:0x0F67 (305 bytes, same reference hash/profile) visits every cell of
the proposed footprint. It rejects out-of-bounds cells, tiles outside Set1358
and ground bytes at least 10. Kinds 58..6B also require the native repeated
6:1FDB checks: the second call is retained even after the first returns one.
The complete 178-byte 1FDB body returns a byte maximum of four map samples
inside the strict map interior, calling the already-verified MaxLong provider.
Explicit SS views retain parent coordinates, grandparent kind and all native
result/index/loop-bound slots in the ten-byte frame.
`.scratch/0f67-probe` measures 435 versus 305 bytes, 162/100 instructions,
F1 0.6412, no raw occurrence. `.scratch/check0f67.py` checks all 80 normalized
operations and branch destinations after eight exact SS-view patterns and
equivalent evaluation of the two for-loop bounds. The native DI reuse for
initial coordinates is checked; every-cell traversal and both repeated height
calls remain. Whole build succeeds and differs; all 56 focused/native checks
pass. Next: recover the placement predicate and its enclosing search, then
replace the explicit frame views with native lexical nesting. No EXACT claim.

## 2026-11-13: construction placement predicate 21:1269

Native 21:0x1269 (160 bytes, same reference hash/profile) compares the proposed
coordinate's region against the parent search's saved region, validates the
footprint, then accepts an active override or requires owner adjacency and
the terrain/neighborhood gates. Complete 6:1E62 (305 bytes) returns a Word
region value. This caller explicitly sign-extends that result while the saved
parent Word is zero-extended; `LongInt(SmallInt(...))` preserves the distinction
for values above 7FFF. Complete 21:0CB6 (378 bytes) confirms its byte actor,
two signed coordinates, two byte dimensions, Boolean result and ret 10.
Both recovered nested predicates receive the current BP through short ABI
bridges, saving their Boolean returns in the unused frame byte. Explicit SS
views preserve the parent's -4 region, -5 kind and +8 actor slots.
`.scratch/1269-probe` measures 228 versus 160 bytes, 88/59 instructions,
F1 0.6122, no raw occurrence. `.scratch/check1269.py` verifies all 55 normalized
operations and branch destinations after five exact frame-view patterns,
two return bridges and branch expansion. It checks the native reused DI for
the first kind read, the signed/unsigned comparison, byte dimensions and
short-circuit call order. Frame size remains two. Whole build succeeds and
differs; all 56 focused/native checks pass. Next: recover the enclosing search
and restore lexical nesting to remove these frame bridges. No EXACT claim.

## 2026-11-13: randomized construction position search 21:1309

Native 21:0x1309 (237 bytes, same reference hash/profile) saves the requested
kind, original coordinates and region, then tries at most 51 randomized
positions. Each axis adds Random(17) to the signed 16-bit original-minus-eight
and shape-extent adjustment. A successful placement updates both output
coordinates; failure preserves them. Its actor byte plus far var coordinate
contract is confirmed by caller 21:1454. Local declarations preserve every
native slot through -12 and the 18-byte frame. A short inline ABI bridge
passes X/Y/current BP to recovered 1269 and branches on AL without adding a
result temporary, fabricated root or callee. The Pascal skip label produces
the original conditional branch exactly; it disappears when nesting returns.
`.scratch/1309-probe` measures 85/85 instructions, F1 1.00, 237 bytes, no raw
occurrence. `.scratch/check1309.py` checks every byte outside two globals and
four call operands, repeated shape-pointer identity, signed arithmetic and
attempt limits. Whole build succeeds and differs; all 56 focused/native checks
pass. Next: restore lexical nesting, one predicate at a time, and remove the
measured SS-view gaps. No linked or stored EXACT claim.

## 2026-11-13: restore placement predicate lexical scope 21:1269

Moved recovered 1269 into its native 1309 search scope. Actor, kind and region
now use compiler-generated static links; the search calls its nested predicate
normally, removing its explicit BP/branch bridge. The two lower predicate
return bridges remain until those functions move into their native scopes.
`.scratch/nest1269-probe` measures 173 versus 160 bytes, 62/59 instructions,
F1 0.9256. `.scratch/check-nest1269.py` checks all native operations and branch
targets outside the two five-byte result bridges and one three-byte expanded
branch. This removes 55 of the previous 68 extra bytes. Independently,
`.scratch/nest1269-parent` and its check retain complete 237-byte non-address
agreement for 1309. Both native frame sizes and parameter layouts remain.
Whole build succeeds and differs; all 56 focused/native checks pass. Next:
nest 0F67 and 11F7, then 1098, and measure each changed caller. No EXACT claim.

## 2026-11-13: restore footprint scan lexical scope 21:0F67

Moved 0F67 into 1269. Compiler-generated static links now reach coordinates
and the enclosing kind directly, and the caller uses the Boolean result
without a bridge. `.scratch/nest0f67-probe` measures 100/100 instructions,
F1 1.00 and 305 bytes, eliminating the previous 130-byte gap. Its check verifies
every byte outside four globals/four calls, repeated pointer identity and the
two height calls' common provider. Separate predicate/parent controls measure
165 versus 160 bytes (one remaining result bridge) and 237 native bytes;
their complete operation/branch and non-address checks pass respectively.
Whole build succeeds and differs; all 56 focused/native checks pass. Next:
nest 11F7 and 1098. No linked or stored EXACT claim.

## 2026-11-13: restore terrain gate lexical scope 21:11F7

Moved 11F7 into 1269 and removed the caller's remaining result bridge and
unused local. A choice case preserves the native explicit AL load/comparison;
the equivalent memory comparison was one byte shorter but differed from the
native instruction sequence. The neighborhood return bridge remains pending.
`.scratch/nest11f7-probe` measures 119 versus 114 bytes, 39/38 instructions,
F1 0.9610. Its check verifies every operation and branch outside the sole
five-byte bridge. Separate predicate/parent controls now have complete
160/237-byte non-address agreement, including all frame and operand widths.
Whole build succeeds and differs; all 56 focused/native checks pass. Next:
nest 1098 and verify the complete contiguous cluster. No EXACT claim.

## 2026-11-13: restore neighborhood scan lexical scope 21:1098

Moved 1098 into 11F7 and removed the caller's result bridge/local. Compiler
static links now reproduce all three enclosing levels directly. The recovered
search and four nested predicates are contiguous in native order.
`.scratch/nest1098-probe` measures 117/117 instructions, F1 1.00 and 351 bytes;
its check verifies all non-address bytes and consistent global aliases.
Separate controls retain 305-byte footprint, 114-byte gates, 160-byte predicate
and 237-byte search agreement. `.scratch/check-cluster.py` checks the entire
1167-byte cluster outside nine globals, eleven far calls and the external near
call to 0CB6. All four internal near-call operands agree raw. The nine global
identities remain consistent and distinct across all five routines. Relative
to the explicit-frame versions this removes all 435 extra bytes.
Whole build succeeds and differs; all 56 focused/native checks pass. A strict
search for the 237-byte parent in the linked image finds no retained body;
genuine unrecovered caller paths still prevent this cluster from linking.
The measurements above are isolated controls, not retained-link claims. Next:
recover the genuine coordinate-transfer wrapper and remaining callers. No
linked or stored EXACT claim.

## 2026-11-13: successful-search coordinate transfer 21:1454

Native 21:0x1454 (94 bytes, same reference hash/profile) copies the actor's
coordinate pair through DS:70A6, calls recovered 1309 with a far var pair,
and copies successful results through DS:70A2. Both pointer cells reuse MAP's
existing Pad7080 interior storage at +26/+22 and remain four bytes apart.
TFit21 preserves the four-byte signed coordinate pair. The one-row unchecked
array view states the native lower bound two without inventing the table's
allocation extent. No new global or reachability root is introduced.
`.scratch/1454-probe` measures 33/33 instructions, F1 1.00, 94 bytes, no raw
occurrence. `.scratch/check1454.py` verifies all bytes outside the two pointer
cells and one near call, their four-byte relationship, frame eight and
conditional output transfer. Whole build succeeds and differs; all 56
focused/native checks pass. No linked or stored EXACT claim.

## 2026-11-13: bounded construction random walk 21:0E30

Native 21:0x0E30 (311 bytes, same reference hash/profile) makes at most 100
steps, moving each current coordinate by Random(5)-2 and clamping to 0..250.
It retains the initial region and requires a matching region before accepting
the actor override or ground bytes 10..58. Unlike 1309, unsuccessful attempts
continue from the current walking position. Output coordinates change only
on success. The caller-specific signed conversion of the Word region result
matches native CDQ; the saved region remains unsigned. Existing MinLong,
MaxLong and region declarations preserve all eight call contracts.
`.scratch/0e30-probe` measures 115/115 instructions, F1 1.00, 311 bytes, no raw
occurrence. `.scratch/check0e30.py` verifies every byte outside two globals
and eight calls, repeated data aliases, four distinct/paired callee groups,
frame ten, loop bounds, clamp arithmetic and conditional coordinate writes.
Whole build succeeds and differs; all 56 focused/native checks pass. Next:
recover 13F6, its coordinate-transfer caller. No linked or stored EXACT claim.

## 2026-11-13: random-walk coordinate transfer 21:13F6

Native 21:0x13F6 (94 bytes, same reference hash/profile) copies the actor's
pair from 70A2 into a temporary, calls recovered 0E30, and transfers a successful
result to 70A6. Existing MAP.Pad7080 pointer views and the four-byte TFit21 pair
are reused, with the same explicitly unchecked one-row view as 1454.
`.scratch/13f6-probe` measures 33/33 instructions, F1 1.00 and 94 bytes;
its check verifies every non-address byte, frame eight, Boolean return and
the pointer cells' four-byte relationship. Whole build succeeds and differs;
all 56 focused/native checks pass.

An additional isolated control compiles actual recovered bodies 0CB6, 0E30,
1309 with its four nested predicates, and both coordinate-transfer wrappers
in native order. `.scratch/check-build-cluster.py` verifies the complete
2044-byte nine-procedure cluster outside eleven globals and 21 far calls.
All seven near-call operands agree raw, including the adjacency call to 0CB6;
all eleven globals are consistent/distinct and coordinate roots remain four
bytes apart. This is not a whole-image retention or raw-link verdict. Next:
continue the remaining initialization and placement bodies. No EXACT claim.

## 2026-11-13: selected-map transfer and loading timer 7:3A95

Native 7:0x3A95 (163 bytes, same reference hash/profile) appends `.map` to the
selected string at receiver +197/+19B and copies at most 12 characters into
DS:1322. It hides the form at 66CA, writes Timer.Tag=1000 through the 6456
receiver's +184 timer, sets the canonical +190/+191 bytes to 1/0, sets interval
one and enables the timer, then calls recovered 3DFA. Complete native setters
27:125E/123D (33 bytes each) distinguish Word interval +1C and Boolean enabled
+1A; Tag is the inherited LongInt at +C/+E. Native 30:56CE is Hide (19 bytes,
including its zero argument), not Show. Provider checks caught that distinction
before the draft was applied.

The filename is an interior view, not another allocation. Existing DataVal
PadData1200_0000 owns 138 bytes immediately before canonical Set1358. Code's
1322 destination is 54 bytes before that anchor, hence offset 84 within the
span; the 13-byte short-string extent fits. `.scratch/3a95-data-probe` compiles
the actual current DataVal source with a same-invocation map and an explicit
Ofs(Set1358) control. Its check proves the compiled destination is likewise
54 bytes before Set1358 and offset 84 within that owner. No encoded segment-34
contents or apparent VMTs establish the binding. The overwritten initial
filename contents are not assumed. Rebind this explicitly named span when
the shared data-layout work regenerates it; no loader/data unit is edited here.

Both isolated controls measure 52/52 instructions, F1 1.00 and 163 bytes,
with no raw occurrence. Checks verify every non-address byte, the `.map`
literal, frame 256, all field widths, Hide's complete control, both timer
setters outside their calls and their common UpdateTimer target. Whole build
succeeds and differs; all 56 focused/native checks pass. Import audit via the
public NE readers finds 225 ordinal imports versus native 241, no extras and
16 missing; the exact missing set is in `.scratch/import-audit3a95.json`.
No linked or stored EXACT claim.

## 2026-11-13: actor coordinate and state initialization 21:0002

Native 21:0x0002 (357 bytes, same reference hash/profile) clears three actor
state arrays for actors 2 through byte 1479, locates each actor's first owned
cell in a 1..250 scan, and stores its coordinate pair through 70A2. The second
scan samples owned ground 10..58 using Random(3), then calls 6:0CAF with its
70E6 row, original Y/X ordering and Random(4). Complete callee 0CAF (113 bytes)
passes offsets 0/4/8 by reference to 0AF2, proving its row contains three mutable
far PChar cursors. Existing GFX.TThree6 is the canonical 12-byte type; no byte
triple or new allocation is invented. Pointer cells reuse MAP padding views.

A TFit21 absolute view of X covers adjacent native X/Y words. It supports both
the four-byte coordinate copy and the two native 250 stores that terminate
both for loops, without assigning protected control variables or adding locals.
One-row unchecked table views retain native lower bound two and strides four
and twelve until allocation extents are recorded. `.scratch/210002-probe`
measures 116/116 instructions, F1 1.00 and 357 bytes, no raw occurrence. Its
check verifies every non-address byte, eight consistent/distinct globals,
three call bindings, frame eight and all scan/counter/record widths. Whole
build succeeds and differs; all 56 focused/native checks pass. Full check
after 7:3A95 ran 132 tests with the same eight baseline failures and one skip.
No linked or stored EXACT claim.

## 2026-11-13: construction rule reader 21:37DA

Native 21:0x37DA (177 bytes, same reference hash/profile) opens the data
folder plus `Compbau.dat` and reads a 13 by 7 byte table through 70EE. Signed
ShortInt counters and signed Integer input preserve the negative-to-FF mapping.
The canonical MAP.G4DE2 owner is viewed as string[145]; no new storage is added.
Unchecked text IO matches the native sequence. The input operation is Read,
followed by ReadEnd, not Readln; runtime entry comparisons distinguish them.

The isolated control measures 66/66 instructions, F1 1.00 and 177 bytes, no
raw occurrence. `.scratch/check37da.py` checks every non-address byte, the
filename literal, both table-root uses, frame 516 and entry blocks of all seven
runtime providers. Callback/code addresses within those blocks are normalized;
this is not complete library-body proof. Whole build succeeds and differs;
all 56 focused/native checks pass. No linked or stored EXACT claim.

## 2026-11-13: canonical compass release callback 7:34FC

Native 7:0x34FC (91 bytes, same reference hash/profile) calls the +604
embedded object's virtual slot +20 with X, Y, image and receiver (12 bytes).
The VMT is a near DS word at instance +9, not the far pointer in the older
free helper. A short inline dispatch preserves that ABI without invented
VMT storage or implementations. True refreshes Bild; false restores saved
height +723 only when active +71A and not latched +725. The published callback
is now the recovered definition; the obsolete free helper is not its binding.

An ignored scratch expansion of iterated DGROUP has 19074 logical bytes from
11641 encoded bytes. Constructor 7:2EA9 passes VMT 197A to native 24:083B at
receiver +604; the call's relocation chain verifies segment 24. Expanded VMT
197A has size/negative-size 0116/FE EA and slot +20 resolves via its segment
fixup to 2:14F7. That complete 54-byte callee returns Boolean in AL and retf12;
its complete underlying 24:0998 handler also returns AL and retf12. This
cross-check does not use raw encoded offsets and does not alter the loader.

The isolated control measures 31/31 instructions, F1 1.00 and 91 bytes, no
raw occurrence. The new native regression verifies the retained published
body's complete non-address bytes, including the unmasked indirect call,
and complete Refresh/height-setter controls outside direct calls. Whole build
succeeds and differs; all 57 focused/native checks pass. This does not prove
constructor integration or initialized embedded objects in the rebuilt game.
No linked or stored EXACT claim.

## 2026-11-13: canonical load-window release callback 7:3EF5

Native 7:0x3EF5 (166 bytes, same reference hash/profile) probes embedded
objects +3CD, +4E3, +2B7, +1A1 in that order through near-DS VMT slot +20.
Boolean short circuit reaches a single Bild.Refresh. Constructor sites
3BDC/3BAB/3C2D/3C58 bind those objects to logical DGROUP VMTs
1EE2/1EBE/1E9A/1E76 respectively. The scratch logical expansion and segment
relocation chains establish all four slot targets as the fully read 2:14F7
Boolean handler with retf12. No loader or data-unit changes are made.

The isolated control measures 57/57 instructions, F1 1.00 and 166 bytes, no
raw occurrence. The native release regression now checks both published
callbacks, leaving all indirect dispatch bytes unmasked and checking Refresh's
complete 19-byte provider. Whole build succeeds and differs; all 57 focused
checks pass. Embedded-object initialization still depends on unrecovered
constructors. No linked or stored EXACT claim.

## 2026-11-13: canonical load-window press callback 7:3E24

Native 7:0x3E24 (209 bytes, same reference hash/profile) first probes the +180
selector at virtual slot +20 with X, Y, Shift, image and receiver (14 bytes).
Then buttons +4E3, +3CD, +2B7, +1A1 use slot +1C with the 12-byte coordinate
ABI, stopping on first true and refreshing once. Constructor 3C01 supplies
selector VMT 1E52; its logical +20 fixup resolves to native 7:36A2. The complete
51-byte wrapper and its complete 188-byte 24:0431 callee return Boolean AL
with retf14 and read only the low Shift byte. The four button VMT +1C entries
resolve to fully read 2:14C1, which delegates to fully read 24:0958 and returns
Boolean AL with retf12. All bindings use the scratch expanded DGROUP, never
raw encoded logical offsets.

The isolated control measures 72/72 instructions, F1 1.00 and 209 bytes, no
raw occurrence. The native callback regression now also checks this retained
published body, keeping its five indirect calls and Shift width unmasked.
Whole build succeeds and differs; all 57 focused checks pass. Reconstructed
constructor integration remains incomplete; no linked or stored EXACT claim.

## 2026-11-13: compass mode indicator redraw 7:3256

Native 7:0x3256 (211 bytes, same reference hash/profile) clears the four
selected bytes +2B3/+3CB/+4E3/+5FB, maps mode 0/3/2/1 to buttons 0/1/2/3,
redraws all four via near VMT slot +14, then refreshes the image. The mode
uses canonical DataVal.Pred7c, the existing ShortInt absolute alias over
PredPair; no storage is added. Rebrew data-list does not inventory that Pascal
absolute alias, so its owning declaration and generator carve at 007C were
checked directly. The shared iterated-data layout repair remains separate.
A var record receiver, with 280-byte button stride and selected byte +10F,
preserves the native single LES across the flag clears and first case arm.
The first Pointer-alias draft added four LES instructions and was discarded.

Constructor-selected VMTs 18FA/191A/193A/195A all resolve logical +14 to
2:1572 (complete 96-byte callee read), with image and receiver and retf8.
The isolated control measures 65/65 instructions, F1 1.00 and 211 bytes,
no raw occurrence. `.scratch/check3256.py` checks all bytes outside the mode
address and direct Refresh address, leaving the four indirect slots intact;
Refresh's complete 19 bytes agree raw in that control. Whole build succeeds
and differs; all 57 focused checks pass. This remains an isolated measurement
until a genuine caller retains it; no linked or stored EXACT claim.

## 2026-11-13: compass full redraw and height transfer 7:314F

Native 7:0x314F (244 bytes, same reference hash/profile) invokes the +604
widget's near VMT +C with the image, updates the same four mode indicators
as 3256, redraws the four buttons at +14, then assigns image.Height to the
form. Logical VMT 197A +C resolves to fully read 24:00BA (42 bytes, retf8),
which gates virtual drawing by its +8 flag. Mode uses canonical Pred7c.
The existing DATWIN 0456 caller passes an untyped receiver; its public var
contract is preserved with a local absolute TModeView7 view. An initially
typed formal compiled in isolation but rejected that real caller, and was
replaced before committing. No caller or other unit is changed.

The isolated control measures 75/75 instructions, F1 1.00 and 244 bytes,
no raw occurrence. `.scratch/check314f.py` checks every byte outside mode
and the height-setter address, including all five indirect dispatches; the
complete 34-byte height-setter control agrees outside its direct call.
Whole build succeeds and differs, and all 57 focused checks pass. A strict
whole-image scan finds no retained complete candidate; no linked or stored
EXACT claim is made.

## 2026-11-13: construction tile classifier 21:064B

Native 21:0x064B (297 bytes, same reference hash/profile) returns byte codes:
6 for failed bounds, 3 for a mid tile outside Set1358, 1 for ground two,
4 for ground 10..58, 2 for ground 59..94 outside Set13F8, 5 for a third-map
tile outside Set13D8, otherwise zero. Repeated map reads, unsigned bounds and
both native byte locals are preserved. Complete bounds wrapper 6:1FC2
(25 bytes) and its signed gate 1F93 (47 bytes) establish reversed Y/X argument
ordering. The procedure is near and returns AL with ret4.

Set13D8/13F8 are interior views of existing DATAVAL.PadData1200_00CA at +40/+60,
not allocations. The control compiles the actual current DATAVAL source and
proves their displacements +80/+A0 from canonical Set1358. Initialized set
contents remain subject to the shared iterated-data repair; this work does
not interpret encoded bytes at logical offsets or modify the data owner.

The isolated control measures 95/95 instructions, F1 1.00 and 297 bytes,
no raw occurrence. `.scratch/check064b.py` checks all non-address bytes,
six consistent/distinct roots, both set deltas, the bounds wrapper outside
its call and the complete 32-byte set-bit helper including both returns.
Whole build succeeds and differs; all 57 focused checks pass. Genuine caller
recovery and shared data-layout repair remain; no linked or stored EXACT claim.

## 2026-11-13: queued construction candidate extraction 21:1DED

Native 21:0x1DED (343 bytes, same reference hash/profile) selects queue 70E2
or 70E6 by the actor's 70D6 flag. A common three-cursor count gates Random(count)
plus one; byte wrapping, including count FF, is retained. It reads a coordinate
and direction through 6:0D20, stores them through 70AA/70AE, then removes that
queue entry with 6:0D71. Complete callee reads establish 0D20's 81-byte body,
far cursor record/index/output-pointer arguments, AL result and retf10; 0D71's
90-byte body uses a far cursor record/index, AL and retf6; 0DCB's complete
74-byte body counts three four-byte cursors and returns AL with retf4.
The public GFX 0D20/0D71 declarations remain scalar procedures in the other
lane, so two narrow assembly bridges preserve the actual ABI and result.
No replacement provider or storage is created. The canonical GFX cursor
record, existing MAP padding views and unchecked twelve-byte row views are used.

The isolated control measures 126/126 instructions, shape F1 1.00 and 343
bytes, no raw occurrence. Strict comparison finds 20 different bytes in ten
equivalent register encodings: inline assembly emits 01C7 for eight native
03F8 additions and 88C2 for two native 8AD0 moves. `.scratch/check1ded.py`
checks those exact alternatives, all other non-address bytes, five consistent
roots, queue/coordinate-code deltas four, all eight repeated call bindings,
the count provider outside its calls, and current shared stub pop counts.
Whole build succeeds and differs; all 57 focused checks pass. This is not a
complete byte match. Runtime integration also requires the GFX owner to
recover 0D20/0D71, currently empty providers. No linked or stored EXACT claim.

## 2026-11-13: bounded queued placement loop 21:1F44

Native 21:0x1F44 (284 bytes, same reference hash/profile) tries at most ten
queued candidates, stopping on success or exhaustion. It copies the coordinate
from 70AA and direction from 70AE, optionally invokes MAP 53FE for active
actors, advances one tile with 0582, classifies it with 064B and retries or
calls 53FE for classifier code five. Attempts is LongInt; the two flags, two
byte temporaries, coordinate record and Boolean result preserve frame fourteen.
Fixup chains at 1FDC/2029 prove the far callee is 22:53FE, not a same-offset
candidate in another segment. Its complete 597 bytes establish Y/X Integers,
direction/actor Bytes, AL result and retf8, matching the existing MAP contract.
The already recovered 0582 definition is moved before its new caller without
changing its body, to satisfy private Pascal declaration order.

The isolated control measures 98/98 instructions, F1 1.00 and 284 bytes,
no raw occurrence. `.scratch/check1f44.py` verifies all non-address bytes,
three consistent roots, coordinate/direction separation four and both far
calls sharing a provider. The relative call to the real preceding 343-byte
queue reader agrees raw. The separate existing 0582 pointer-form provider
measures 225 versus native 201 bytes, with eight extra LES instructions; no
provider match is claimed. The scratch MAP provider is a signature-only stub,
not behavioral evidence. Whole build succeeds and differs; all 57 focused
checks pass. Shared cursor helpers and initialized data still need integration;
no linked or stored EXACT claim.

## 2026-11-13: queued placement result wrapper 21:2060

Native 21:0x2060 (27 bytes, same reference hash/profile) takes an actor Byte,
calls the recovered 1F44 loop, saves its Boolean in the second native byte
local and copies that to the function result. The near ABI returns AL with
ret2. The isolated control measures 10/10 instructions, F1 1.00 and 27 bytes;
all 27 bytes agree raw, including the call to the actual recovered 284-byte
placement loop immediately before it. This raw isolated agreement earns no
whole-image or stored EXACT verdict. Whole build succeeds and differs;
all 57 focused checks pass. The known shared-helper/data integration limits
of the called placement loop still apply.

## 2026-11-13: actor construction evaluation 21:163B

Native 21:0x163B (256 bytes, same reference hash/profile) evaluates the actor's
70A2 coordinate and 70DA building kind through 6:04E3, with a LongInt cost
output and Word error. Error fourteen becomes zero; on zero it invokes
15:1D21, then rebuilds the candidate queue when 70D6 is active and 70CE is zero.
Callee entry/exit and stack reads establish 04E3's two Integers, two Bytes,
LongInt output and retf12, matching GFX's existing contract. Native 15:1D21
(200 bytes) takes Y/X words, kind/actor/state Bytes and LongInt cost, retf14.
Its other-lane declaration is seven Words, so an ABI block preserves native
byte pushes without changing that provider. Four existing MAP roots are used.

The 14B2 call passes the coordinate as a four-byte value record. This matches
its own BP+6/+8 fields and ret8, and its only inventoried caller here is 163B.
Its required private signature is amended while its body remains a stub for
the next recovery. Separate coordinate expressions initially emitted five
extra instructions/fourteen bytes; the record-value call removes them.

The isolated control measures 90/90 instructions, shape F1 1.00 and 256 bytes,
no raw occurrence. `.scratch/check163b.py` checks all non-address bytes apart
from six explicitly identified alternate ADD encodings (01C7 versus native
03F8), four consistent roots and callee pop counts 12/14/8. Scratch external
providers verify signatures only. Whole build succeeds and differs; all 57
focused checks pass. Full check after 2060 ran 133 tests with the same eight
baseline failures and one skip. No complete byte match, linked or stored
EXACT verdict is claimed; shared-provider integration remains incomplete.

## 2026-11-13: construction candidate queue rebuild 21:14B2

Native 21:0x14B2 (393 bytes, same reference hash/profile) clears actor queue
70E2, computes the footprint from the 16-byte 54F2 shape rows, then scans its
two-cell margin. Mid-map membership in Set1358, third-map membership in
Set13D8 and a positive minimum ground sample qualify a tile. Four calls append
that coordinate with codes zero through three in native order. The footprint
coordinate is a by-value TFit21, consistent with the recovered caller's paired
pushes. Local order and compiler loop bounds preserve frame twelve. The first
Byte is the building kind used to index shape dimensions. Existing MAP roots,
canonical GFX three-cursor types and the already evidenced DATAVAL set view
are reused without new storage or additional bounds guards.

Complete callees establish 6:0E15 reset (45 bytes, far record/retf4), 6:208D
minimum sampling (178 bytes, Integer pair/AL/retf4) and previously read 6:0CAF
append (113 bytes, far record/three Words/AL/retf10). The isolated control
measures 144/144 instructions, F1 1.00 and 393 bytes, no raw occurrence.
`.scratch/check14b2.py` verifies all non-address bytes, six consistent roots,
set delta +80 and eight call bindings, plus complete reset45, set-helper32,
sample178 and append113 controls outside calls and the sample's Map0 address.
Whole build succeeds and differs; all 57 focused checks pass. Initialized
sets and shared cursor removal/read providers still need integration; no
linked or stored EXACT claim is made.

## 2026-11-13: local event action dispatcher 20:19D2

Native 20:0x19D2 (333 bytes, same reference hash/profile) dispatches action
kinds zero through eight. Cases 0/2/4/6/7 enqueue HAUS messages 21/2F/30/18/19
with actor, tile owner, four zeros, Y/X and a final zero; case three invokes
ANIM 0324 with code three; cases one/eight clear the tile area through the
recovered 1000 helper; case five is empty. The native CS table has nine words
and body order 0,3,1,2,4,5,6,7,8. Kind is ShortInt: native 98 sign extension
rather than the unsigned draft's two-byte XOR AH is reproduced while the
unsigned upper-bound gate rejects negative selectors. Actor is Byte and
coordinate words are Integer; the near routine returns with ret8.

Native HAUS 0A54 stack reads and retf20 establish its existing ten-Word ABI
(the final flag is read as a byte); no complete 2197-byte provider match is
claimed. The previously read ANIM 0324 uses three Words/retf6. The isolated
control measures 130/130 instructions, F1 1.00 and 333 bytes, no raw occurrence.
`.scratch/check19d2.py` checks all non-address bytes, five consistent owner-root
uses, all nine rebased CS targets, both near calls to the actual recovered
198-byte clear helper, five identical message bindings and external pop20/6.
It also checks the complete clear body outside calls and its globals. External
scratch stubs establish signatures only. Whole build succeeds and differs;
all 57 focused checks pass. No linked or stored EXACT claim.

## 2026-11-13: canonical compass press and drag callback 7:3329

Native 7:0x3329 (326 bytes, same reference hash/profile) clears the drag flag,
probes the four mode buttons with 24:0666, then probes +604 through near VMT
slot +1C. A handled press refreshes the image. Otherwise a press in the top
strip captures the cursor, subtracts Left/Top, saves/restores the roll-up height
and records the ssDouble bit. The complete 97-byte 24:0666 callee establishes
its two coordinate words/image/receiver ABI, Boolean AL and retf12; its provider
in SEG24 remains empty here. The +604 VMT binding and full press-handler
contracts were already established while recovering 34FC.

TKompassform's opaque 1446-byte tail is replaced with observed fields:
36 bytes of padding, four 280-byte buttons, the 278-byte +604 widget and a
packed twelve-byte drag record. This retains size 0726, image +17C, active
+71A, origin +71B/+71D, current +71F/+721, saved height +723 and latch +725.
No form model or other class layout changes. Typed native button calls and
small AL-branch/VMT blocks preserve the original sequence; no replacement
VMT or method bodies are invented. A scratch abstract Turbo-object declaration
was rejected by Delphi 1, so that unsupported alternative was not applied.

The isolated control measures 104/104 instructions, F1 1.00 and 326 bytes,
no raw occurrence. `.scratch/check3329.py` verifies every byte outside seven
direct addresses, all indirect dispatch/branch/field bytes, four equal button
bindings, full Refresh19 and height34 controls outside calls, and the cursor
import's actual fixup-chain identity USER ordinal17. The permanent native
callback regression now includes the retained published press callback. Whole
build succeeds and differs; all 58 focused/native checks, including every form
instance size/published offset, and ruff pass. Runtime initialization still
requires the +604 constructor and SEG24 handlers; no linked or stored EXACT
claim is made.

## 2026-11-13: sound filename selector 20:2824

Native 20:0x2824 (1850 bytes, same reference hash/profile) selects forty-two
WAV filenames and concatenates a directory into a local short string. Cases
26..28 use directory 5304; the other thirty-nine use 51E0. All forty-two arms
have the same directory-copy/CS-literal-concat/local-assignment sequence.
A final copy writes the hidden string result at BP+6; near ret2 consumes only
the explicit Byte index. Local Name plus the compiler concat temporary give
frame 0200. Out-of-range indices retain the original uninitialized-local path;
no additional default behavior is introduced. The sound initializer calls only
indices 1..42.

Directory references are read-only short-string views within existing
MAP.TileAnchorA at +150/+274. Both complete 256-byte read views fit the
1064-byte owner, and their difference 0124 is preserved. No new allocation or
assumption about initialized DGROUP contents or exact logical directory
capacity is made; startup recovery should name these interior fields.
Filename contents come from native CS literals, independent of iterated data.

The isolated control measures 733/733 instructions, F1 1.00 and 1850 bytes,
no raw occurrence. `.scratch/check2824.py` verifies every non-address byte,
all forty-two complete short-string literals, the two consistent directory
roots/delta, all forty-two rebased CS targets and the repeated three-provider
pattern of 127 runtime calls. Whole build succeeds and differs; all 58 focused
checks pass. This is an isolated body measurement, not a linked or stored
EXACT verdict.

## 2026-11-13: sound mixer initialization 20:2F5E

Native 20:0x2F5E (344 bytes, same reference hash/profile) gates on sound flag
0062, queries hardware volume via MMSYSTEM#415, converts its low word to a
percentage by signed LongInt division by 655, saves the four numeric volume
cells, clears wave slots 1..42, queries WAVEMIX#14, opens a session through #15,
loads the forty-two filenames through #5, opens channels through #6 and invokes
recovered activation 254F. USER#104 warning calls, including the two consecutive
warnings on the final error path, are preserved. Reading the actual 33:14E1
helper's IDIV path distinguished division from multiplication. Config +2 is
modeled as LongInt one, reproducing the native pair of immediate word stores;
two separate Word assignments emitted a different five-byte sequence.

New WAVEMIX declarations retain ordinal identities and the observed pointer,
Word-slot and AX/DX return contracts without asserting unavailable API names.
Standard MMSystem/WinProcs declarations supply volume query and warning calls.
The native 908-byte frame is preserved: twenty-byte info, ten-byte config,
word locals, an explicitly unresolved unused 514-byte region, a 102-byte PChar
region and the compiler string-result temporary. Untouched config/info fields
retain native behavior. Loaded flags are a 42-byte view wholly inside SOUND's
Pad3E24 (indices 1..42 access native 3E24..3E4D); the existing word-counter view
over adjacent MAP definitions is reused, and its end equals the first wave
slot. No storage owner is duplicated. Wave state fits existing TileAnchorB,
and saved numeric volume reuses Pad633C and P6330's bit-storage view.

The isolated control measures 113/113 instructions, F1 1.00 and 344 bytes,
no raw occurrence. `.scratch/check2f5e.py` verifies all non-address bytes,
eighteen consistent operand identities and array boundaries, all eight imported
call identities, and the raw near call to the actual preceding 1850-byte
filename selector. Complete FillChar20 and StrPCopy28 controls agree raw;
the LongInt division's 46-byte entry agrees outside the CPU cell, and complete
activation40 agrees outside calls/three shared cells with WAVEMIX#4 verified.
Whole build succeeds and differs; all 58 focused checks and ruff pass. The
main image still has 225 of native 241 ordinal imports, no extras and the
same sixteen missing imports: this initializer has no recovered genuine caller
yet, so its new imports are not retained there. No runtime device execution,
linked or stored EXACT verdict is claimed.

## 2026-11-13: actor tile-effect cleanup 20:09EA

Native 20:0x09EA (351 bytes, same reference hash/profile) saves byte 0061,
disables it, scans coordinates 0..250 and restores the byte afterward. Tiles
outside Set1358, or with ground 10..58, qualify when owned by the actor. The
coordinate pair is passed by value to 15:280B through the existing Pointer
ABI view. If either effect grid is non-FF, records 47 through the captured
signed interpretation of HighMark17 are checked at forty-byte stride. Matching
records invoke ANIM 2DF2 and both grid cells become FF. The scan continues
after removal. Loop bounds, saved byte and coordinate overlay preserve frame
ten; no new exception-restoration path is introduced.

The Actor Byte prototype reproduces the BP+6 byte read and retf2, confirming
the earlier signature hint from native evidence. Canonical MAP grids, Slots,
HighMark17 and DATAVAL flag/set owners are reused. Word casts of the bounded
coordinate counters preserve native sixteen-bit key equality against the
canonical Word fields. Complete native 17:2DF2 (657 bytes) confirms the Word
record index/retf2; the previously inspected 15:280B uses the six-byte pair/flag
contract. No other unit is edited.

The isolated control measures 114/114 instructions, F1 1.00 and 351 bytes,
no raw occurrence. `.scratch/check09ea.py` verifies all non-address bytes,
nine consistent/distinct roots, exact set-helper32, both callee pop contracts,
and the complete actual animation657 provider outside its globals/child call.
The animation control uses a signature stub only for its 5841 child. Whole
build succeeds and differs; all 58 focused checks pass. Initialized data and
shared remaining providers still limit integration; no linked or stored EXACT
claim is made.

## 2026-11-13: bounded actor coordinate walk 21:207B

Native 21:0x207B (355 bytes, same reference hash/profile) starts at the actor's
70A2 coordinate, looks up a region and its linked record, and tries up to one
hundred random moves until a nonzero region's word +352 is at least 200.
Each move selects one of four axes/directions and clamps a zero-through-nineteen
step into 0..250 with the existing LongInt min/max helpers. Mixed Integer
coordinates and Word Random results retain native 32-bit arithmetic. The
Word attempt counter causes failure at 100 even if that final move qualifies;
only earlier success copies the coordinate back. Region lookup still runs
for zero regions; short circuit avoids dereferencing the returned record then.

Complete 13:2591 (108 bytes) traverses root 6F0C, compares a signed key at zero
to the Word argument, follows a far next pointer at +360 and returns AX:DX with
retf2. SCHLUSS still declares it as a procedure, so two native-result stores
capture the pointer without changing the other lane. The local read-only
minimum layout is 868 bytes, including known key/+352/+360 fields; no actual
allocation extent beyond that minimum or semantic name for +352 is asserted.
Existing coordinate storage and the GFX Word region result are reused.

The isolated control measures 129/129 instructions, F1 1.00 and 355 bytes,
no raw occurrence. `.scratch/check207b.py` checks all non-address bytes, the
single consistent coordinate root, thirteen repeated call bindings, full raw
min/max58 controls, frame fourteen and pointer-result stores. Scratch region
and linked-record providers establish signatures only. Whole build succeeds
and differs; all 58 focused checks pass. The shared linked-record getter is
still a stub in this checkout; no linked or stored EXACT claim is made.

## 2026-11-13: actor buffer cleanup 21:3A6C

Native 21:0x3A6C (358 bytes, same reference hash/profile) destroys the 70E6
then 70E2 cursor row for actors 2..8, then frees nineteen buffers in native
order. Reading allocator 388B confirms the exact corresponding allocations:
four fourteen-byte arrays, three twenty-eight-byte coordinate arrays, seven
seven-byte state arrays, a 364-byte cost block, three eighty-four-byte blocks
and the 533-byte table. The two cursor arrays are seven twelve-byte records.
Cleanup does not free the separately allocated 70EE rule table or nil globals;
those native choices are retained without assuming their wider lifetime.
All pointer cells reuse MAP's declarations/padding views, including 6512 in
Pad64F6; no extra owner is created.

Complete 6:0E42 (45 bytes, retf4) destroys the three cursor fields by calling
0C29 at offsets 0/4/8. Complete 0C29 (25 bytes) frees a 256-byte buffer through
the pointer field. GFX's current 0E42 declaration remains two Words and its
body is empty, so a narrow argument bridge passes each far record pointer.
Native FreeMem's valid-return wrapper confirms pointer/value plus Word size
and retf6. Allocator evidence establishes storage extents without interpreting
encoded DGROUP contents.

The isolated control measures 102/102 instructions, shape F1 1.00 and 358
bytes, no raw occurrence. Strict comparison finds four bytes of equivalent
ADD register encoding differences in the two ABI bridges (01C7 versus 03F8).
`.scratch/check3a6c.py` checks those alternatives and all remaining non-address
bytes, thirty-eight consistent pointer halves, pointer-family spacing, all
nineteen sizes/order, twenty-one static call bindings, destructor pop4 and the
26-byte FreeMem valid-return wrapper outside its near call operand. Whole
build succeeds and differs; all 58 focused checks pass. The shared cursor
destructor still needs its body; no complete byte match, linked or stored
EXACT verdict is claimed.

## 2026-11-13: alternate-region coordinate walk 21:21DE

Native 21:0x21DE (365 bytes, same reference hash/profile) saves the original
coordinate and region, looks up that region's record once, then tries at most
fifty random zero-through-fourteen steps in four directions, clamped to 0..250.
The condition preserves both repeated current-region calls and the original
record pointer: zero current region, equality with the saved region, or original
record word +352 below 200 continue the walk. The record is not refreshed
inside the loop. Reaching attempt fifty always fails; earlier success copies
the coordinate back through 70A2.

Native equality sign-extends the current sixteen-bit return but zero-extends
the saved Word before a 32-bit compare. The explicit SmallInt cast preserves
that distinction while keeping GFX's canonical Word return declaration; IDs
with bit fifteen set therefore differ from a naive Word equality. The same
read-only 868-byte minimum lookup view and AX:DX result bridge as 207B are
used without creating storage or changing SCHLUSS. Local order preserves
frame fourteen and the Word attempt count.

The isolated control measures 136/136 instructions, F1 1.00 and 365 bytes,
no raw occurrence. `.scratch/check21de.py` verifies all non-address bytes,
the consistent coordinate root, thirteen call bindings, three static region
calls but one original-record lookup, full raw min/max58 providers and the
unmasked signed conversion. Whole build succeeds and differs; all 58 focused
checks pass. Shared region/getter control stubs establish ABI only, and the
linked-record provider remains incomplete; no linked or stored EXACT claim.

## 2026-11-13: infobox buffer and bitmap release 7:2302

Native 7:0x2302 (374 bytes, same reference hash/profile) hides the form, frees
seven instance buffers at +181..+199 with exact sizes 255/306/2/2/8704/102/2560,
frees five shared buffers at 65E8..65F8 with sizes 520/387/72/120/286, then frees
nine bitmap references in order eight followed by zero through seven. A TForm
value receiver preserves the native four-byte Self ABI. A packed read-only
minimum view covers the seven pointer fields and bitmap slots +1BE..+1DE;
its 482-byte extent fits the native infobox instance. Shared pointers reuse
MAP.Pad65E8, and no instance or global allocation is added. There are no current
source callers requiring changes; future callers pass the form value.

Hide's complete native nineteen-byte body and System.FreeMem's valid-return
wrapper were already read. Complete System.TObject.Free at 33:20C4 (27 bytes)
tests the instance for nil and calls its virtual destructor at VMT -4, with
retf4, establishing the bitmap release operation without interpreting raw
DGROUP VMT data.

The isolated control measures 108/108 instructions, F1 1.00 and 374 bytes,
no raw occurrence. `.scratch/check2302.py` verifies every non-address byte,
ten consistent pointer halves/family spacing, all twenty-two call bindings,
all instance offsets/sizes and bitmap order, plus Hide19 and FreeMem26 outside
calls and complete raw TObject.Free27. Whole build succeeds and differs;
all 58 focused checks pass. Constructor/caller recovery still governs actual
runtime ownership setup; no linked or stored EXACT claim is made.

## 2026-11-13: low-terrain cleanup and half-cost total 20:0B49

Native 20:0x0B49 (389 bytes, same reference hash/profile) saves the byte at
DS:0072 to MAP.G7054, zeros the LongInt view of existing words 7050/7052, and
scans coordinates 0..250. Mid-layer tiles outside Set1358 with terrain minimum
at most one are cleared through SEG15:280B. Player-one ownership adds half
the signed LongInt cost from the existing sixteen-byte 736E table. The second
terrain call is preserved because the first clear may alter its result.
Matching animation slots 47..signed HighMark17 are removed before both effect
cells become FF; the loop continues after a match. The snapshot uses canonical
DataVal.Pair0070[2], without interpreting encoded DGROUP contents.

The existing coordinate value-pair ABI and recovered ANIM:2DF2 body are reused.
The isolated control measures 127/127 instructions, F1 1.00 and 389 bytes,
no raw occurrence. `.scratch/check0b49.py` verifies all non-address bytes,
twelve consistent roots, six call bindings, raw set-helper32/min58 controls,
terrain178 and animation657 outside addresses, signed division's 46-byte
valid-386 entry outside its CPU cell, and the coordinate helper's retf6 ABI.
Whole build succeeds and differs; all 58 focused checks pass. The coordinate
clear provider remains a stub and the animation child is ABI-only in this
control; no linked or stored EXACT claim is made.

## 2026-11-13: actor building choice 21:078A

Native 21:0x078A (413 bytes, same reference hash/profile) reads the actor's
signed mode byte through 70CE, clears the Boolean result, and dispatches modes
zero, ten, four-through-nine, and one-through-three. The first three arms keep
identical bounded retry loops, including their immediately set success flags;
the last chooses directly. All select index Random(count)+1 from the 41-byte
mode row, store the chosen building through 70DA, and return true. Other modes
return false. Local order preserves the native six-byte frame and near ret2.
The eleven-entry native case table establishes the groups and body order;
explicit label lists preserve Delphi's jump-table choice. The pointer at
70EA is a view of MAP.Pad70E2[8], and the 13-by-41-byte table matches the
previously read allocator's 533-byte allocation; no new storage is created.
The existing caller already supplies a Byte and consumes a Boolean.

The isolated control measures 147/147 instructions, F1 1.00 and 413 bytes,
no raw occurrence. `.scratch/check078a.py` verifies all non-address bytes,
three consistent roots, four identical Random bindings, all eleven rebased
case-table targets, Random's complete 29-byte entry and complete 54-byte
seed-update helper outside seed/literal addresses, and the raw multiplier.
Whole build succeeds and differs; all 58 focused checks pass. Random state
placement and genuine caller recovery still govern linked agreement; no linked
or stored EXACT claim is made.

## 2026-11-13: coastal coordinate search and animation seeding 20:074D

Native 20:0x074D (456 bytes, same reference hash/profile) searches at most
1001 random coordinates in 0..249 for ground two, third-layer sixteen and a
zero ground sample two cells away on any cardinal axis. A successful search
sets the outer counter to 1000 and performs 51 random one-cell steps, retaining
only ground-two/third-sixteen positions. If ANIM:4B93 finds no active slot,
Random(3) selects animation 43, 44 or 45. The final coordinate is always copied
to the caller and existing 7056/7058 cells, including the no-success case.
The byte at 0072 is saved to 7054; ABRECHNE:0B0B(1)'s LongInt result divided
by 100 becomes 7050/7052, followed by GFX:185D with constants 50/30/zero.

The four-byte output is an untyped var parameter with a local packed signed
coordinate view; no existing source callers need changes. Both grid readers'
complete 68-byte native bodies, animation query103, totals getter355 and
terrain modifier652 were read to establish signed parameters, result registers
and pop counts. The totals getter returns AX:DX despite its current procedure
declaration in ABRECHNE. A local ABI bridge saves and reloads AX:DX through
the existing total cells; changing that other unit is outside this lane.

The isolated control measures 165 versus 161 instructions, F1 0.98773 and
470 versus 456 bytes, no raw occurrence. `.scratch/check074d.py` proves that
the fourteen extra bytes are exactly that four-instruction save/reload bridge;
all other bytes agree outside six consistent roots and twenty call operands.
Repeated-call identities, signed grid-reader68/query103/division46 controls
and animation/totals/modifier pop6/2/14 are checked. Whole build succeeds and
differs; all 58 focused checks pass. Totals/modifier/animation creation still
have incomplete providers; no complete byte match or stored EXACT is claimed.

## 2026-11-13: construction buffer allocation and choice-table setup 21:388B

Native 21:0x388B (481 bytes, same reference hash/profile) allocates twenty
buffers: four seven-Word arrays, three seven-coordinate arrays, seven actor
byte arrays, a 364-byte actor table, three 84-byte cursor-record arrays, the
533-byte mode-choice table and the 91-byte rule table. All pointers reuse
existing MAP storage and local pointer views; sizes and allocation order are
preserved. Actors two through eight initialize E6 then E2 cursor rows. The
rule file is read before modes zero through ten collect building IDs zero
through 126 accepted by 03A6 with rule word +C zero. Each 41-byte row stores
its count in byte zero, followed by the accepted IDs. Native has no capacity
check, and this reconstruction adds none. Final 3558 call is retained.

Complete native GFX:0C82 (45 bytes) initializes pointer fields zero/four/eight
via 0AD2. Complete 0AD2 (32 bytes) allocates 256 bytes, stores the far pointer
and zeros byte zero. The existing scalar declaration requires a local far
record ABI bridge; its source provider remains outside this lane. GetMem's
valid-return twenty-byte entry establishes the Word-size/AX:DX result ABI.

The isolated control measures 152/152 instructions, F1 1.00 and 481 bytes,
no raw occurrence. `.scratch/check388b.py` verifies forty-one consistent root
operands, twenty allocation sizes/order, twenty-five call bindings, GetMem20
outside its heap-manager operand, complete rule-reader177 and predicate381
outside addresses, and the 0C82 pop4 contract. Four non-address bytes differ
in two equivalent ADD encodings in the ABI bridge; every other non-address
byte agrees. Whole build succeeds and differs; all 58 focused checks pass.
Cursor initialization and final setup still have incomplete providers; no
complete byte match or linked/stored EXACT claim is made.

## 2026-11-13: lowest-rate owned building selection 21:2ADE

Native 21:0x2ADE (483 bytes, same reference hash/profile) scans linked lists
rooted at 6F10 and 6F14, keeping the lowest qualifying rate below 100 for the
requested owner. The first layout has signed Weight at +10 and LongInt Value
at +12, compared against the LongInt limit at cost-table +4. Its rate uses
signed sixteen-bit multiplication by 100 and signed division by rule capacity
+6. The second layout has Percent byte +15 and LongInt Value +16; its cost
comparison divides their product by 100 and excludes rule mode +C equal to
one. Both use coordinate +3/+5 and next pointer +8. The output is updated only
for a new minimum; ties retain the earlier candidate. No new guards or list
termination policy are added.

Local packed views cover the twenty-two/twenty-six-byte minimum node fields,
sixteen-byte cost stride and twenty-byte rule stride. Roots are pointer views
of existing MAP Word pairs, without duplicate storage. The actor is a Byte;
the existing caller already supplies that width. A with statement preserves
the shared four-byte compiler temporary and native sixteen-byte frame.

The isolated control measures 160/160 instructions, F1 1.00 and 483 bytes,
no raw occurrence. `.scratch/check2ade.py` verifies all non-address bytes,
seven consistent roots, three call bindings, complete multiplication61 and
the valid-386 division46 entry outside the CPU cell. Signed IDIV, field offsets,
branch order and repeated ratio evaluation remain unmasked. Whole build
succeeds and differs; all 58 focused checks pass. Immediately preceding full
check reports the unchanged eight baseline failures and one skip in 133 tests.
No linked or stored EXACT claim is made.

## 2026-11-13: paid-event queue and fallback dispatch 20:1D5E

Native 20:0x1D5E (501 bytes, same reference hash/profile) takes a Byte actor,
signed kind byte, two coordinates and a Word delay, with near ret10. It charges
the negative LongInt amount at +222 of the 562-byte kind row through SEG15:01E7.
Actor one additionally records account item 106, refreshes that account and
creates an animation with the positive amount. Two Random(100) decisions
choose immediate message/rejection feedback or queueing. The first free one
of five ten-byte slots stores actor/owner/kind, the coordinate pair, delay and
used byte. A full queue sends message 28; a successful insertion dispatches
19D2 immediately. The loop increments the index even after setting Done.

The native cost/actor callee639, amount-animation207, account add57 and
account refresh25 bodies were read to establish argument order and widths.
The two shared scalar declarations require local ABI bridges; their parameter
bytes are preserved without editing other units. Existing TSlot5 is reused,
with its LongInt location as a view of the adjacent coordinate parameters.
The same-unit rejection helper's prototype is corrected to Byte actor,
ShortInt kind and coordinate Words so its later body can retain that ABI.

The isolated control measures 171/171 instructions, F1 1.00 and 501 bytes,
no raw occurrence. `.scratch/check1d5e.py` verifies every byte except four
consistent roots, ten call operands and four bytes of equivalent ADD encodings
in the two bridges. All callee pop counts, account-add57 raw bytes,
account-refresh25 outside its child call, and event-dispatch333 outside
addresses with all nine case-table targets are checked. Whole build succeeds
and differs; all 58 focused checks pass. Charging, amount animation, messages
and rejection still have incomplete providers; no complete byte match or
linked/stored EXACT claim is made.

## 2026-11-13: rejected-event feedback and actor rate adjustment 20:1B31

Native 20:0x1B31 (557 bytes, same reference hash/profile) subtracts fifty from
the actor's byte at 6F24 +2F +actor and passes the signed difference to the
LongInt maximum helper with zero before storing the low byte. Nine signed
kind cases send messages 1B/1D/3E/20/3F/40/1E/1F/41 for kinds zero through
eight. The native case table establishes body order zero, three, one, two,
four, five, six, seven, eight; checking that table corrected the initial
sequential-label draft before it was applied. Actor/owner, four zero words,
Y/X and a final zero form each message's twenty-byte argument list. The local
read/write view covers the existing +2F actor-byte range without new storage.
The Byte actor/ShortInt kind prototype was established with the preceding
queue dispatcher; all source callers use that contract.

The isolated control measures 219/219 instructions, F1 1.00 and 557 bytes,
no raw occurrence. `.scratch/check1b31.py` verifies all non-address bytes,
two consistent roots, ten call bindings, every rebased nine-entry case target,
all message IDs, the raw complete maximum58 provider and message retf20.
Whole build succeeds and differs; all 58 focused checks pass. The message
provider remains incomplete; no linked or stored EXACT claim is made.

## 2026-11-13: construction state save stream 21:3080

Native 21:0x3080 (620 bytes, same reference hash/profile) serializes twenty-four
fixed/dynamic byte spans and both cursor records per actor two through the
byte at 1479. The exact transfer sizes/order are retained: initial inline
16/16/16/8/8-byte spans start at 7062, followed by allocated coordinate/actor
buffers, the inline four-byte cell 70C2, remaining actor buffers, cursor
records E2/E6, choices533, rules91 and the complete 256-byte string at 70F2.
A local view crosses the existing G7060/G7070/Pad7080 storage without adding
an owner. Pointer dereferences distinguish allocated data from inline cells.
The four-byte argument is a var File, and native unchecked I/O is retained.

Complete GFX:0E6F60 and 0C4232 bodies were read: each cursor writes its three
256-byte buffers. The scalar shared declaration requires an explicit file
and record far-argument bridge. Complete System.BlockWrite's 97-byte entry
establishes the count, nil optional result pointer, DOS write and I/O-result
behavior; the controlled build is compiled only and performs no file I/O.

The isolated control measures 302/302 instructions, F1 1.00 and 620 bytes,
no raw occurrence. `.scratch/check3080.py` verifies all bytes except twenty-seven
consistent root operands, twenty-six calls and four bytes of equivalent ADD
encodings in the two cursor bridges. Fixed-view offsets, every transfer
size/order, BlockWrite97 outside its helper/I/O-cell addresses and cursor
retf8 are checked. Whole build succeeds and differs; all 58 focused checks
pass. Cursor serialization remains a shared stub; no complete byte match or
linked/stored EXACT claim is made.

## 2026-11-13: construction state load stream 21:32EC

Native 21:0x32EC (620 bytes, same reference hash/profile) is byte-identical to
3080 across its complete extent outside the twenty-six far-call operands.
The native fixup identities replace BlockWrite with System.BlockRead 33:0CB7
and cursor serialization with GFX:0EAB. This complete comparison establishes
the same buffer order/counts and actor bounds independently of any DGROUP
contents. The reconstruction retains var File, unchecked I/O, existing storage
views and the two file/record ABI bridges.

Complete GFX:0EAB60 and 0C6232 were read: each cursor reads its three existing
256-byte buffers without replacing their pointers. System.BlockRead's
seven-byte entry selects DOS read and shares the complete BlockWrite tail;
the 104-byte combined entry/control extent is checked outside its file-mode
helper call and I/O-result cell. The probe compiles only, with no file reads.

The isolated control measures 302/302 instructions, F1 1.00 and 620 bytes,
no raw occurrence. `.scratch/check3080.py 32ec` checks every byte except
twenty-seven consistent roots, twenty-six call operands and four equivalent
ADD encoding bytes in the two bridges, plus all transfer sizes/order, fixed
view offsets, full block-I/O control104 and cursor retf8. Whole build succeeds
and differs; all 58 focused checks pass. Shared cursor deserialization remains
incomplete; no complete byte match or linked/stored EXACT claim is made.

## 2026-11-13: infobox action dispatch 7:24D6

Native 7:0x24D6 (620 bytes, same reference hash/profile) dispatches nine signed
byte actions for the infobox. It forwards the selected pointer and actor one
to buy/sell helpers, adjusts the selected node's LongInt price through three
existing ladders or DATEN:1AE2, queues cost action nine while the existing
6536 gate is zero, redraws, closes, sets the existing object flag, or opens
the menu. The native case table fixes body order zero/one/two/four/three/five/
six/seven/eight. Cost action nine uses twice cost-table +8 when signed cost
+0 is at most ten, otherwise cost +0 divided by four. Coordinates, pending
field offset +1E0 and call order are retained.

Local views describe selected pointers +1B2/+1B6, kind +1A1, node kind/coords
and LongInts +12/+16, without changing the form or TObj7 layout. The class
lookup at 1341 is a view at +73 of the same DataVal span ending at Set1358
used by the recovered map-name helper, cross-checked against code rather
than encoded DGROUP contents. That span still requires rebinding when its
owner is regenerated. Eight unused native frame bytes remain explicit.
DATEN:1AE2's scalar procedure declaration hides its AX:DX return: the local
bridge preserves its native LongInt/Byte pushes and explicitly initializes
the compiler's shared with temporary at BP-C before restoring the node and
storing the result. MENU's pointer argument uses an equivalent local bridge.

Complete native DATEN buy192/sell241/increase420/queue112 bodies establish
pointer, byte, return-register and pop contracts. The menu655 entry/exit
establishes a far receiver and retf4; no menu-provider recovery is claimed.
The isolated control measures 202/202 instructions, F1 1.00 and 620 bytes,
no raw occurrence. `.scratch/check24d6.py` verifies all non-address bytes,
five consistent roots, twenty call bindings, all nine case-table targets,
three complete price-ladder providers, multiply61/division46 controls and
callee pop counts. Whole build succeeds and differs; all 58 focused checks
pass. Import audit remains 225/241, no extras and the same sixteen missing.
Shared action/UI providers remain incomplete; no linked/stored EXACT claim.

## 2026-11-13: tile-kind replacement and capacity recalculation 20:0026

Native 20:0x0026 (623 bytes, same reference hash/profile) removes animation
kinds 77..80 for tile kind 111, or kind 65 for tile kinds 122/121, scanning
slots 47 through signed HighMark17. It obtains the existing node pointer,
fills the requested footprint's middle layer, changes the node kind, and
recalculates capacity fields according to canonical Set1418/Set1438. For the
first set, node amount +C is the signed minimum of rule capacity +6 and region
LongInt +EE, then percent +15 becomes amount*100/capacity. The second set
zeros those fields. Both display rectangles are refreshed afterward.

The footprint counters and upper bounds are Bytes, including native truncation
and wrap behavior; no coordinate or zero-capacity guard is added. Existing
slot40 and set declarations are reused. Local packed views preserve node
coordinates +3/+5, amount +C, percent +15, rule stride20, shape stride16 and
the sixteen-byte frame. SEG15:169A's complete262-byte body establishes the
AX:DX pointer result despite its procedure declaration; a local register
bridge captures it without extra instructions. Region getter ABI was already
read, and complete DARSTELL610/UEBERMAP48 bodies establish rectangle arguments
and the final far receiver. No encoded DGROUP contents are interpreted.

The isolated control measures 219/219 instructions, F1 1.00 and 623 bytes,
no raw occurrence. `.scratch/check0026.py` verifies all non-address bytes,
eight consistent roots, twelve call bindings, set32/minimum58 raw controls,
animation657 outside addresses, multiply61/division46 and all getter/draw
pop counts. Whole build succeeds and differs; all 58 focused checks pass.
The preceding full133 run retains eight baseline failures and one skip.
Node/region lookup and display providers remain incomplete; no linked or
stored EXACT claim is made.

## 2026-11-13: actor construction defaults 21:3558

Native 21:0x3558 (630 bytes, same reference hash/profile) initializes actors
two through the captured byte at 1479. Three inline Word arrays and two inline
Byte arrays use lower bound one, explaining the save spans starting at
7062/7072/7082/7092/709A while indexed operands use 7060/7070/7080/7091/7099.
Dynamic seven-actor arrays use lower bound two and retain allocator-proven
strides four/two/one/twelve/fifty-two. Random coordinates are 25..224, one
Word is Random(7), another is one, and a third is seven or eight. Coordinates
and selected words are copied in native order; actor state bytes receive
9/2/0/FF, thirteen LongInts are zeroed, E6 then E2 cursor records reset, and
cell bytes four through eleven clear. The inline LongInt at 70C2 is zeroed
after the outer loop. No actor-count clamp or initialization of other cell
bytes is added.

Local packed/array views share existing MAP storage, with extents established
by 388B allocations and 3080/32EC stream sizes. Actor is Byte; the two inner
indices are ShortInt, preserving CBW and the native four-byte frame. The
already recovered typed cursor reset calls need no ABI bridge.

The isolated control measures 216/216 instructions, F1 1.00 and 630 bytes,
no raw occurrence. `.scratch/check3558.py` verifies all non-address bytes,
twenty-six consistent roots, six call bindings, all lower-bound offsets,
Random29 entry outside its seed-helper operand, complete reset45 outside
child calls and complete raw byte-reset17 controls. Whole build succeeds and
differs; all 58 focused checks pass. Genuine caller/provider integration still
limits whole-image agreement; no linked or stored EXACT claim is made.

## 2026-11-13: load-dialog setup and embedded-object VMTs 7:3B46

Native 7:0x3B46 (692 bytes, same reference hash/profile) creates a bitmap,
loads datwin2a.bmp from the existing graphics-directory span, initializes four
buttons and the selector, refreshes the map-name list, sizes/positions the
form and image, draws the bitmap and enabled controls, then shows and fronts
the dialog. The selector is 33 bytes, each button 278 bytes and the bitmap
reference four bytes. Naming these private fields replaces exactly the old
1149-byte tail; native instance size1533 and published-field offsets remain
unchanged. Representing the routine as the private address-named method
TLadenForm.Proc7_3B46 preserves the four-byte Self ABI and removes five redundant
LES loads from an ordinary-parameter control. No new application caller is
added, and the original method name remains unknown.

The five near VMT descriptors are reconstructed typed constants with normal
relocated procedure addresses, not native address literals. Their eight-byte
headers and all seven method slots were resolved from expanded logical
DGROUP, then cross-checked against constructor operands and embedded extents.
All thirty-five compiled far method identities are verified through the same
invocation's detailed map and public NE fixup records. System:0468 reads the
hidden VMT word, stores it at Self+9 and uses its size on allocation; the full
74-byte helper was read. Selector constructor135 and the previously read
button constructor143 establish hidden VMT, string/reference and Self slots.
Existing graphics-directory, output-reference, caption-table and loaded-flag
storage is reused. No encoded segment-34 offset supplies a data conclusion.

The isolated control measures 269/269 instructions, F1 0.988848 and 692 bytes,
no raw occurrence. `.scratch/check3b46.py` verifies all bytes except sixteen
consistent roots, five descriptor operands, twenty-four direct-call operands
and three CS-to-DS caption pushes. All six indirect-call instructions remain
unmasked. The three empty captions have the same zero-length content in a
single typed data byte, but native places that byte in code; the scalar shared
constructor declaration requires the explicit bridge, leaving this concrete
three-byte gap. String-copy26/concat44 raw controls and full setter34,
refresh19/show19/front22 controls outside call operands pass.

Qualified private procedure names now retain their complete symbol in the
existing metadata generator. An assert-based check proves all1304 previous
rows unchanged by that parser extension and only 7:3B46 changes after recovery.
Whole build succeeds and differs; all58 focused checks, metadata freshness
and lint pass. Import audit remains225/241, no extras and the same sixteen
missing. Constructor/action providers remain incomplete; no linked or stored
EXACT claim, data verdict or runtime UI execution is claimed.

## 2026-11-13: footprint ownership transfer 20:03CA

Native 20:0x03CA (695 bytes, same reference hash/profile) updates ownership
across a footprint and refreshes both displays. Tile31 uses the kind at +7
of the matching linked node; other non-FF tiles repeatedly read the middle
layer's kind. FF performs no update. Both branches retain Byte loop indices,
truncated bounds and the native absence of a nil-node or bounds guard.

The G04 Location/Actor hint reproduces the body-level four-byte coordinate
pair and low actor byte. A scoped scan found no statically resolved direct
caller, so the existing three-Word public signature is retained rather than
claiming a reproduced LongInt grouping. Local aliases give the low/high
coordinate words at BP+8/+A and actor byte at BP+6, without extra storage.
Complete native SEG15:1995 (209 bytes) returns its linked-node pointer in
AX:DX with retf4 despite the shared procedure declaration. A typed function
view of its relocated address preserves the compiler's with-temporary scope:
frame8, special-branch bounds at BP-7/-8, normal bounds at BP-3/-4. This avoids
inventing a local result slot or changing another unit's declaration.

The isolated control measures 246/246 instructions, F1 0.995935 and 694
versus native695 bytes, no raw occurrence. `.scratch/check03ca.py` verifies
all other non-address bytes, four consistent roots, every branch target,
four display call bindings/pop counts and the getter pointer's NE relocation
and pop4. The concrete gap is a four-byte indirect getter call replacing the
native five-byte direct call, one rebased outer jump, and a four-byte pointer
literal in data. A proper shared getter result declaration can remove that
bridge later. Whole build and all58 focused checks pass; full133 retains the
same eight baseline failures and one skip. Getter/display providers remain
incomplete; no complete byte match or linked/stored EXACT claim is made.

## 2026-11-13: bounded route extension and direction queues 21:1B0A

Native 21:0x1B0A (739 bytes, same reference hash/profile) snapshots actor
coordinate70AA and direction70AE, attempts a five-cell step, and delegates
the bounded segment to SEG15:2396. On success, the returned coordinate is
copied fieldwise and stored through70A2. Flag70D6 selects queue behavior:
nonzero appends the old opposite direction and new forward direction, plus
adjacent directions at flat old/new positions; zero appends forward and only
adds adjacent directions for a flat destination at least two cells away on
either axis. All appends use E6 and preserve native ignored return values.

Native2396's 744-byte body establishes two coordinate values, a far output
reference, low actor byte, Boolean AL result and retf14. Its stack accesses
and final two Word output stores were checked. Local bridges retain that
contract and both native Byte-in-word direction pushes across shared scalar
declarations. Modulo-four arithmetic stays signed sixteen-bit. Flatness is
written Max=Min so Delphi's right-first equality evaluation emits the native
Min-then-Max call order. Complete absolute-distance43 confirms signed LongInt
promotion of the coordinate fields. Local order preserves frame16/result
spills; allocation-backed queue/coordinate views retain lower bound two.

The isolated control measures 290/290 instructions, F1 1.00 and 739 bytes,
no raw occurrence. `.scratch/check1b0a.py` verifies all non-address bytes
except four equivalent ADD encoding bytes in two bridges, five consistent
roots, nineteen call bindings and all branch/arithmetic/stack instructions.
Append113, min/max samples178, raw min/max58, buffer-append and absolute-
distance43 controls pass. Whole build succeeds and differs; all58 focused
checks pass. The existing advance provider is225 versus native201 bytes;
segment construction remains a shared stub. No complete call-closure match
or linked/stored EXACT claim is made.

## 2026-11-13: native static link for nested choice predicate 21:0927

The earlier112-byte reconstruction of native21:0x0927 (96 bytes, same reference
hash/profile) explicitly materialized an SS:ParentFrame pointer. Reading the
enclosing0987 call sites confirms a compiler static-link word immediately
before the near call. The helper now lives inside that enclosing procedure
and captures its Byte actor directly. Extra/Limit remain LongInts, Choice
remains ShortInt, and ret12 includes the implicit link. The existing binding
row names the sole nested definition; no duplicate standalone helper is
emitted. The parent remains an empty context stub in this commit so this
change measures only the helper.

The actor-cost view now covers the allocator-proven seven rows of thirteen
LongInts (364 bytes). Behavior is unchanged: select Choice only when recorded
cost plus Extra is at most Limit, otherwise return false. Both actor accesses
now use the native SS:[parentBP+4] sequence without constructing a far pointer.

The isolated nested control measures33/33 instructions, F1 1.00 and96 bytes,
no raw occurrence. Strict comparison verifies all non-address bytes and both
consistent roots6512/70CE, including frame2, signed indexing/comparison and
ret12. This supersedes the prior sixteen-byte gap. Whole build succeeds and
differs; all58 focused checks and managed binding refresh pass. No application
caller was added; linked/stored EXACT is not claimed.

## 2026-11-13: ordered regional choice selector 21:0987

Native21:0x0987 (815 bytes, reference/profile as above) snapshots actor70A2,
looks up its region, returns false for region zero, and chooses mode zero
when flag70D2 is set. Otherwise eleven nested predicate calls select the first
eligible mode. The priority is0,1,2,3,4,4,5,6,7,9,8; the first mode4 test uses
Byte3 plus Random20 and fixed limit51, while the second uses LongDA plus
Random40. Remaining randomized limits preserve Long22*3 div5. Exhaustion sets
mode10 and still returns true. No nil check or changed random call order is
introduced. The region view only describes observed fields through EE; it
allocates no storage. Native getter13:2591's complete108-byte body establishes
Word key, AX:DX result and pop2; the local bridge retains the shared declaration.

The isolated parent measures289/289 instructions, F1 1.00 and815 bytes, no raw
occurrence. `.scratch/check0987.py` checks every non-address byte, three distinct
roots, 41 callee bindings, all eleven static links, and the nested96-byte body
outside its two roots. Multiply61, division46 and Random29 controls pass outside
addresses; the region/getter controls prove ABI only. The last two tests use
nested negative conditions to retain native short exits. Whole build succeeds
and differs; all58 focused checks pass. No linked/stored EXACT is claimed.

## 2026-11-13: infobox image and buffer setup 7:1F69

Native7:0x1F69 (921 bytes, same reference/profile) creates nine TBitmaps in
order8,0..7, then loads Infobox, IBButton, IBButpre, IBBlnk, IBBlnkpr, IBBrts,
IBBrtspr, IBButton and IBButpre BMPs from directory4F98. All nine complete
short-string literals are checked in native code storage. Constructor28:535A's
complete91-byte body confirms hidden construction flag, class VMT, AX:DX
instance and pop6. Twelve GetMem sizes and destinations agree with the
recovered2302 destructor: globals520/387/72/120/286 and instance buffers
255/306/2/2/8704/102/2560. The local instance view adds no storage. Setup calls
0E13 and17F3, sets Height0 and flag1E6 zero, then shows the form. The unresolved
0E13 provider is retained with a far receiver bridge; Show reuses the receiver
already in ES:DI after the final field store.

The isolated control measures319/319 instructions, F1 1.00 and921 bytes, no raw
occurrence. `.scratch/check1f69.py` verifies all non-address bytes, eleven
consistent data roots, nine constructor VMT words, 43 callee identities and
all nine unmasked virtual loads at slot30. Copy26/concat44 controls are raw;
constructor, allocation, setup and VCL providers have their pop counts checked.
Whole build succeeds and differs; all58 focused checks pass. Setup0E13 remains
incomplete, and no linked/stored EXACT or executed UI behavior is claimed.

## 2026-11-13: event request validation 20:1F65 and its native caller

Native20:0x1F65 (970 bytes, same reference/profile) validates coordinates,
rejects actor-owned tiles, and checks actor1's signed LongInt cash against the
562-byte cost row's Long222. Nine cases preserve native dispatch order0,3,1,2,
4..8, terrain/owner reads and delays120/10/90. Case0 scans six allowed Words,
sets I=5 on a match, increments I, and retains the native final I=5 check.
This surprising sequence is preserved. Case5 reads rule WordA, while case3
uses MapTileC at550C; neither is substituted with a similarly named grid.

A full relocation-chain scan finds caller5:3DA9, missed by the ordinary
resolver's call-headed-chain shortcut. Its preceding pushes are literal1,
AL from65BA, Word605C, Word605A. Together with the callee's low-byte actor,
signed Kind extension and ret8, they reproduce Byte actor, ShortInt kind and
two Integer coordinates. The public signature now records that contract.
Own callee bodies cash15:0191 (84), coordinate6:154C (134) and message6:232D
(43) were read; the latter uses a Word message key and ret2.

The isolated control measures341/341 instructions, F1 1.00 and970 bytes,
no raw occurrence. `.scratch/check1f65.py` verifies every non-address byte,
seven distinct roots, all36 callees and nine rebased dispatch entries.
Coordinate134, bounds25 with raw47 child, and complete set32 controls pass.
Cash, queue and message providers remain ABI controls. Whole build succeeds
and differs; all58 focused checks pass. No linked/stored EXACT is claimed.

## 2026-11-13: two-stage terrain adjustment 21:173B and DGROUP A2

Native21:0x173B (975 bytes, same reference/profile) first samples minimum and
maximum terrain over the building footprint plus its boundary. An eligible
average becomes the actor's target height and moves state7080 from0 to1.
The second stage scans randomized row/column permutations with signed
(remainder+17) steps, stops at foreign ownership or the first mismatched cell,
and invokes MAP22:2C83 to adjust that cell toward Min(10,target). Completion
or nonzero return resets state; an accepted adjustment returns false for
continued work. Native unspecified result for other states is preserved.
The sole source of the sampled seed remains its existing DataVal view.

The native237-byte MAP22:2C83 body establishes two Integer coordinates,
Integer target, Byte actor, far output cost and Word result with pop12.
It is not GFX6:2C83. Fixed inline arrays use the proven existing allocation
and preserve target/owner offsets17/25 relative to the state indexing base.

The isolated control measures360/360 instructions, F1 1.00 and975 bytes,
no raw occurrence. `.scratch/check173b.py` checks every non-address byte,
ten distinct roots, all seven callee bindings, frame34 and signed loop
arithmetic. Min/max58 controls are raw; Random29 and adjustment pop12 pass.
The average is written High+Low to retain Delphi's native evaluation order.
Whole build succeeds and differs; all58 focused checks pass.

Concrete external data gap: expanded logical DGROUP A2 is20 (1400 as a Word),
whereas the current generated DataVal.Pair00A2[0] is6. No conclusion uses the
encoded segment's offset. The probe supplies logical20 only to check this
routine's code; production keeps the named data owner until G04's loader/data
repair. This data mismatch can affect runtime minimum sampling. No complete
behavioral image, linked/stored EXACT or executed runtime behavior is claimed.

## 2026-11-13: compass bitmap and widget setup 7:2C04

Native7:0x2C04 (1203 bytes, same reference/profile) creates nine bitmaps,
loads the exact komp/kompsu/kompsupr/kompos/kompospr/kompno/kompnopr/kompwe/
kompwepr BMP names, constructs four mode widgets and the mouse widget,
draws the background/modes, sizes and positions the image/form, then shows
with height zero. Naming the nine existing pointer fields replaces exactly
36 opaque bytes; the private method preserves the native hidden receiver.
Form instance size, published fields and existing callback offsets remain
checked. Native24:0559's complete125-byte body confirms its two far bitmap
references, copied caption, six Word values, near VMT, receiver and pop30.

Four32-byte VMT constants have size280 and six far methods; the mouse's
36-byte descriptor has size278 and seven methods. All headers and31 method
identities are checked against expanded logical DGROUP18FA..197A, native
constructor size/use evidence and same-invocation map plus NE relocations.
These are normal compiler-relocated addresses, not copied native pointers.

The isolated control measures464/464 instructions, F1 0.989224 and1203 bytes,
no raw occurrence. `.scratch/check2c04.py` verifies all non-address bytes
except five equivalent empty-caption CS-to-DS pushes, nine complete filename
literals, fourteen consistent roots, 44 direct bindings and all13 unmasked
indirect calls. String-copy/concat and VCL setter/show controls pass, as do
constructor/canvas pop contracts. Whole build succeeds and differs; all58
focused checks pass. Shared widget providers remain incomplete; no linked
or stored EXACT and no executed UI behavior is claimed.

## 2026-11-13: infobox formatter and column layout 7:014B

Native7:0x014B is the full2114-byte body ending098D, not just the case section
ending0765. Seventeen case slots select building/terrain/owner names, money,
capacity ratios, region values and other existing record fields. The final
three optional columns use18-byte rows, six-byte color triples and512-byte
string pairs, then advance the accumulated height and maximum width. These
views exactly cover the306/102/8704 allocations already established by setup
and cleanup. Naming the existing object pointers and observed node fields
preserves the object layout and adds no storage. The category text slot at
pair9,0 is updated through the same lookup as native; absent cases remain empty.

Complete native string formatters6:11A0 (570) and13DA (62) return through a
hidden string reference while popping only their LongInt input. Native
category2:2493 (186) returns its low-byte result with pop2. Their shared public
procedure declarations omit these results, so three compiler-relocated typed
pointer constants provide four string calls and one category call locally.
This preserves natural temporary lifetimes, including the branch's with-temp
at BP-104 and string temporary at BP-204, without changing other units.

The isolated control measures757/757 instructions, F1 0.993395 and2109 versus
native2114 bytes, no raw occurrence. `.scratch/check014b.py` verifies all other
non-address bytes, all branch destinations, seven roots, four complete string
literals (including the native underscore/asterisk suffix), seventeen dispatch
entries and66 provider bindings. The concrete code gap is five four-byte
indirect calls replacing five-byte direct calls, with rebased branches; the
three pointer literals add12 data bytes. Raw string/min controls, arithmetic
controls and drawing/formatter pop contracts pass. Whole build succeeds and
differs; full133 retains the same eight baseline failures and one skip.
Shared providers/data remain incomplete; no linked/stored EXACT is claimed.

## 2026-11-13: event countdown and terrain phases 20:117E

Native20:0x117E (2114 bytes, same reference/profile) advances the five ten-byte
event slots and three eight-byte terrain phase slots. Scoped packed views use
the existing705A/705E storage; used bytes, unsigned countdowns, signed event
kinds, coordinates and owner/actor bytes retain their widths. Kind3 precedes
kinds1/2 in the event dispatch. All effect/message thresholds, ten separately
encoded projectile calls and tile swaps remain in native order. Delay zero
clears Used; otherwise it decrements after dispatch, including native forced
countdown changes. The linked-node getter's AX:DX bridge preserves the native
pointer local and nested with-temporary without changing its shared API.

The isolated control measures725/725 instructions, F1 1.00 and2114 bytes,
no raw occurrence. `.scratch/check117e.py` verifies every non-address byte,
six consistent roots, all42 callee identities and eight rebased case entries.
A nested case preserves the two distinct tile111/112 equality comparisons;
a set expression incorrectly compressed these into a range in the first
probe. Frame14, reused with-temp at BP-A, node with-temp BP-E and all slot
writes agree. Min/max58 controls are raw and all provider stack contracts
pass. Whole build succeeds and differs; all58 focused checks pass. Shared
provider completion and runtime execution are separate; no linked/stored
EXACT is claimed.

## 2026-11-13: infobox data/text reader 7:0E13 and lane completion audit

Native7:0x0E13 (2528 bytes, same reference/profile) reads Infobox.dat from
4DE2 and Infobox.txt from4E74. It preserves the file grammar: fifteen rows
of seventeen flags; seventeen nine-Word layout rows parsed from five-character
fields; width/height values; three alignment values per row; eight layout
records; nine entry records; two flag matrices; paired strings, labels and
category names. The five-character alignment comparisons are exactly 'cente'
and ' left'. Read, Readln and Delete widths remain distinct. Every guarded
unexpected EOF retains native Halt(0); I/O checking stays disabled locally.
Packed views describe existing allocation extents and add no storage.

The isolated control measures906/906 instructions, F1 1.00 and2528 bytes,
no raw occurrence. `.scratch/check0e13.py` verifies every non-address byte,
seven consistent roots, four complete literals and140 call sites resolving
to sixteen distinct runtime providers. All loop limits, field widths and
1038-byte stack frame agree, including nine ShortInt locals, TextFile and
string buffers, reserved Word and numeric temporary. Raw copy26, concat44,
assignment45 and comparison43 controls pass. Complete Delete111 agrees
outside its four checked near calls; buffered read continuation/pop contracts
are checked. No input files or UI were executed.

Whole build succeeds and differs. Final full133 has the same eight recorded
baseline failures and one skip; lint, metadata freshness and documentation
checks pass. Imports remain225 versus native241, no extras and the same
sixteen missing ordinals. No linked/stored EXACT is claimed.

The final lane inventory has132 native identities:129 generic generator
candidates, two intentionally empty callbacks, and one already implemented
object helper not recognized by the generic Proc-name binder. Five empty
Proc7 callback aliases map to nonempty canonical published methods, so they
are not additional unrecovered native functions. The remaining Far* helpers
refer to foreign/shared providers, not independent lane bodies.

Empty SOUND20:3145 is seven raw bytes and20:314C has six disk bytes plus one
zero-filled byte: native file length12626 and minimum allocation12627 prove
the tail. A fresh two-procedure empty-body control emits their seven-byte
sequence twice unchanged. Their natural empty Pascal bodies are therefore
intentional. Existing TObj7.SetFlag (7:1E83) is also present in final main:
all41 bytes agree outside its sole call operand, whose callee pops12. Its
missing managed binding is a concrete accounting gap, not an empty procedure.
The external logical DGROUP A2 seed mismatch recorded above remains open
for the loader/data owner; full byte identity and provider closure remain
unfinished project work.
