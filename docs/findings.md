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

## 2026-11-12: data-window button callback

**Reproduced candidate:** `THauptschirm.ButtonImageClick`, native `4:0x1946`
(12 bytes), now calls `DATEN.Proc2_2C20`. Reference SHA-256:
`dfdfe07f7cc34cc1717c1a1419f2ab773a13d074e8bbcb0d33659c3e6575dd07`.
The original atype-2 fixup at `4:0x194c` selects segment 3 (one-based),
and the encoded offset is `0x2c20`; this establishes the DATEN destination
independently of its name. The existing free wrapper at the same identity
already calls it. Changed the generator, regenerated DATWIN and refreshed
managed source metadata. Delphi profile/switches are unchanged (`./build.sh`).

`uv run --frozen python tools/regen_build_compare.py` rebuilt successfully.
Published-method lookup in the rebuilt image located the complete 12-byte
callback: 8/12 raw bytes agree, with all four differences in the far-call
operand (`9a ffff 0000` before relocation). Its rebuilt internal fixup selects
segment 1, offset 15803. This is not raw EXACT or a stored RELOC verdict.
`uv run --frozen python -m unittest discover -s tools -p test_recovered_forms.py`
passes. Local receipts: `.scratch/button-measure.json`, `.scratch/button-build.log`.
Next action: verify linked callee bytes and placement once the unit layout is recovered.

**Tool limitation:** `kuna decompile original/holiday.exe 0x41946 --addr
--max-fn-seconds 10` exits 1: “not in recognized object file format: Unknown
MS-DOS file”. No Kuna decompilation claim is made; native review uses the
project NE loader and 16-bit disassembly.

## 2026-11-12: animation sort-entry writer

**Reproduced candidate:** `ANIM.Proc17_3083`, native `17:0x3083`,
complete extent 55 bytes, reference SHA-256
`dfdfe07f7cc34cc1717c1a1419f2ab773a13d074e8bbcb0d33659c3e6575dd07`.
The near procedure takes one Word (`[bp+4]`, `ret 2`), writes that word to
the six-byte sort entry selected by `SortCount17` (`0x6ffe`), and copies
the word at `0x703c` to entry offset 4. The existing `SortSlots17` pointer
(`0x7000`) and `Pad7004[$38]` backing span cover those operands without
new storage. No meaning beyond the existing Key field name is asserted.

Changed `tools/gen_tree.py` and regenerated ANIM. Probe command:
`uv run --frozen python tools/byte_match.py --target 17:0x3083
--source .scratch/sortentry.pas --tag g03-sortentry-near --call Run
--dcc-args='-$S-'`. Complete emitted candidate: 55 bytes, 22/22
instructions agree in shape, F1 1.00, raw common prefix 7/55, zero raw
exact occurrences. Absolute addresses are wildcarded by this probe; its
perfect shape is not a raw verdict. An exported-candidate control emitted
`retf 2` instead of the required `ret 2`; making the candidate private
and calling it through a probe wrapper restores the native near return.

`uv run --frozen python tools/regen_build_compare.py` builds successfully;
recovered-form suite passes 18 tests. The production caller `Proc17_30BA`
is still an empty stub, so production retention of this private writer is
unverified. No synthetic startup root was added. Receipts:
`.scratch/3083-near-probe.log`, `.scratch/3083-build.log`. Next: recover
30BA's sort-key calculation and its native call to this private writer.

## 2026-11-12: bounded animation slot initialization

**Reproduced candidate:** `ANIM.Proc17_0153`, native `17:0x0153`,
207 bytes, reference SHA-256
`dfdfe07f7cc34cc1717c1a1419f2ab773a13d074e8bbcb0d33659c3e6575dd07`.
Native scans the 40-byte Slots entries $24 through $2E, initializes the
first entry whose byte $17 is zero, and forces the loop to its upper bound.
Two paired loads at `[bp+$a/c]` and `[bp+6/8]` feed double-word stores at
entry offsets 0 and $1A; declaration now takes two LongInts, preserving
eight argument bytes. There are no current Pascal callers to update.
The local packed view is 40 bytes and shares existing Slots storage.
The names Position and Value describe store locations, not established
animation semantics.

`uv run --frozen python tools/byte_match.py --target 17:0x0153
--source .scratch/0153.pas --tag g03-0153 --call 'Proc17_0153(0,0)'
--dcc-args='-$S-'`: 207-byte candidate, all 60 instruction shapes agree,
F1 1.00, raw prefix 20/207, zero raw exact occurrences. The probe masks
absolute operands, so there is no raw EXACT or stored RELOC claim.
Build: `uv run --frozen python tools/regen_build_compare.py`; source
regression suite: 19 recovered-form tests pass. Local receipts:
`.scratch/0153-probe.log`, `.scratch/0153-build.log`. Next action: recover
the native caller in 0324 and verify production retention and Slots placement.

## 2026-11-12: animation dispatch wrapper

**Reproduced candidate:** `ANIM.Proc17_2C04`, native `17:0x2C04`,
55 bytes, same reference SHA-256 as the animation records above. Native
loads one LongInt argument from `[bp+$c/e]` into consecutive words
$7040/$7042, forwards the other three Words, then returns whether $7040
is $FFFF. The original atype-2 chain rooted at `17:0x03b7` targets
segment 18 (one-based); walking `chained_head_call_sites` includes
call site $2C1E, whose encoded offset is $0324. Thus the callee is
`ANIM.Proc17_0324`, not merely an offset-based guess. No Pascal callers
currently use the old five-Word procedure declaration.

`uv run --frozen python tools/byte_match.py --target 17:0x2c04
--source .scratch/2c04.pas --tag g03-2c04-branch
--call 'if Proc17_2C04(0,0,0,0) then;' --dcc-args='-$S-'`:
55 bytes, 17/17 instruction shapes, F1 1.00, raw prefix 11/55. A direct
Boolean-expression control scored 13/17 shapes, F1 0.82; explicit True/False
branches reproduce the native result stores. A stricter positional audit
finds 45/55 raw bytes equal and no differences outside absolute DS
operands and the four-byte far-call operand. The corresponding stricter
audits for 3083 and 0153 find respectively 45/55 and 187/207 raw bytes
equal, with no differences outside absolute DS displacements. These are
isolated probe comparisons, not managed byte verdicts or global identity proofs.

The locked full build succeeds and 20 recovered-form tests pass. Receipts:
`.scratch/2c04-branch-probe.log`, `.scratch/2c04-operands.json`,
`.scratch/2c04-build.log`. Next: recover 0324 before relying on runtime behavior.

## 2026-11-12: guarded form show

**Reproduced candidate:** `DATWIN.Proc4_0480`, native `4:0x0480`,
30 bytes, reference SHA-256
`dfdfe07f7cc34cc1717c1a1419f2ab773a13d074e8bbcb0d33659c3e6575dd07`.
Reads the existing MAP.P6612 receiver's byte $180 and shows the form
when zero. The native fixup chain resolves the call at $0495 to
`30:0x56E1`. Reviewed the entire 29-byte helper: it sets visibility
then brings the receiver forward and returns with four-byte cleanup.

Rejecting control: `TControl.Show` gives the same wrapper shape but its
compiled callee differs from the native helper. `TForm.Show` instead
reproduces all 29 callee bytes apart from its two four-byte far-call
operands. Thus callee identity was checked independently of wrapper shape.
`uv run --frozen python tools/byte_match.py --target 4:0x0480
--source .scratch/0480.pas --tag g03-0480-form --call 'Candidate(nil)'
--dcc-args='-$S-'`: all 11 wrapper instruction shapes agree. Positional
audit: 22/30 raw bytes agree, with differences restricted to the two DS
addresses and far-call operand. Receipts: `.scratch/0480-identity.json`,
`.scratch/0480-form-probe.log`, `.scratch/0480-form-build.log`.
Locked full build succeeds; 21 recovered-form tests pass. No raw EXACT
or stored RELOC verdict claimed. Next: verify production retention and
receiver placement.

## 2026-11-12: application minimize forwarder

**Reproduced candidate:** `DATWIN.Proc4_049E`, native `4:0x049E`,
18 bytes, reference SHA-256
`dfdfe07f7cc34cc1717c1a1419f2ab773a13d074e8bbcb0d33659c3e6575dd07`.
The native helper resolves through the NE chain to `30:0x6922`. Read
its complete 90-byte body, including its conditional event dispatch and
four-byte cleanup. A probe calling `Application.Minimize` emits a callee
whose entire 90 bytes agree apart from four direct far-call operands.
The wrapper reads the Application receiver and ignores its own arguments.

`uv run --frozen python tools/byte_match.py --target 4:0x049e
--source .scratch/049e.pas --tag g03-049e --call 'Candidate(0,0)'
--dcc-args='-$S-'`: 8/8 instruction shapes, F1 1.00, raw prefix 5/18.
Stricter positional audit: 12/18 raw bytes equal, only DS displacement
and far-call operand differ. Fresh locked build succeeds and 22
recovered-form tests pass. Receipts: `.scratch/049e-identity.json`,
`.scratch/049e-probe.log`, `.scratch/049e-build.log`. No stored verdict
claimed. Next: verify production wrapper retention and Application placement.

## 2026-11-12: end-form hide releases

**Reproduced candidate:** `TEndeform.FormHide`, native `4:0x3D05`,
34 bytes, reference SHA-256
`dfdfe07f7cc34cc1717c1a1419f2ab773a13d074e8bbcb0d33659c3e6575dd07`.
The two receiver loads at $6616/$661A are views into MAP.Pad6616,
not new allocations. Both native calls resolve to `33:0x20C4`; its
entire 27-byte nil-safe destructor wrapper is raw-identical to the
probe's linked `TObject.Free`. The final call resolves to DATEN
`2:0x29CC`; its reviewed body takes no arguments, walks the form
references, and returns far without argument cleanup. It remains a
separately unrecovered callee.

`uv run --frozen python tools/byte_match.py --target 4:0x3d05
--source .scratch/3d05.pas --tag g03-3d05
--call 'TProbe(nil).Candidate(nil)' --dcc-args='-$S-'`: all 13 wrapper
instruction shapes agree, F1 1.00, raw prefix 5/34. Positional audit
finds 18/34 raw bytes equal; differences are confined to two DS
displacements and three far-call operands. The local pointer type
adds no frame or storage and preserves the release order.

Fresh locked full build and 23 recovered-form tests pass. Receipts:
`.scratch/3d05-identity.json`, `.scratch/3d05-probe.log`,
`.scratch/3d05-build.log`. No stored raw or relocation verdict claimed.
Next: recover DATEN.Proc2_29CC and verify complete runtime hide behavior.

## 2026-11-12: animation release sequence

**Reproduced candidate:** `ANIM.Proc17_88BB`, native `17:0x88BB`,
149 bytes, reference SHA-256
`dfdfe07f7cc34cc1717c1a1419f2ab773a13d074e8bbcb0d33659c3e6575dd07`.
Nine FreeMem calls preserve native pointer order and sizes: $FA28,
$3AB2, $1D60, $F619, $F619, $194, $BA0, $258C, $300. The allocator
at 868C independently stores the corresponding pointer results in the
same cells. The four-byte view of MAP.Pad717E follows Table in its
canonical backing sequence and represents native $6FDE; no extra
allocation is introduced. Other pointers use existing MAP declarations.

All nine native release calls resolve to `33:0x019C`. Read its register
arguments, six-byte far cleanup, and error tail at $01B6..$01BB. The
compiled FreeMem helper matches all 32 bytes raw, including that tail.
`uv run --frozen python tools/byte_match.py --target 17:0x88bb
--source .scratch/88bb.pas --tag g03-88bb --call Proc17_88BB
--dcc-args='-$S-'`: 40/40 instruction shapes, F1 1.00, raw prefix
5/149. Positional audit: 77/149 raw bytes agree, with differences only
in DS displacements and far-call operands. Receipts:
`.scratch/88bb-identity.json`, `.scratch/88bb-probe.log`, `.scratch/88bb-build.log`.
Locked full build and 24 recovered-form tests pass. No stored verdict claimed.
Next: finish and measure the paired initializer at 868C.

## 2026-11-12: full-suite baseline control

`make check` after the first seven recovered procedures runs 137 tests:
8 failures and 1 skip. Seven native failures are reproduced by a fresh
build of clean revision `af155c0` in ignored `.scratch/baseline`, using
the same local reference and frozen environment. They concern build-menu
keyboard, key/hide argument bytes, flag-refresh matching, and volume/activation
matching. The eighth is the expected status-freshness failure while
STATUS.md/status.json are deliberately reserved for coordinator integration.
Ruff passes. This local run therefore reproduces more baseline native
failures than the handoff's one-failure expectation; none of those seven
is attributed to these procedure changes. Local receipts:
`.scratch/g03-check.log`, `.scratch/baseline-build.log`,
`.scratch/baseline-native-tests.log`. Clean baseline rebuilt SHA-256:
`cdfdd0cb22f03bb835b77e5a1dfdcd35307adf609f5726638c3b9d922905cd31`.

## 2026-11-12: animation allocation and initialization

**Reproduced candidate:** `ANIM.Proc17_868C`, native `17:0x868C`,
559 bytes, reference SHA-256
`dfdfe07f7cc34cc1717c1a1419f2ab773a13d074e8bbcb0d33659c3e6575dd07`.
Preserves the nine allocation sizes/cells paired with 88BB, the two
251-by-251 map fills, slot-field initialization for entries 1..1600,
reserved kinds for 1..35, and flag initialization for 0..1600. The
40-byte local packed view shares Slots storage; it exposes all ten
initial Word fields rather than reinterpreting the byte padding as
separate allocations. Final state stores set HighMark17 to $2F and
G6FF0/G6FEE to zero, followed by the native near call to 80A7. That
callee's complete reviewed extent ends in `ret` without arguments;
its file-loading body remains a separate stub.

The compiled GetMem helper is raw-identical over the entire 26-byte
native `33:0x0182` entry, including its error tail.
`uv run --frozen python tools/byte_match.py --target 17:0x868c
--source .scratch/868c.pas --tag g03-868c --call Proc17_868C
--dcc-args='-$S-'`: 166/166 instruction shapes, F1 1.00, raw prefix
8/559. Stricter positional audit: 441/559 raw bytes agree; differences
are confined to DS displacements and near/far call operands. Allocation
$FA28 is exactly 1601 slots of 40 bytes; $F619 is 251 squared.

Locked full build and 25 recovered-form tests pass. Receipts:
`.scratch/868c-identity.json`, `.scratch/868c-probe.log`,
`.scratch/868c-build.log`. No stored match verdict claimed. Next: recover
80A7's data loading before asserting animation subsystem runtime parity.
The allocation/field observations use code operands, not raw DGROUP
contents; the reported iterated-data loader issue is not used as data evidence.

## 2026-11-12: animation removal and sound selection

**Reproduced candidate:** `ANIM.Proc17_68F1`, native `17:0x68F1`,
132 bytes plus the six-entry compiler jump table at $68E5, reference
SHA-256 `dfdfe07f7cc34cc1717c1a1419f2ab773a13d074e8bbcb0d33659c3e6575dd07`.
The one-in-100 removal check executes before reading the slot's kind;
this order matters because 2DF2 clears that kind. The six table entries
map $11/$12/$13/$14/$15/$16 to relative body offsets
103/112/121/121/54/54. The last two kinds select among sound IDs
2/$F/$2C with Random(3); other kinds use 4/$2B/3.

Reviewed the entire 143-byte SOUND.Proc20_30B6 callee, which reads one
Word and returns with two-byte cleanup. The native random call resolves
to `33:0x1D8C`; its complete 29-byte bounded-random entry is raw-identical
to the compiled System.Random helper.
`uv run --frozen python tools/byte_match.py --target 17:0x68f1
--source .scratch/68f1.pas --tag g03-68f1 --call 'Proc17_68F1(0)'
--dcc-args='-$S-'`: 46/46 instruction shapes, F1 1.00, raw prefix
6/132. Stricter audit: 92/132 raw bytes agree; excluded operands are
DS, far calls, and the CS jump-table address. All six rebuilt table
targets, relative to the body entry, agree exactly with native.

Locked build and 26 recovered-form tests pass. Receipts:
`.scratch/68f1-identity.json`, `.scratch/68f1-probe.log`,
`.scratch/68f1-build.log`. No stored byte verdict claimed. Next: recover
the larger movement callers while retaining the native random-call order.

## 2026-11-12: heading mouse release restores client height

**Reproduced candidate:** `THauptschirm.UeberschriftbildMouseUp`,
native `4:0x1C58`, 33 bytes, reference SHA-256
`dfdfe07f7cc34cc1717c1a1419f2ab773a13d074e8bbcb0d33659c3e6575dd07`.
Tests Self's byte $1DA and, when zero, sets the P6532 form's ClientHeight
from the saved Word at DS:$157A. The native call resolves to
`30:0x2E58`; the complete 40-byte setter, including its loading-state
branch and six-byte cleanup, matches compiled TForm.ClientHeight
except its one direct far-call operand. This independently identifies
the property. Existing TState4 and Data1400 spans supply views without
new storage. No initial saved-height value is inferred from raw DGROUP:
its iterated-data decoding is being corrected separately.

`uv run --frozen python tools/byte_match.py --target 4:0x1c58
--source .scratch/1c58.pas --tag g03-1c58
--call 'TProbe(nil).Candidate(nil,0,0,0,0)' --dcc-args='-$S-'`:
12/12 instruction shapes, F1 1.00, raw prefix 16/33. Positional
audit agrees outside DS displacements and the far-call operand. Locked
full build and 27 recovered-form tests pass. Receipts:
`.scratch/1c58-identity.json`, `.scratch/1c58-probe.log`,
`.scratch/1c58-build.log`. No stored verdict claimed. Next: recover
the paired press/drag paths and confirm the decoded saved-height data.

## 2026-11-12: animation row lookup

**Reproduced candidate:** `ANIM.Proc17_4BFA`, native `17:0x4BFA`,
45 bytes, reference SHA-256
`dfdfe07f7cc34cc1717c1a1419f2ab773a13d074e8bbcb0d33659c3e6575dd07`.
Corrected the procedure scaffold to a Byte function, preserving its
four-byte argument cleanup. The native fixup chain resolves the grid
call to `0:0x3E8D`. Reviewed its complete 68 bytes: signed coordinate
guards, zero-extension of a grid Byte to Integer, sentinel 16, AX result,
and four-byte cleanup. It is the existing THINTERG.Proc0_3E8D, not the
unrelated Boolean-shaped Far4DD6 scaffold. The lookup sign-extends
Pred7c, multiplies it by 19, and adds the Integer grid result before
reading a Byte through G667E. The zero-bound row view establishes stride,
not an allocation count. No current Pascal callers required updating.

`uv run --frozen python tools/byte_match.py --target 17:0x4bfa
--source .scratch/4bfa.pas --tag g03-4bfa
--call 'if Candidate(0,0)=0 then;' --dcc-args='-$S-'`:
16/16 shapes, F1 1.00, raw prefix 11/45. Positional audit: 37/45
raw bytes agree; only DS displacements and the far-call operand differ.
Locked full build and 28 recovered-form tests pass. Receipts:
`.scratch/4bfa-identity.json`, `.scratch/4bfa-probe.log`,
`.scratch/4bfa-build.log`. No stored verdict claimed. Next: recover
the callers' use of the returned byte without guessing G667E contents.

## 2026-11-12: small-image mouse release

**Reproduced candidate:** `THauptschirm.KleinbildMouseUp`, native
`4:0x32FA`, 58 bytes, reference SHA-256
`dfdfe07f7cc34cc1717c1a1419f2ab773a13d074e8bbcb0d33659c3e6575dd07`.
Uses the same non-owning inline receiver view at Self+$1DB and stored
far pointer at Self+$1A4 as the existing press handler. The release
call reads the near VMT at receiver+9 and dispatches through slot $20
with X, Y, and that stored pointer. Its low-byte result gates Refresh.
Extended the existing opaque object view by one virtual slot; its
required support body is never installed as a game VMT or called
directly. The original receiver class and virtual callee semantics
remain unknown. No VMT bytes are inferred from encoded DGROUP.

`uv run --frozen python tools/byte_match.py --target 4:0x32fa
--source .scratch/32fa.pas --tag g03-32fa
--call 'TProbe(nil).Candidate(nil,0,0,0,0)' --dcc-args='-$S-'`:
21/21 instruction shapes, F1 1.00, raw prefix 50/58. Positional audit
finds 54/58 raw bytes equal; the only differences are the direct
Refresh call operand. Its resolved native helper `29:0x22C6` matches
compiled TControl.Refresh over all 19 raw bytes, including virtual
slot $48 and four-byte cleanup. Locked build and 29 recovered-form
tests pass. Receipts: `.scratch/32fa-identity.json`,
`.scratch/32fa-probe.log`, `.scratch/32fa-build.log`. No stored byte
verdict claimed. Next: trace actual slot-$20 callee after decoded VMT
data is available; preserve this caller's exact dispatch contract.

## 2026-11-12: close-button press dispatch

**Reproduced candidate:** `THauptschirm.CloseBildMouseDown`, native
`4:0x324C`, complete 58 bytes; reference/profile as in the small-image
release record. Added a non-owning view with the stored pointer at
Self+$1A0 and inline dispatch receiver at Self+$2F1. It reuses the
existing slot-$1C Hit contract and refreshes the stored control when
the low-byte result is nonzero. The actual virtual callee and receiver
class remain unknown; no synthetic object or VMT is installed.

`uv run --frozen python tools/byte_match.py --target 4:0x324c
--source .scratch/324c.pas --tag g03-324c
--call 'TProbe(nil).Candidate(nil,0,0,0,0)' --dcc-args='-$S-'`:
21/21 shapes, F1 1.00, raw prefix 50/58. Complete positional audit:
54/58 raw bytes equal, with only the direct Refresh operand differing.
The shared 19-byte Refresh helper was independently checked raw in
the paired small-image record. Locked full build and 30 recovered-form
tests pass. Receipts: `.scratch/324c-identity.json`,
`.scratch/324c-probe.log`, `.scratch/324c-build.log`. No stored verdict
claimed. Next: recover the paired release through slot $20 and trace
the real receiver initialization once decoded VMT data is available.

## 2026-11-12: close-button release dispatch

**Reproduced candidate:** `THauptschirm.CloseBildMouseUp`, native
`4:0x3286`, 58 bytes; reference/profile as in the paired press record.
Reuses the same stored pointer at $1A0 and inline receiver at $2F1,
calling the observed slot $20 instead of $1C. Low-byte success gates
the same control Refresh. No new view, allocation or guessed virtual
callee is introduced. Receiver initialization remains separate work.

`uv run --frozen python tools/byte_match.py --target 4:0x3286
--source .scratch/3286.pas --tag g03-3286
--call 'TProbe(nil).Candidate(nil,0,0,0,0)' --dcc-args='-$S-'`:
21/21 shapes, F1 1.00, raw prefix 50/58; positional audit 54/58 raw
bytes, with only the Refresh operand differing. Locked full build and
31 recovered-form tests pass. Receipts: `.scratch/3286-identity.json`,
`.scratch/3286-probe.log`, `.scratch/3286-build.log`. No stored verdict
claimed. Next: resolve actual slot-$20 target after the data loader correction.

## 2026-11-12: corner-image press borrows the inline record

**Reproduced candidate:** `THauptschirm.eckimageMouseDown`, native
`4:0x3214`, 56 bytes; reference/profile as in the adjacent mouse records.
The first native call resolves to SEG24.Proc24_0797 at `24:0x0797`.
Reviewed all 99 callee bytes: two coordinate Words, a stored Pointer,
and an untyped borrowed record, returning a low-byte flag with twelve
argument bytes of cleanup. Reused that canonical declaration. The
existing TState4 view supplies the pointer at $19C and borrowed inline
record at $40C; no replacement allocation or helper is introduced.
A nonzero result refreshes the stored control through the independently
verified TControl.Refresh helper. SEG24's actual helper body remains
a separately unrecovered dependency.

`uv run --frozen python tools/byte_match.py --target 4:0x3214
--source .scratch/3214.pas --tag g03-3214
--call 'TProbe(nil).Candidate(nil,0,0,0,0)' --dcc-args='-$S-'`:
20/20 shapes, F1 1.00, raw prefix 29/56; positional audit 48/56 raw
bytes, only the two direct call operands differing. Locked full build
and 32 recovered-form tests pass. Receipts: `.scratch/3214-identity.json`,
`.scratch/3214-probe.log`, `.scratch/3214-build.log`. No stored verdict
claimed. Next: recover SEG24.Proc24_0797 before asserting live hit behavior.

## 2026-11-12: button-image mouse history

**Reproduced candidate:** `THauptschirm.ButtonImageMouseMove`, native
`4:0x1952`, 50 bytes; reference/profile as in the adjacent mouse records.
Uses a nine-byte view of MAP.Pad7044: current X/Y, previous X/Y, and
the complete Shift byte at relative offsets 0/2/4/6/8. Previous
coordinates are copied only when B6054 is zero, before writing the
new coordinates. A reserved Word retains the native two-byte frame.
The final NE chain resolves to `3:0x399A`; reviewed its complete
25-byte body, which resets B6054 and takes no arguments. Reuses
BAUFEN.Proc3_399A; that other lane's source body is still unrecovered.

`uv run --frozen python tools/byte_match.py --target 4:0x1952
--source .scratch/1952.pas --tag g03-1952
--call 'TProbe(nil).Candidate(nil,[],0,0)' --dcc-args='-$S-'`:
16/16 shapes, F1 1.00, raw prefix 8/50; positional audit 30/50 raw
bytes, only DS and call operands differing. The stricter audit also
checks that every history address retains its native relative offset,
including all repeated reads/writes. Locked full build and 33
recovered-form tests pass. Receipts: `.scratch/1952-identity.json`,
`.scratch/1952-probe.log`, `.scratch/1952-build.log`. No stored verdict
claimed. Next: recover the paired main-image movement and BAUFEN reset helper.

## 2026-11-12: main-image mouse history

**Reproduced candidate:** `THauptschirm.HauptbildMouseMove`, native
`4:0x1AE6`, 75 bytes; reference/profile as in the button-image record.
The initial branch stores 0 or 1 in Self+$407 according to whether
the full Shift byte is zero, then repeats the existing coordinate
history update and the resolved BAUFEN.Proc3_399A call. Promoted the
button handler's packed history view to a shared DATWIN type without
allocating storage. The button handler retains its two-byte local;
the main handler correctly has no local frame.

`uv run --frozen python tools/byte_match.py --target 4:0x1ae6
--source .scratch/1ae6.pas --tag g03-1ae6
--call 'TProbe(nil).Candidate(nil,[],0,0)' --dcc-args='-$S-'`:
24/24 shapes, F1 1.00, raw prefix 33/75. A production RTTI-entry
audit of the rebuilt image finds both complete callbacks: main 55/75
and button 30/50 raw bytes agree, with every other byte outside DS
and direct-call operands identical. Thus sharing the view preserved
the existing button callback's emitted code. Locked full build and
34 recovered-form tests pass. Receipts: `.scratch/1ae6-production.json`,
`.scratch/1ae6-probe.log`, `.scratch/1ae6-build.log`. No stored verdict
claimed. Next: recover the paired press/release paths and BAUFEN reset helper.

## 2026-11-12: selected-player and compass update

**Candidate with measured gap:** `DATWIN.Proc4_2D31`, native
`4:0x2D31`, 27 bytes; reference/profile as in the adjacent data-window
records. Native consumes the low byte at [bp+6], then passes G6620's
far pointer as selector followed by offset. Reviewed the complete
DATEN.Proc2_254D body: only the parameter's low byte is read, and
cleanup is two bytes. Reviewed all 211 bytes of KOMPASS.Proc7_3256:
its nine parameter accesses are all LES [bp+6], and cleanup is four
bytes. Thus its native argument is one far pointer, while the current
canonical source declaration still has two Words.

Within this lane, preserve the canonical declarations by narrowing the
first call to Byte and passing Seg(G6620^) then Ofs(G6620^) to the
second. These preserve the callee-observed argument bits. The source
comment names the limit: switch the compass call to one Pointer after
its owning declaration changes. No other unit was edited.

`uv run --frozen python tools/byte_match.py --target 4:0x2d31
--source .scratch/2d31.pas --tag g03-2d31 --call Run --dcc-args='-$S-'`:
33-byte candidate, 13 instructions versus native 11, shape F1
0.9166667, raw prefix 6/27. Removing exactly the harmless AH clear
and redundant LES leaves the full native instruction sequence under
address masking. This is neither exact nor a full raw-body match.
The near implementation needs its explicit parameter list because it
has no interface declaration; the full build caught and corrected that.

The first completed Docker retry succeeds after a transient 300-second
compiler timeout (host load above 400). Locked full build and 35
recovered-form tests pass; metadata check is current. Receipts:
`.scratch/2d31-adapter.json`, `.scratch/2d31-probe.log`,
`.scratch/2d31-retry-build.log`. Next: restore Byte/Pointer canonical
callee declarations in their owning lanes, then remove both adapters
and remeasure the 27-byte native shape. No stored verdict claimed.

## 2026-11-12: sorted animation dispatch

**Reproduced candidate:** `ANIM.Proc17_38C4`, native `17:0x38C4`,
219 bytes; reference/profile as in the animation records above. Guards
a signed positive SortCount17, walks its six-byte entries from 1 to
the cached bound, and dispatches only active Slots entries. Forwards
the slot index, its two coordinates, the inverse of byte $15, and
constants 5/2/1 to the existing Proc17_3A19 identity.

The complete native 3A19 body accesses the fourth argument only as
`cmp byte ptr [bp+$C],1` at $407A. Narrowed that formal to Byte, with
unchanged fourteen-byte cleanup; all four existing EREIGN source
callers pass literal zero there and compile unchanged. A reserved
Word retains the six-byte frame including the loop-bound cache.

`uv run --frozen python tools/byte_match.py --target 17:0x38c4
--source .scratch/38c4.pas --tag g03-38c4 --call Proc17_38C4
--dcc-args='-$S-'`: 81/81 shapes, F1 1.00, raw prefix 6/219. A
complete positional audit finds 193/219 raw bytes equal; all other
bytes outside DS and far-call operands agree. Locked full build and
36 recovered-form tests pass. Receipts: `.scratch/38c4-identity.json`,
`.scratch/38c4-probe.log`, `.scratch/38c4-build.log`. No stored verdict
claimed. The renderer at 3A19 remains unrecovered; caller byte placement
and full animation runtime parity are unverified. Next: recover that
renderer with the preserved byte flag and sorted-call order.

## 2026-11-12: keyboard helper borrows its parent's stack

**Candidate with measured gap:** `DATWIN.Proc4_2D4C`, native
`4:0x2D4C`, 94 bytes; reference/profile as in the data-window records.
Original keyboard call sites (for example $2FD8/$2FED/$3002/$3017)
push two delta Words followed by BP. The helper reads that final
Word at [bp+4], then loads Self from SS:[parent+6]. Its three-Word
physical interface and near six-byte cleanup are preserved explicitly.
A non-owning ten-byte parent-frame view captures only that observed
header and receiver. The B407 gate and five calls retain their native
order. Complete native callee reviews establish pointer/var-pointer
interfaces for 23:1485 (127B), 4:07DC (633B, two Words plus Pointer),
23:1349 (316B), and 4:05A7 (213B); Refresh uses the verified 19B helper.

The default byte_match report selected an unrelated library procedure
with a longer prefix, not this candidate. Located the actual procedure
in the probe's own unit by its B407 access and measured complete bodies:
flat Ptr spelling 122B/43 instructions/F1 0.605263; explicit pointer
forwarding 118B/45 instructions/F1 0.692308; cached parent-frame view
109B/38 instructions/F1 0.704225 against native 33 instructions.
Kept the last spelling. Its four-byte cache preserves the frame address,
not Self, so receiver fields are reloaded after calls as in native.
This assumes the argument names an active far parent frame in the same SS.
No replacement global receiver or synthetic game root is introduced.

Probe commands use the pinned compiler with `-$S-`, e.g.
`uv run --frozen rebrew build delphi .scratch/2d4c-with/PROGRAM.DPR
--output .scratch/2d4c-with/PROGRAM.EXE
--work-dir .scratch/2d4c-with/dcc-work --dcc-args='-$S-'`.
Locked full build and 37 recovered-form tests pass. Receipts:
`.scratch/2d4c-actual.json`, `.scratch/2d4c-forward-actual.json`,
`.scratch/2d4c-with-actual.json`, `.scratch/2d4c-build.log`. No raw
or stored match verdict claimed. Next: nest the helper when recovering
the actual keyboard parent, eliminating explicit SS setup and cache.

## 2026-11-12: twenty-procedure validation checkpoint

At revision 506ce92, `make check` runs 150 tests: the same seven native
failures reproduced on clean af155c0, plus expected status freshness,
and one skip. No additional failure appears; ruff passes.
`.scratch/g03-check-current.log` records this scope. Import comparison
uses Rebrew's NE module parser and imported-ordinal relocation records:
rebuilt modules and 224 distinct ordinal imports exactly match the
clean baseline, with no additions. The reference has 241 ordinals;
17 remain absent, including unrecovered audio imports. Current receipt:
`.scratch/g03-import-current.json` (image SHA-256
`1e793f355d17efef46b2736d89b575c6783139755e0a8af03e179b383865e786`).
This is import accounting, not full-image agreement or gameplay validation.

## 2026-11-12: message-pump field save and restore

**Reproduced candidate:** `DATWIN.Proc4_2DAA`, native `4:0x2DAA`,
95 bytes; reference/profile as in the data-window records. Writes the
low input byte to B5FBE, saves the four-byte field at
P6456.F184+$0C, clears exactly that field, processes messages, reloads
the current object references, and restores the saved bits before the
final refresh. Pointer views describe only observed fields; the actual
inner class and remaining allocation extent are unknown. No full
method/event record is cleared and no extra exception handling is added.

The message call resolves to `30:0x6D18`. Its complete 23-byte loop
matches compiled Application.ProcessMessages outside its one far-call
operand. The final call resolves to `2:0x2C8B`; reviewed all 798
callee bytes, with no parameter accesses and a no-argument far return.
The helper's unused second Word and four-byte near cleanup remain intact.

`uv run --frozen rebrew build delphi .scratch/2daa/PROGRAM.DPR
--output .scratch/2daa/PROGRAM.EXE --work-dir .scratch/2daa/dcc-work
--dcc-args='-$S-'`, followed by actual-procedure discovery in the
probe unit: 95 bytes, 27/27 instruction shapes, F1 1.00, 77/95 raw
bytes; only DS and direct-call operands differ. Locked full build and
38 recovered-form tests pass. Receipts: `.scratch/2daa-identity.json`,
`.scratch/2daa-build-probe.log`, `.scratch/2daa-build.log`. No stored
verdict claimed. Next: recover the keyboard parent and DATEN refresh
body before claiming live input behavior.

## 2026-11-12: heading bitmap reload

**Reproduced candidate:** `DATWIN.Proc4_1DF3`, native `4:0x1DF3`,
92 bytes; reference/profile as in the data-window records. Its one
Pointer argument replaces two physical Words without changing cleanup.
Observed fields select Width at $194/$198 for the two GFX range calls,
and TImage at $17C for Picture.LoadFromFile. Both GFX callees
(6:213F/21A8, 105 bytes each) were read completely and take two Words.
The compiler-managed Pascal string expression preserves the 256-byte
stack temporary and runtime concatenation. G4F98 is only a borrowed
string view: its root contents and backing allocation extent remain
unverified, and no storage is added from encoded DGROUP data.

Probe via `uv run --frozen rebrew build delphi
.scratch/1df3/PROGRAM.DPR --output .scratch/1df3/PROGRAM.EXE
--map .scratch/1df3/PROGRAM.MAP --work-dir .scratch/1df3/dcc-work
--dcc-args='-$S-'`: 92 bytes, 30/30 instruction shapes, F1 1.00,
68/92 raw bytes. All remaining differences are five call operands and
two verified string-address operands. The preceding 13-byte Pascal
filename literal is identical (`menulei3.bmp`). Locked whole build
and 39 recovered-form tests pass; whole-image comparison still differs.

The final callee is native 28:4030, the complete 415-byte
TPicture.LoadFromFile, matching the compiled library body outside
address operands. Its preceding ten-byte exception descriptor points
to handler +252; callback +549 has 36 identical raw bytes. The exception
class is EInvalidGraphic in the code segment, independently checked
without reading iterated DGROUP. Descriptor, callback, class, DS and
call operands were checked separately; no raw library or game verdict
is claimed. Receipts: `.scratch/1df3-identity.json`,
`.scratch/1df3-library-identity.json`, `.scratch/1df3-actual.json`,
`.scratch/1df3-build.log`. Runtime file loading and caller retention
remain unverified. Next: reuse the established string/library evidence
for the ending form's keyboard action.

## 2026-11-12: timer enable and restored height

**Reproduced candidate:** `DATWIN.Proc4_283B`, native `4:0x283B`,
43 bytes; reference/profile as in the preceding records. The two-Word
placeholder becomes one Pointer with unchanged four-byte far cleanup;
there are no current Pascal callers. It writes the observed DS $A0 byte,
enables the TTimer referenced at receiver+$190, then restores Height
from the existing borrowed DS $157A Integer view. Data contents are not
inferred from the unexpanded iterated segment.

Read complete native setters 27:123D (33B) and 29:17E1 (34B).
A TControl.Enabled probe was rejected: its field is $2A and its body
42 bytes, contradicting native $1A/33B. TTimer.Enabled matches the full
native body outside its direct call operand; its 107-byte UpdateTimer
callee was also read, including timer cancellation/creation and failure
handling. TControl.Height matches all 34 bytes, including virtual slot
$4C. The native component position independently agrees with the timer.

`uv run --frozen rebrew build delphi .scratch/283b/PROGRAM.DPR
--output .scratch/283b/PROGRAM.EXE --map .scratch/283b/PROGRAM.MAP
--work-dir .scratch/283b/dcc-work --dcc-args='-$S-'`: candidate 43B,
16/16 shapes, F1 1.00, 31/43 raw bytes; differences are DS and the two
verified calls only. Locked full build and 40 recovered-form tests pass.
Receipts: `.scratch/283b-identity.json`, `.scratch/283b-build.log`.
No stored verdict or live timer/layout agreement is claimed. Next:
recover the form-show message-pump wrapper using the established helper.

## 2026-11-12: main form show callback

**Reproduced candidate:** `THauptschirm.FormShow`, native `4:0x2866`,
89 bytes; reference/profile as above. Saves the four-byte field at
P6456.F184+$0C, clears it, processes messages, reloads the live roots,
restores the saved bits and calls DARSTELL.Proc10_2700. This is the same
borrowed field operation as 2DAA without its mode-byte write. The actual
inner class and allocation extent remain unknown. The callback preserves
Sender/Self's eight-byte far cleanup. No extra exception handling is added.

The final native callee is 10:2700, read completely (14 bytes): pushes
three Words and calls its own drawing helper, with no incoming arguments.
ProcessMessages retains the previously checked complete 23-byte identity.
`uv run --frozen rebrew build delphi .scratch/2866/PROGRAM.DPR
--output .scratch/2866/PROGRAM.EXE --map .scratch/2866/PROGRAM.MAP
--work-dir .scratch/2866/dcc-work --dcc-args='-$S-'`: 25/25 shapes,
F1 1.00, 73/89 raw bytes; only DS and direct-call operands differ.
Locked full build and 41 recovered-form tests pass. Receipts:
`.scratch/2866-identity.json`, `.scratch/2866-build.log`.
No stored verdict or live form-show behavior claimed. Next: heading drag.

## 2026-11-12: heading mouse-down cursor and flag

**Reproduced candidate:** `THauptschirm.UeberschriftbildMouseDown`,
native `4:0x1B8E`, 75 bytes; reference/profile as above. Stores exactly
the Shift set's $40 double-click bit as a Boolean byte at Self+$1DA.
GetCursorPos writes the existing four-byte P6046 cell through a borrowed
TPoint view. X/Y then subtract the current main form Left/Top, and the
existing ClientHeight setter receives 16. No pointer allocation or
interpretation of the cell's old bits is introduced. WinTypes/WinProcs
are added to DATWIN's implementation visibility only.

The import relocation chains identify USER ordinal 17 in both images;
the final callee is the previously checked complete TForm.ClientHeight
setter. Probe command: `uv run --frozen rebrew build delphi
.scratch/1b8e/PROGRAM.DPR --output .scratch/1b8e/PROGRAM.EXE
--map .scratch/1b8e/PROGRAM.MAP --work-dir .scratch/1b8e/dcc-work
--dcc-args='-$S-'`. Result: 75 bytes, 27/27 instruction shapes,
F1 1.00, 53/75 raw bytes. Only DS, verified call operands, and the
GetCursorPos destination-address immediate differ. Locked whole build
and 42 recovered-form tests pass. Receipts:
`.scratch/1b8e-identity.json`, `.scratch/1b8e-build.log`.
No stored verdict or live dragging behavior claimed. Next: the adjacent
move callback and its signed, bounded positioning expressions.

## 2026-11-12: heading drag bounds

**Reproduced candidate:** `THauptschirm.UeberschriftbildMouseMove`,
native `4:0x1BD9`, 127 bytes; reference/profile as above. Only ssLeft
enters the cursor/position path. P6042 is a borrowed current TPoint;
P6046 is the starting relative point. Each bound subtracts control
Width/Height in 16-bit signed arithmetic before conversion to LongInt.
Each delta does the same. The native call order is min(bound,
max(0, delta)); this preserves even a negative available bound rather
than imposing a different clamp order. Left and Top use the VCL setters.

Read complete native max/min helpers 6:F19/F53 (58B each) and Left/Top
setters 29:177B/179D (34B each). All six corresponding probe callee
bodies are raw byte-identical, including virtual slot $4C for setters.
`uv run --frozen rebrew build delphi .scratch/1bd9/PROGRAM.DPR
--output .scratch/1bd9/PROGRAM.EXE --map .scratch/1bd9/PROGRAM.MAP
--work-dir .scratch/1bd9/dcc-work --dcc-args='-$S-'`: caller 127B,
54/54 shapes, F1 1.00, 79/127 raw bytes; only DS, call and the verified
cursor-destination immediate differ. Locked build and 43 recovered-form
tests pass. Receipt `.scratch/1bd9-identity.json` records each callee
and size; `.scratch/1bd9-build.log` records the full build. No stored
verdict or live window-position behavior claimed. Next: allocation and
release pointer ownership, using code references rather than raw DGROUP.

## 2026-11-12: four-buffer release and missing pointer cells

**Reproduced candidate:** `DATWIN.Proc4_3F02`, native `4:0x3F02`,
69 bytes; reference/profile as above. Releases pointer cells $7376,
$734E, $7352, $737A with sizes $4C8/$1800/$100/$43D in that order.
The middle cells are borrowed four-byte views within MAP.Pad734E;
source-wide search found no definitions for the other two cells.
Added exactly one exported Pointer owner for each in DATWIN. Native
whole-program absolute-operand census finds their only writers in
4:3EA6, whose four complete allocation calls establish these sizes.
$737A also has readers at 4:3DC4, 8:3DC7 and 14:28D3; these are users,
not additional owners. Heap semantics beyond the allocation remain
explicitly unresolved. No MAP or other Pascal unit was changed.

A scratch-only iteration-record extent check consumes all 11,641
encoded DGROUP bytes (257 records), yielding 19,074 initialized bytes.
Both four-byte cells lie beyond that logical extent, supporting BSS
classification without interpreting encoded bytes as pointer values.
The loader is unchanged; its correction remains in the other lane.
Address/type/extent/owner rows were previewed and applied with the
reviewed digest through `rebrew data set`; neither has a data verdict.
Lint reports no DATWIN/data-row issue; it still reports E001 for the
three generated asset units and existing GFX/order/instruction warnings.

`uv run --frozen rebrew build delphi .scratch/3f02/PROGRAM.DPR
--output .scratch/3f02/PROGRAM.EXE --map .scratch/3f02/PROGRAM.MAP
--work-dir .scratch/3f02/dcc-work --dcc-args='-$S-'`: 20/20 shapes,
F1 1.00, 37/69 raw bytes; only DS and direct-call operands differ.
All four calls resolve to complete 32-byte System.FreeMem bodies,
raw-identical to native. Locked full build and 44 recovered-form tests
pass. Receipts: `.scratch/3f02-identity.json`,
`.scratch/7376-ownership.json`, `.scratch/3f02-data-extent.json`,
`.scratch/3f02-data-applied.json`, `.scratch/3f02-build.log`.
No raw-link placement, live buffer lifecycle or stored verdict claimed.
Next: recover the allocation caller using these canonical owners.

At prior revision 3beea39, `make check` runs 157 tests and reproduces
exactly the known eight failures (seven clean-baseline native cases and
frozen status freshness), with one skip. Receipt
`.scratch/g03-check-27.log`. No additional failure appears.

## 2026-11-12: text buffer allocation and selection

**Reproduced candidate:** `DATWIN.Proc4_3EA6`, native `4:0x3EA6`,
92 bytes; reference/profile as above. Allocates $1800/$100/$4C8/$43D
bytes into cells $734E/$7352/$7376/$737A in order, calls near 3DC4,
then assigns table row 5 (offset $500) to the separate 256-byte string.
The 24-row, 256-byte table view is supported by both its complete
allocation extent and the text loader's row loop; no storage is copied.

Read the complete final helper 33:15E7 (36B). It reads the source Pascal
length byte, caps it by the destination's capacity, then copies that
many characters: this is string assignment, not a fixed 255-byte Move.
An initial PChar arithmetic spelling is behaviorally equivalent but
98B/33 instructions/F1 0.888889. The typed table subscript produces the
native LES/add-$500 address sequence: 92B, 30/30 shapes, F1 1.00,
50/92 raw bytes, only DS and direct-call/near-call operands differ.
All four complete 26B GetMem bodies and the complete 36B string helper
are raw-identical to native. The 226B near loader body has also been
read; its source remains a stub in this commit.

Probe command: `uv run --frozen rebrew build delphi
.scratch/3ea6/PROGRAM.DPR --output .scratch/3ea6/PROGRAM.EXE
--map .scratch/3ea6/PROGRAM.MAP --work-dir .scratch/3ea6/dcc-work
--dcc-args='-$S-'`. Locked full build and 45 recovered-form tests pass.
Receipts: `.scratch/3ea6-identity.json`,
`.scratch/3ea6-table-probe.log`, `.scratch/3ea6-build.log`.
No stored verdict, raw-link placement or live loading agreement claimed.
Next: recover the text loader's standard file operations and loops.

## 2026-11-12: miscellaneous text loader

**Reproduced candidate:** near `DATWIN.Proc4_3DC4`, native
`4:0x3DC4`, 226 bytes; reference/profile as above. Uses standard Text
operations with the compiler-managed concatenation of the borrowed
$4E74 path and `Sonstige.txt`. Reads a blank line, a LongInt into the
existing $7346 view, then 24 strings of capacity 255 (each preceded by
a blank line), another blank line, then 35 strings of capacity 30.
The latter 35*31 bytes exactly occupy the $43D allocation. These are
non-owning typed views of the already established buffers; no text
assets or raw data are committed.

Complete native helper reviews: AssignText 33:625 (92B), shared
ResetText entry 33:6AC (91B through the common return), ReadLn 33:8EF
(35B), integer reader 33:AA2 (58B), short-string reader 33:A31 (40B),
and CloseText 33:70B (65B). Reader stack behavior explains the
compiler's retained file-pointer argument before each final ReadLn.
The native sequence has no I/O-test calls: {$I-} is scoped to this
procedure, restoring {$I+} afterward. No new failure handling is added.

A public probe would force a far return; the measured probe therefore
uses a private near candidate with a separate driver. Two packed byte
counters alone gave frame $202 and second counter -$102. An explicit
unused byte preserves native counters -$101/-$103 and frame $204,
including the 256-byte concatenation temporary. Commands use
`uv run --frozen rebrew build delphi .scratch/3dc4/PROGRAM.DPR
--output .scratch/3dc4/PROGRAM.EXE --map .scratch/3dc4/PROGRAM.MAP
--work-dir .scratch/3dc4/dcc-work --dcc-args='-$S-'`.

Result: 226B, 81/81 shapes, F1 1.00, 158/226 raw bytes. Differences
are only DS, direct-call and the two verified string-address operands;
the preceding 13-byte Pascal filename literal is identical. Locked full
build and 46 recovered-form tests pass. Receipts:
`.scratch/3dc4-identity.json`, `.scratch/3dc4-callee-map.json`,
`.scratch/3dc4-frame-probe.log`, `.scratch/3dc4-build.log`.
No stored verdict or actual file-load execution claimed. Path contents,
raw-link placement and parent retention remain unverified. Next: the
cursor-to-compass wrapper with its existing external physical interface.

## 2026-11-12: cursor-to-compass wrapper

**Candidate with measured gap:** `DATWIN.Proc4_04BC`, native
`4:0x04BC`, 79 bytes; reference/profile as above. Preserves the unused
physical four-byte argument and twelve-byte frame: cursor TPoint first,
then four Integer slots. BAUFEN.Proc3_3D8D fills the first two slots;
relative cursor X/Y fill the other two before dispatch in native order.
Its full 32-byte native wrapper and complete 971-byte near writer 3:39C2
establish that the output is exactly two Words at offsets 0/2, not an
uninitialized rectangle. Other two slots are explicitly assigned.

The final 52-byte callee 7:1EAC was read completely: four Words plus a
Pointer receiver, with twelve-byte far cleanup. Its current canonical
header in KOMPASS instead exposes six Words. Source passes the same
receiver bits through Seg/Ofs and documents the removal condition; no
other unit changed. The resulting duplicate receiver LES is the only
extra instruction. Source-wide search finds no current Pascal callers
of this wrapper.

`uv run --frozen rebrew build delphi .scratch/04bc/PROGRAM.DPR
--output .scratch/04bc/PROGRAM.EXE --map .scratch/04bc/PROGRAM.MAP
--work-dir .scratch/04bc/dcc-work --dcc-args='-$S-'`: actual candidate
83B/28 instructions versus native 79B/27, F1 0.981818. Removing only
the duplicate four-byte LES in a diagnostic comparison leaves all
non-address bytes equal, but that normalized diagnostic is not a byte
match. Kept the behaviorally correct physical-interface spelling.
Locked whole build and 47 recovered-form tests pass. Receipts:
`.scratch/04bc-identity.json`, `.scratch/04bc-call-targets.json`,
`.scratch/04bc-build.log`. No raw or stored verdict claimed. Next:
correct the compass declaration in its owning lane, then remove the
Seg/Ofs workaround and remeasure this caller. Live cursor-to-grid
conversion remains unverified while the external converter is a stub.

## 2026-11-12: ending-form drag movement

**Reproduced candidate:** `TEndeform.EndeImageMouseMove`, native
`4:0x38D4`, 130 bytes; reference/profile as above. Requires the observed
$661E mode byte to equal 2 and ssLeft to be present. Uses the existing
P6042/P6046 TPoint views, signed differences, and the same max/min order
as heading dragging. Geometry and Left/Top setters use Self rather than
the main-form global. The mode is a byte view within MAP.Pad6616; no
new storage or assumptions about its initialized value are introduced.

`uv run --frozen rebrew build delphi .scratch/38d4/PROGRAM.DPR
--output .scratch/38d4/PROGRAM.EXE --map .scratch/38d4/PROGRAM.MAP
--work-dir .scratch/38d4/dcc-work --dcc-args='-$S-'`: 130B,
56/56 shapes, F1 1.00, 90/130 raw bytes; only DS, direct-call and cursor
address operands differ. The six complete max/min and Left/Top callees
are again raw-identical to native (58/58/34/58/58/34 bytes). Locked
whole build and 48 recovered-form tests pass. Receipts:
`.scratch/38d4-identity.json`, `.scratch/38d4-build.log`.
No stored verdict or live ending-window drag agreement claimed.
Next: recover the signed-index rectangle helper used by its mouse buttons.

## 2026-11-12: signed-index ending bounds test

**Reproduced candidate:** near `DATWIN.Proc4_347D`, native
`4:0x347D`, 77 bytes; reference/profile as above. Replaces an empty
procedure with its evidenced Boolean return, two Integer coordinates
and a signed byte index occupying the third physical Word. Four
independent sign-extended index calculations read four signed Words
from the eight-byte row at DS $18BA. Observed mouse-button callers
supply rows 1/2/5/7, establishing a minimum eight-row borrowed view;
this is not a claim that the native table ends there. The 64-byte view
starts at Data1800_0000+$BA and spans adjacent generated constant
fragments (the next is Tbl199E); it allocates no storage. Their values
and native placement still require the iterated-data correction.

Complete native callee 6:1517 (53B) performs inclusive signed bounds
checks. Its compiled probe body is raw-identical. An initial byte-array
address expression added four explicit $BA additions (89B/32 instructions,
F1 0.80). Taking the existing row base once in the type expression folds
the offsets correctly: 77B, 28/28 shapes, F1 1.00, 65/77 raw bytes;
only the four verified row-address displacements and call operand differ.
The Boolean local, two-byte frame and near six-byte cleanup are retained.
No current Pascal callers require conversion.

`uv run --frozen rebrew build delphi .scratch/347d/PROGRAM.DPR
--output .scratch/347d/PROGRAM.EXE --map .scratch/347d/PROGRAM.MAP
--work-dir .scratch/347d/dcc-work --dcc-args='-$S-'`.
Locked full build and 49 recovered-form tests pass. Receipts:
`.scratch/347d-identity.json`, `.scratch/347d-rows-probe.log`,
`.scratch/347d-build.log`. No stored verdict claimed. Actual rectangle
values at $18BA..$18F9 are not inferred from encoded DGROUP: the pending
loader/data regeneration is required before live hit testing can be
validated. Next: recover the local restore/draw wrappers with these
same field widths and string arguments.

## 2026-11-12: ending button restore dispatch

**Reproduced candidate:** `DATWIN.Proc4_367C`, native `4:0x367C`,
82 bytes; reference/profile as above. Restores the selected rectangle,
then draws table row 3 for button 6 or row 4 for button 4. Other values
have no draw call. The observed $734E 24-string allocation supplies a
borrowed typed view; no storage or text is added.

Complete native local callees 4:34CA (190B) and 4:3603 (121B) were read.
Their canonical declarations now reflect signed byte index/Pointer and
signed byte index/value string/Pointer respectively, preserving six/ten
physical argument bytes. The string copy in 3603's own entry establishes
value semantics. Neither callee has current external Pascal callers;
their source bodies remain stubs in this commit. This is a signature
repair required by the caller, not a claim of recovered callee behavior.

An initial if/else probe forwarded receiver Words and compared memory,
producing 86B/32 instructions/F1 0.705882. Case spelling and @receiver^
forwarding reproduce native register comparisons and LES/push-ES/DI.
`uv run --frozen rebrew build delphi .scratch/367c/PROGRAM.DPR
--output .scratch/367c/PROGRAM.EXE --map .scratch/367c/PROGRAM.MAP
--work-dir .scratch/367c/dcc-work --dcc-args='-$S-'`: final 82B,
36/36 shapes, F1 1.00, 66/82 raw bytes; only DS and direct-call operands
differ. Locked full build and 50 recovered-form tests pass. Receipts:
`.scratch/367c-identity.json`, `.scratch/367c-case-probe.log`,
`.scratch/367c-build.log`. No stored verdict or live button rendering
claimed. Next: recover the small common title renderer, then these
local painter bodies using the established field/string contracts.

## 2026-11-12: main heading text renderer

**Reproduced candidate:** `DATWIN.Proc4_1E4F`, native `4:0x1E4F`,
46 bytes; reference/profile as above. Preserves its unused physical
four-byte input and takes the image at main-form global P6532+$17C.
Passes the first borrowed $734E string, color 1, position 0/1, the
observed signed width at DS $158C, and the two native mode arguments.
All views borrow existing storage; no picture, string or width is copied.

Read the complete native GFX renderer 6:23D3 (1,413B/463 instructions).
Its parameter accesses confirm image Pointer, Word color, three Integer
coordinates/width, Byte mode, Word mode and value string, with twenty-byte
far cleanup. The existing canonical GFX declaration already has these
widths; no other unit changed. The heading wrapper uses the main global,
not its otherwise unused input.

`uv run --frozen rebrew build delphi .scratch/1e4f/PROGRAM.DPR
--output .scratch/1e4f/PROGRAM.EXE --map .scratch/1e4f/PROGRAM.MAP
--work-dir .scratch/1e4f/dcc-work --dcc-args='-$S-'`: 46B,
17/17 shapes, F1 1.00, 36/46 raw bytes; only DS and the verified renderer
call operand differ. Locked full build and 51 recovered-form tests pass.
Receipts: `.scratch/1e4f-identity.json`,
`.scratch/g03-text-renderer-abi.json`, `.scratch/1e4f-build.log`.
No stored verdict or live text rendering claimed. Width/path/table
contents and raw-link placement remain unverified pending the data work.
Next: recover the normal ending-button text painter with the same ABI.

## 2026-11-12: normal ending-button text painter

**Reproduced candidate:** `DATWIN.Proc4_3603`, native `4:0x3603`,
121 bytes; reference/profile as above. Uses the established signed byte
index and value-string/Pointer interface. The compiler copies the value
string into the native 256-byte frame, then forwards that local string
to the existing GFX renderer. Image comes from receiver+$17C; rectangle
minimums add 2/1, width is signed maximum-minus-minimum, color is 9,
and both mode arguments are 1. No manual string temporary is introduced.

The four independent rectangle reads use the same minimum eight-row
borrowed view as 347D, including its explicit pending data-content limit.
The complete renderer's twenty-byte ABI was checked in the preceding
heading record. `uv run --frozen rebrew build delphi
.scratch/3603/PROGRAM.DPR --output .scratch/3603/PROGRAM.EXE
--map .scratch/3603/PROGRAM.MAP --work-dir .scratch/3603/dcc-work
--dcc-args='-$S-'`: 121B, 52/52 shapes, F1 1.00, 109/121 raw bytes;
only four row-address displacements and the renderer call operand differ.
The full string-copy prologue and ten-byte far cleanup agree.

Locked whole build and all 51 existing recovered-form tests pass;
the isolated complete-body assertion supplies the byte/ABI check.
Receipts: `.scratch/3603-identity.json`, `.scratch/3603-build.log`.
No stored verdict or live text-rendering agreement claimed. Rectangle
contents and raw-link placement remain unverified. Next: the pressed
variant, which differs only in its observed drawing offsets.

## 2026-11-12: pressed ending-button text painter

**Reproduced candidate:** `DATWIN.Proc4_3588`, native `4:0x3588`,
123 bytes; reference/profile as above. Repairs the five-Word placeholder
to the evidenced signed-byte index/value string/Pointer interface,
retaining ten physical argument bytes. Complete native entry copying
establishes value-string semantics and the $100 stack frame. The body
uses the same image, signed bounds, width, color and mode arguments as
3603, with observed offsets 3/2 instead of 2/1. No current external
Pascal caller requires conversion; local press dispatch remains a stub.

`uv run --frozen rebrew build delphi .scratch/3588/PROGRAM.DPR
--output .scratch/3588/PROGRAM.EXE --map .scratch/3588/PROGRAM.MAP
--work-dir .scratch/3588/dcc-work --dcc-args='-$S-'`: 123B,
52/52 shapes, F1 1.00, 111/123 raw bytes; only row-address displacements
and the established renderer call operand differ. Locked whole build
and 51 existing recovered-form tests pass. The isolated full-body
assertion checks the copy, arithmetic and cleanup without a duplicate
source-shape test. Receipts: `.scratch/3588-identity.json`,
`.scratch/3588-build.log`. No stored verdict or live rendering claimed;
rectangle contents and raw-link placement remain unverified. Next:
restore the button rectangles through the verified canvas properties.

At preceding revision 1e9fef1, `make check` runs 165 tests: exactly the
seven clean-baseline native failures plus frozen status freshness, one
skip, and no new failure. Ruff passes. Receipt:
`.scratch/g03-check-36.log`.

## 2026-11-13: ending rectangle restore

**Reproduced candidate:** `DATWIN.Proc4_34CA`, native `4:0x34CA`,
190 bytes; reference/profile as above. Gets the backing bitmap canvas
from cell $6616, the receiver's image canvas from +$17C, then copies the
selected inclusive rectangle with SRCCOPY. Source coordinates equal the
rectangle minimums, and both dimensions include the native +1. The two
Word handle locals retain their order and four-byte frame.

Complete library comparison identifies TBitmap.Canvas (28:56AC, 143B),
TCanvas.Handle (28:1F2E, 45B), and TImage.Canvas (27:E60, 247B), all
agreeing outside address operands. Independently checked code-segment
VMT name pointers identify TBitmapCanvas, TBitmap and EInvalidOperation
in both images. Both installed bitmap callbacks were compared completely
(41B raw-identical; 17B with only its call operand different). The image
getter's six-byte finally descriptor resolves to handler +129, and its
continuation resolves to +140 in both images. This evidence uses code
segments, not the encoded DGROUP. The final import is GDI ordinal 34 in
both relocation chains, establishing the BitBlt binding.

`uv run --frozen rebrew build delphi .scratch/34ca/PROGRAM.DPR
--output .scratch/34ca/PROGRAM.EXE --map .scratch/34ca/PROGRAM.MAP
--work-dir .scratch/34ca/dcc-work --dcc-args='-$S-'`: 190B,
75/75 shapes, F1 1.00, 154/190 raw bytes; only existing data/row address
displacements and verified call operands differ. Locked whole build and
51 existing recovered-form tests pass. Receipts:
`.scratch/34ca-identity.json`, `.scratch/34ca-library-identity.json`,
`.scratch/34ca-library-audit.py`, `.scratch/34ca-build.log`.
No stored verdict or live restoration agreement claimed. Rectangle
contents and raw-link placement remain unverified. Next: the press
variant with its two observed source bitmap choices.

## 2026-11-13: ending press bitmap dispatch

**Reproduced candidate:** `DATWIN.Proc4_36CE`, native `4:0x36CE`,
271 bytes; reference/profile as above. Uses the receiver's image canvas,
selects the source bitmap at $54BC for index 1 or $661A for indices 6/4,
and copies the inclusive destination rectangle from source position 0/0.
Indices 6/4 then draw pressed text rows 3/4. The $54BC cell is the
existing ShutdownObjects[1] view; $661A is inside Pad6616. No new bitmap
or text storage is added.

The signed-byte/Pointer declaration preserves six argument bytes. All
native press callers reviewed at 4:37DD supply only 1/4/6. The original
leaves its source handle undefined for other indices; source documents
that same contract without inventing a fallback. The four-byte Src/Dest
frame and comparison order are retained. Complete bitmap/image canvas
and handle bindings are established in the preceding restore record;
local text painter 3588 was read completely and recovered separately.
Graphics.TBitmap is explicit because WinTypes declares a different type
with the same name in this unit's import context.

`uv run --frozen rebrew build delphi .scratch/36ce/PROGRAM.DPR
--output .scratch/36ce/PROGRAM.EXE --map .scratch/36ce/PROGRAM.MAP
--work-dir .scratch/36ce/dcc-work --dcc-args='-$S-'`: 271B,
111/111 shapes, F1 1.00, 217/271 raw bytes; only verified data/row
addresses and direct-call operands differ. Locked full build and 51
existing recovered-form tests pass; the full-body assertion covers both
native switches. Receipts: `.scratch/36ce-identity.json`,
`.scratch/36ce-build.log`. No stored verdict or live press behavior
claimed. Rectangle contents and raw-link placement remain unverified.
Next: wire the native mouse-button callback to these recovered helpers.

## 2026-11-13: bind the timer-disable wrapper to its real callee

**Reproduced candidate repair:** `DATWIN.Proc4_24A0`, native
`4:0x24A0`, 23 bytes; reference/profile as above. Its old body matched
the call shape but targeted an empty local Far123D placeholder. The
complete native callee 27:123D is the already established 33-byte
TTimer.Enabled setter. The main form's AnimationsTimer field is at
+$190, independently confirmed by RTTI field order and 4:283B's setter.
Source now uses that existing component directly with Enabled=False.
No storage, receiver or library stand-in is introduced.

`uv run --frozen rebrew build delphi
.scratch/timer-wrappers/PROGRAM.DPR
--output .scratch/timer-wrappers/PROGRAM.EXE
--map .scratch/timer-wrappers/PROGRAM.MAP
--work-dir .scratch/timer-wrappers/dcc-work --dcc-args='-$S-'`:
23B, 10/10 shapes, F1 1.00, 17/23 raw bytes; only DS and the real
library-call operand differ. The complete setter agrees outside its
one direct-call operand, whose 107-byte timer-update body was reviewed
in the earlier timer record. Locked full build and 51 existing
recovered-form tests pass. Receipt:
`.scratch/timer-wrappers-identity.json`, `.scratch/24a0-build.log`.
No stored verdict or live timer-state agreement claimed. Next: fix its
enable counterpart and remove the now-unneeded local placeholder.

## 2026-11-13: bind timer enable and remove the unused placeholder

**Reproduced candidate repair:** `DATWIN.Proc4_24B7`, native
`4:0x24B7`, 23 bytes; reference/profile as above. Enables the existing
main-form AnimationsTimer through the same proven 33-byte VCL setter
as 24A0. The previous empty local Far123D definition and declaration
are removed after source-wide search confirms no remaining DATWIN
caller. START's independent definition is outside this lane and is
unchanged. The existing +$190 record view remains for its other user;
its comment now states the actual timer contract.

The shared timer probe (command in the preceding record) measures this
wrapper independently: 23B, 10/10 shapes, F1 1.00, 17/23 raw bytes;
only DS and the real library-call operand differ. The complete native
setter agrees outside its one call operand. Locked full build and 51
existing recovered-form tests pass. Receipts:
`.scratch/timer-wrappers-identity.json`, `.scratch/24b7-build.log`.
No stored verdict or live timer behavior claimed. Next: the ending
mouse-button callback, now with its actual bitmap and timer callees bound.

## 2026-11-13: ending mouse-down feedback and drag setup

**Reproduced candidate:** `TEndeform.EndeImageMouseDown`, native
`4:0x37DD`, 247 bytes; reference/profile as above. Only the left button
enters the native priority chain: hit rows 1, 5, 7, then 2. The first
three store modes 1/5/7, press bitmap indices 1/4/6 respectively,
refresh the existing image and play sound 8. The final row starts mode
2, records the cursor relative to Self, and sets Height to 16. Shift
and Sender remain unused; the callback retains sixteen-byte far cleanup.

Local hit helper 347D (77B), press helper 36CE (271B), Refresh (19B),
and Height setter (34B) have complete prior reviews and measured bodies.
The complete 143-byte native sound callee was reviewed earlier and takes
one Word. Its reconstructed body remains external to this lane. Cursor
capture uses the already checked USER ordinal 17 binding. A one-byte
pointer view is used only to forward Self's address, without loading or
allocating a proxy receiver.

An initial Pointer forwarding probe used paired memory pushes instead
of LES/push-ES/DI, giving 250B/86 instructions/F1 0.914286. Explicit
address forwarding removes that gap. Command:
`uv run --frozen rebrew build delphi .scratch/37dd/PROGRAM.DPR
--output .scratch/37dd/PROGRAM.EXE --map .scratch/37dd/PROGRAM.MAP
--work-dir .scratch/37dd/dcc-work --dcc-args='-$S-'`.
Final: 247B, 89/89 shapes, F1 1.00, 179/247 raw bytes; only verified
existing data/cursor addresses and near/far call operands differ.
Locked full build and 51 existing recovered-form tests pass; the full-body
assertion checks all branch and cleanup bytes. Receipts:
`.scratch/37dd-identity.json`, `.scratch/37dd-receiver-probe.log`,
`.scratch/37dd-build.log`. No stored verdict or live clicks/drag/audio
claimed. Rectangle contents and raw-link placement remain unverified.
Next: release and keyboard actions, preserving their proven string ABI.

## 2026-11-13: ending keyboard actions through external ABI views

**Candidate with measured gap:** `TEndeform.FormKeyDown`, native
`4:0x3D30`, 135 bytes; reference/profile as above. Space/Escape hide
and resume the main timer only while B180 is zero. Enter hides, marks
B180, processes messages, passes the borrowed path plus `Last.map` to
HAUS.Proc9_2BAE, invokes SCHLUSS.Proc13_0F52 on the existing $6EEE
receiver, then clears B180. No extra exception handling is added.

Both complete native external callees were read: 9:2BAE (452B) copies
a value string from [bp+6] and performs file writes; 13:F52 (65B) reads
one Pointer at [bp+6]. Both clean four argument bytes. Their current
owning declarations still expose two Words. A local typed procedural
view binds the actual HAUS symbol, with no new global storage or wrapper
callee. The SCHLUSS call passes the proven selector/offset pair. A
shortcut comment states when to remove the local view. No other unit
was changed. Direct procedural-type invocation is rejected by Delphi 1;
a separate string variable required a $200 frame and an extra string
copy, so the smaller typed-local view was retained.

`uv run --frozen rebrew build delphi .scratch/3d30/PROGRAM.DPR
--output .scratch/3d30/PROGRAM.EXE --map .scratch/3d30/PROGRAM.MAP
--work-dir .scratch/3d30/dcc-work --dcc-args='-$S-'`: actual candidate
149B/52 instructions versus native 135B/47, F1 0.929293. Four instructions
initialize the local call pointer; its indirect call replaces the direct
call, and the SCHLUSS physical interface repeats one LES. The pointer
adds four frame bytes ($104 versus $100); callback cleanup remains 14.
No raw body agreement is claimed. Complete Hide (19B) and ProcessMessages
(23B) helpers agree outside their direct-call operands.

Locked full build and 51 existing recovered-form tests pass. Receipts:
`.scratch/3d30-actual.json`, `.scratch/3d30-library-identity.json`,
`.scratch/3d30-build.log`. No stored verdict or live keyboard/file action
claimed. Next: correct the two external headers in their owning lanes,
remove the call view/pair split and remeasure; meanwhile recover release
handling with the same proven physical contracts.

## 2026-11-13: ending mouse-release actions

**Candidate with measured gap:** `TEndeform.EndeImageMouseUp`, native
`4:0x395F`, 334 bytes; reference/profile as above. Only left release
acts. Modes 1/5/7 restore indices 1/4/6, refresh, play sound 10, then
hit-test the corresponding release rectangle. Modes 1/5 hide and resume
the timer on a hit. Mode 7 performs the same busy/message/file/form
sequence as FormKeyDown on a hit. Mode 2 restores Height from the
observed first rectangle maximum plus one. The mode byte clears at the
end of a left release, including unknown modes; right release leaves it
unchanged. Native sixteen-byte callback cleanup is retained.

The recovered local helpers and VCL properties have complete prior
reviews. The external string and Pointer contracts are the same fully
reviewed 9:2BAE/13:F52 contracts as the keyboard action; their old
canonical two-Word declarations still require the documented local
call view and physical selector/offset split. No new global or wrapper
callee is introduced. A scratch adaptation audit pairs every remaining
instruction after those explicit adaptations, checks all thirteen branch
targets by instruction identity, and verifies the nine-byte filename
literal. It is a control-flow/operand diagnostic, not a raw byte match.
The same audit checks the keyboard action's five branches.

`uv run --frozen rebrew build delphi .scratch/395f/PROGRAM.DPR
--output .scratch/395f/PROGRAM.EXE --map .scratch/395f/PROGRAM.MAP
--work-dir .scratch/395f/dcc-work --dcc-args='-$S-'`: actual candidate
348B/123 instructions versus native 334B/118, F1 0.9709543568. Frame
$104 versus $100 and the same fourteen-byte adaptation gap remain.
Locked full build and 51 existing recovered-form tests pass. Receipts:
`.scratch/395f-actual.json`, `.scratch/395f-adaptation-audit.json`,
`.scratch/file-action-audit.py`, `.scratch/395f-build.log`.
No stored verdict or live release/file action claimed. Next: remove
adaptations after owning-header fixes, and recover the ending form's
initial text and bitmap setup.

## 2026-11-13: ending form's initial text

**Reproduced candidate:** `DATWIN.Proc4_3AAD`, native `4:0x3AAD`,
152 bytes; reference/profile as above. The two-Word placeholder becomes
one Pointer with unchanged four-byte cleanup. First draws normal button
6/4 text from rows 3/4, then draws text rows 1/2 at the observed rectangle
2/3 positions, colors 1/7 and widths. Rectangle 2 adds the native one
pixel to Y; rectangle 3 does not. All record/string views borrow the
existing storage and established minimum extents. No current external
Pascal caller requires conversion.

Local painter 3603 (121B) and GFX renderer 6:23D3 (1,413B) have complete
prior reviews and established interfaces. Explicit receiver forwarding
retains native LES/push-ES/DI; direct image-field argument pushes and
constant-row address folding also reproduce the native form.
`uv run --frozen rebrew build delphi .scratch/3aad/PROGRAM.DPR
--output .scratch/3aad/PROGRAM.EXE --map .scratch/3aad/PROGRAM.MAP
--work-dir .scratch/3aad/dcc-work --dcc-args='-$S-'`: 152B,
56/56 shapes, F1 1.00, 112/152 raw bytes; only existing data/row addresses
and the four verified call operands differ. Locked whole build and 51
existing recovered-form tests pass. Receipts:
`.scratch/3aad-identity.json`, `.scratch/3aad-build.log`.
No stored verdict or live text-layout agreement claimed. Data contents
and raw-link placement remain unverified. Next: the owning form-show
callback, including bitmap construction and file names.

## 2026-11-13: ending form setup and bitmap lifetime

**Reproduced caller candidate with a library gap:** `TEndeform.FormShow`,
native `4:0x3B5F`, 422 bytes; reference/profile as above. Disables the
main timer, calls DATEN.Proc2_2970(3), enables Self, centers using the
native signed sixteen-bit division, and sizes the form and existing
image from the first rectangle maxima plus one. Creates two actual
TBitmap instances in the existing $6616/$661A cells and loads
`Exitform.BMP`/`BilButPr.BMP` from the borrowed root path. Copies the
background bitmap into the image, draws 3AAD's labels and refreshes.
The recovered FormHide handler already releases these same objects.
No assets, substitute receiver or extra storage owner is introduced.

Read the complete native DATEN prelude (2:2970, 92B): one physical Word,
low-byte selector, snapshot/disable other form Enabled fields. The
reconstructed external body remains a stub. Complete native Enabled
setter (42B), Width setter (34B), and TBitmap constructor (91B) were
compared to the probe outside address operands. Constructor class-name
pointers identify TBitmap in both images. Two thirteen-byte Pascal
filename literals are identical. Native stack frame $104 and eight-byte
callback cleanup are retained.

`uv run --frozen rebrew build delphi .scratch/3b5f/PROGRAM.DPR
--output .scratch/3b5f/PROGRAM.EXE --map .scratch/3b5f/PROGRAM.MAP
--work-dir .scratch/3b5f/dcc-work --dcc-args='-$S-'`: caller 422B,
165/165 shapes, F1 1.00, 288/422 raw bytes; only existing data, verified
code/string addresses and call operands differ. Locked whole build and
51 existing recovered-form tests pass. Receipts:
`.scratch/3b5f-identity.json`, `.scratch/3b5f-audit.py`,
`.scratch/3b5f-build.log`. No stored verdict claimed.

**Concrete library wall:** virtual slot $30 resolves to native 28:3E42
and compiled 2:38FC, the complete 92-byte file routine. At method +$0A,
its stream-open mode is native $40 versus compiled $00. This is a real
non-address difference, not a relocation. Other differences are address
operands, including its finally machinery. The caller reproduces the
original drawing behavior for uncontended bitmap files, but identical
file-sharing behavior and helper bytes are not established. The stock
library was not patched and no replacement class/VMT was installed.
Next: resolve that provider difference within the toolchain's ownership
rules before claiming whole-game or bitmap file-sharing parity.

## 2026-11-13: animation coordinate projection in four orientations

**Reproduced candidate:** near `ANIM.Proc17_30BA`, native
`17:0x30BA`, 878 bytes; reference/profile as in the animation records.
Its complete body has no callees. Two far var Integer outputs occupy
[bp+$0A]/[bp+6], with the slot Word at [bp+4] and ten-byte near cleanup.
Preserves orientation order 0/2/3/1, every intermediate shared coordinate
write, the 40-byte slot stride, signed division and parity corrections.
No output or shared coordinate is written for other orientation values,
as in native. All cells and slot fields use existing canonical storage.

The first probe mixed signed output arithmetic with the Word parity
cell and DCC promoted four expressions to LongInt: 906B/304 instructions,
F1 0.945946. Casting that cell to Integer before the shifts restores the
native sixteen-bit operations. No temporary/cache variable or factored
helper is introduced. Current Pascal source has no callers requiring
conversion; the native renderer's physical var contract is now available.

`uv run --frozen rebrew build delphi .scratch/30ba/PROGRAM.DPR
--output .scratch/30ba/PROGRAM.EXE --map .scratch/30ba/PROGRAM.MAP
--work-dir .scratch/30ba/dcc-work --dcc-args='-$S-'`: final 878B,
288/288 shapes, F1 1.00, 692/878 raw bytes. Every difference is a direct
DS displacement; all arithmetic, branch bytes, output field widths and
near cleanup agree. Locked whole build and 51 existing recovered-form
tests pass; the complete-body assertion checks all four paths. Receipts:
`.scratch/30ba-identity.json`, `.scratch/30ba-signed-probe.log`,
`.scratch/30ba-build.log`. No stored verdict or live projection agreement
claimed. Slot/context initialization and raw-link placement remain
unverified. Next: the renderer that consumes the projected coordinates.

At revision 08542e3, `make check` runs 165 tests: the same seven native
clean-baseline failures plus frozen status freshness, one skip, and no
new failure. Ruff passes. Import comparison still matches the clean
baseline's twelve module entries and 224 ordinal imports, with no extra
reference imports; seventeen reference ordinals remain absent. Receipts:
`.scratch/g03-check-46.log`, `.scratch/g03-import-46.json`.

## 2026-11-13: bind animation terrain wrapper to its actual callees

**Candidate repair with measured gap:** `ANIM.Proc17_4C27`, native
`17:0x4C27`, 46 bytes; reference/profile as above. The previous body
called unresolved Far1AB3 and a zero-return StubFFFF75E. Full native
callee reads instead establish GFX 6:1F93 (47B, inclusive signed bounds)
and DARSTELL 10:075E (179B, orientation-dependent Byte grid read). The
second returns AL and cleans four argument bytes. Source now calls the
actual bounds function and actual terrain symbol; the unused local zero
reader is removed. MAP's unrelated support definition is unchanged.

DARSTELL's current canonical header still declares a procedure. A local
function-pointer view preserves its proven Word/Word/Byte-return ABI
without changing that unit or inventing a replacement provider. The
source comment states when to remove the view. Its four-byte stack slot
changes the frame from two to six bytes and adds four setup instructions;
the indirect call replaces the native direct call. Both arms retain the
native result byte at [bp-1] and four-byte far cleanup.

`uv run --frozen rebrew build delphi .scratch/4c27/PROGRAM.DPR
--output .scratch/4c27/PROGRAM.EXE --map .scratch/4c27/PROGRAM.MAP
--work-dir .scratch/4c27/dcc-work --dcc-args='-$S-'`: actual 56B/19
instructions versus native 46B/15, F1 0.7647058824. No raw match claimed.
The real bindings are preferred to a matching call shape with no-op
providers. Locked whole build and 51 existing recovered-form tests pass.
Receipts: `.scratch/4c27-actual.json`, `.scratch/4c27-build.log`.
No stored verdict or live terrain read claimed; the external reader body
is still unrecovered. Next: correct that owning header and remeasure,
while recovering the caller with these established physical contracts.

## 2026-11-13: animation sprite capture and registration

**Reproduced caller candidate:** `ANIM.Proc17_3496`, native
`17:0x3496`, 657 body bytes plus the preceding 110-byte case table.
Reference/profile as above. Captures the backing/main-image canvas
handles, reads four Words from the evidenced 22-byte sprite rows,
selects terrain handling by the native type table, projects the slot,
updates its saved rectangle/flag, copies the pixels, applies the native
1000/2000 sort offsets and registers indices greater than $23. The
reserved first four local bytes retain X/Y at [bp-6]/[bp-8] and frame 8.

The 40-byte slot view names only observed fields; its 1601-row extent
comes from the existing $FA28 allocation. The 683-row sprite extent
comes from $3AB2/22. Height lookup is a nineteen-Integer borrowed view at
DS $AC; its contents are not inferred from encoded DGROUP. Other views
lie inside existing MAP spans. No storage owner is added. Read complete
GFX 6:1FDB (178B, Byte result), local 17:4C27 (46B, Byte result), and
existing kind/projection/append helpers. The terrain reader's actual
external binding and remaining header adaptation were resolved separately.

An initial range-label spelling made DCC emit a branch tree (680B/220
instructions, F1 0.946136). Explicit labels produce the original 55-word
jump table. Each table target is checked against the corresponding body
instruction, independently of its relocated offset. Command:
`uv run --frozen rebrew build delphi .scratch/3496/PROGRAM.DPR
--output .scratch/3496/PROGRAM.EXE --map .scratch/3496/PROGRAM.MAP
--work-dir .scratch/3496/dcc-work --dcc-args='-$S-'`.
Final body: 657B, 207/207 shapes, F1 1.00, 497/657 raw bytes; differences
are existing data/row, cursor/table addresses and direct-call operands.
All 55 case destinations agree. Locked full build and 51 existing
recovered-form tests pass. Receipts: `.scratch/3496-identity.json`,
`.scratch/3496-code-cases.json`, `.scratch/3496-build.log`.
No stored verdict or live sprite capture claimed. The terrain reader's
external body, initialized data values and raw-link placement remain
unverified. Next: adjacent slot movement and refresh callers.

## 2026-11-13 - DATWIN 4:0787 origin and overview refresh

Recovered signed X minus ten/Y origin stores, overview suspend/resume,
main coordinate recalculation, local update, redraw and overview image
Refresh. Two Integers plus one Pointer preserve native retf 8; no source
callers require migration. Existing MAP roots and non-owning state/image
views supply every operand. Complete callees 23:1485 (127B), 4:074D
(58B), 4:05A7 (213B), 10:2700 (14B), 23:1349 (316B), 29:22C6 (19B)
were read; the VCL Refresh body was previously verified raw-identical.

Isolated Delphi probe `.scratch/0787/PROGRAM.DPR`: 85B, all 31 instruction
shapes, 51/85 raw bytes. Strict comparison permits only absolute DS and
resolved direct-call operands; no other differences. Receipt:
`.scratch/0787-identity.json`. Locked whole-program build, NE comparison
and 51 recovered-form checks run before committing. No raw match or live
redraw behavior claimed; dependent game bodies still need reconstruction.

## 2026-11-13 - DATWIN 4:0C8B vertical background restore

Recovered two canvas handles and SRCCOPY of a 16 by 20 rectangle at the
current vertical scrollbar position. DS $601A is a borrowed Pointer in
MAP.Pad5FE4[$36]; destination is the existing state image at $188.
No new storage or API declaration. The public Pointer signature and all
three source callers remain unchanged. Complete 4:0B38 (188B) confirms
LongInt result; explicit Integer casts reproduce the native low-word
arguments. The bitmap/image Canvas and Handle bodies and BitBlt import
were established in the 4:34CA audit; that evidence is reused.

Isolated probe `.scratch/0c8b/PROGRAM.DPR`: 108B, 43/43 shapes,
80/108 raw bytes, only DS and direct-call operands differ. Strict receipt:
`.scratch/0c8b-identity.json`. Locked full build/NE compare and 51 existing
recovered-form tests pass. No raw verdict or live scrollbar check claimed.

## 2026-11-13 - DATWIN 4:1413 horizontal background restore

Recovered the horizontal counterpart: existing bitmap cell DS $601E
(MAP.Pad5FE4[$3A]), state image $18C, two evaluations of 4:12C0's
LongInt position truncated to Integer, and 20 by 16 SRCCOPY. All public
callers retain the Pointer ABI. Complete 4:12C0 is 188B; canvas/import
identities reuse the earlier complete library audit. No initialized
DGROUP contents were interpreted or new storage created.

Isolated `.scratch/1413/PROGRAM.DPR`: 108B, 43/43 shapes, 80/108 raw
bytes; strict DS/call-only comparison passes (`1413-identity.json`).
Locked build/NE comparison and 51 recovered-form tests pass before
commit. No raw-match verdict or live scrollbar rendering claimed.

## 2026-11-13 - DATWIN 4:0BF4 vertical thumb painter

Recovered the two 16 by 20 thumb passes (SRCAND then SRCINVERT), source
origins (0,16)/(16,16), and final image Refresh. Existing bitmap cell
$6016 is MAP.Pad5FE4[$32], image is state $188. Canonical var state ABI
and callers stay intact; both position evaluations deliberately remain.
Complete position getter is 188B; correct the two preceding extent notes
accordingly. VCL canvas/handle/refresh and GDI identities reuse the
complete audits already recorded; no data values or replacement owners.

Isolated `.scratch/0bf4/PROGRAM.DPR`: 151B, 59/59 shapes, 117/151 raw
bytes; strict comparison permits DS/direct-call operands only. Locked
full build/NE comparison and 51 recovered-form tests pass before commit.
Receipt: `.scratch/0bf4-identity.json`. No raw-match or live drawing claim.

## 2026-11-13 - DATWIN 4:137C horizontal thumb painter

Recovered horizontal SRCAND/SRCINVERT passes, 20 by 16 pixels, source
origins (0,0)/(20,0), and image Refresh. Bitmap $6016 reuses the same
MAP owner as 4:0BF4; image is state $18C. Both native low-word position
calls and canonical var state ABI are retained. Complete 4:12C0 and
previous bitmap/canvas/refresh/import audits establish every callee.

Isolated `.scratch/137c/PROGRAM.DPR`: 151B, 59/59 shapes, 117/151 raw
bytes; only DS/direct-call operands differ (`137c-identity.json`).
Locked full build/NE comparison and 51 recovered-form tests pass before
commit. No raw verdict or live drawing claim.

## 2026-11-13 - DATWIN 4:05A7 orientation scrollbar update

Recovered parity-dependent origin recalculation, both background restores,
four coordinate orientations, and both thumb painters. All six callees'
complete native bodies are reviewed. Existing source callers in DATWIN
and UEBERMAP retain the Pointer ABI. DS $133E is a Byte use at interior
$74 of the existing PadData1200_00CA span; no encoded contents are treated
as logical initialization evidence. State fields retain their signed
Integer widths and unsupported orientation values only skip assignments.

Pointer dereference spelling produced 262B/83 instructions, F1 .8933333;
a typed pointer formal produced the same result. A with block reduces
that to 220B/68 vs native213B/67, F1 .9037037037, retaining a four-byte
local receiver cache. The native has no frame allocation. Keep this
behaviorally equivalent version and the explicit shortcut until caller
contracts permit a canonical var state formal. No other unit is edited.

Audit `.scratch/05a7-audit.py` accounts only for the cache setup/access,
DS/direct-call addresses, and adjusted branch offsets: all nine branch
destinations and every other operand agree. `.scratch/05a7-identity.json`
records the gap. Locked full build/NE comparison and 51 recovered-form
checks pass before commit. No raw match or live orientation check claimed.

## 2026-11-13 - DATWIN 4:0A55 vertical scrollbar sizing

Recovered Left/Top/Width/Height setters on MAP.P6532's image $188,
then capture that image's entire client bitmap from the existing $601A
bitmap. The supplied receiver selects the destination canvas and dimensions;
keep its repeated loads. Four Integers plus Pointer preserve retf 12;
no current source callers require migration. All four complete setters
and the bitmap/image canvas, Handle and BitBlt bindings were previously
verified; no replacement storage or API was introduced.

Probe `.scratch/0a55/PROGRAM.DPR`: 186B, 63/63 shapes, 142/186 raw
bytes; strict DS/direct-call-only comparison passes (`0a55-identity.json`).
Locked build/NE comparison and 51 recovered-form tests pass before commit.
No raw-match verdict or live resizing claim.

## 2026-11-13 - DATWIN 4:11DD horizontal scrollbar sizing

Recovered the four geometry setters on the main image $18C and a full
background copy from existing bitmap $601E. Supplied receiver still owns
the destination image/dimensions. Four Integers plus Pointer preserve
native retf 12, with no current source caller changes. Complete setter,
canvas/handle and BitBlt evidence is shared with 4:0A55.

Probe `.scratch/11dd/PROGRAM.DPR`: 186B, 63/63 shapes, 142/186 raw
bytes; only DS and direct-call operands differ (`11dd-identity.json`).
Locked build/NE comparison and 51 recovered-form tests pass before commit.
No raw-match verdict or live resizing claim.

## 2026-11-13 - DATWIN near 4:1C79 indexed control layout

Recovered four setters from ten-byte rows at DS $1572, followed by
Show for row word zero and Hide otherwise. Pointer plus signed row Index
preserve the private near ret 6 ABI. Native 4:1CE9's constant indices
reach row ten, bounding an eleven-row borrowed view wholly inside the
existing Data1400 span. Contents remain unverified pending DGROUP
expansion; no initialized values or second storage owner are introduced.

Complete native Controls.Show 29:226B is 58B (parent notification plus
visibility True), Hide 29:2258 is 19B (visibility False), and shared
SetVisible 29:1C77 is 65B. All three compiled bodies agree outside calls:
54/58, 15/19 and 53/65 raw bytes. Their compiled Show/Hide edges resolve
to the same actual setter. Four geometry setters reuse earlier raw audits.
Receipt: `.scratch/1c79-library-identity.json`.

Isolated private near probe `.scratch/1c79/PROGRAM.DPR`: 112B, 40/40
shapes, 78/112 raw bytes; only row-base displacements and calls differ.
Locked full build/NE comparison and 51 recovered-form checks pass before
commit. No raw-match verdict or live layout claim. Next: 4:1CE9 caller.

## 2026-11-13 - DATWIN 4:1CE9 main geometry

Recovered main Width and signed screen centering, six private near layout
calls (rows 2,4,5,6,8,10), and both scrollbar sizing/capture calls (rows
7,9). Pointer formal preserves native retf 4, including current 4:2501
caller. Borrowed component fields and eleven ten-byte rows reuse existing
MAP/Data1400 storage. Complete setters and all three local callees were
resolved before this caller; no encoded DGROUP values are interpreted.

The native inventory extent includes the following thirteen-byte
menulei3.bmp literal. Compare the actual body only: 253B/85 instructions,
not 266B. Probe `.scratch/1ce9/PROGRAM.DPR` matches all 85 shapes and
187/253 raw bytes; only DS and near/far call operands differ. Receipt:
`.scratch/1ce9-identity.json`. Locked full build/NE comparison and 51
recovered-form tests pass before commit. No raw match or live layout claim.

## 2026-11-13 - DATWIN 4:1B31 main image mouse release

Recovered Shift-empty normalization of state $407, cursor reset, mode16
left-button MENU action and mode22 compass refresh gated by Byte $64B8.
The gate is an interior Byte of existing MAP.Pad645A[$5E]; no storage
created. The real MENU 16:31ED body was read completely (41B, no args),
as was Controls.SetCursor 29:1F66 (42B, field $3C, retf6). Existing local
4:050B is a Pointer wrapper around the actual KOMPASS symbol. Physical
mouse-event argument order and all current bindings remain unchanged.

Probe `.scratch/1b31/PROGRAM.DPR`: 93B, 32/32 shapes, 77/93 raw bytes;
only DS/direct-call operands differ (`1b31-identity.json`). This also
checks all branches and field offsets without masking them. Locked full
build/NE comparison and 51 recovered-form tests pass before commit.
No raw verdict or live mouse interaction claimed. The broader checkpoint
at cc38701 was interrupted after forty tests; it is not reported as passed.

## 2026-11-13 - ANIM initialized storage integration dependency

Concrete shared blocker: the pinned extractor emits only the 11,641-byte
encoded DGROUP stream. Extent-only expansion establishes 19,074 logical
initialized bytes. The existing generated DATAVAL has no source allocation
covering logical DS $33F0, $34E0, $3C2E or $3C42. Those addresses are inside
the logical initialized extent, so adding zero-initialized ANIM globals or
views past the end of an unrelated declaration would change behavior and
create competing owners after the loader fix. G04 owns that fix; this lane
must wait for its integration and regeneration, not patch the loader.
No values are inferred from the encoded bytes.

Reviewed procedures and resolved work:

- 17:0002 (10B): leaf, no callees; clears Byte at $3C42.
- 17:4C55 (451B): slot/sprite fields and row strides resolved. Reads Word
  orientation rows at $33F0 (stride16) and Word remapping rows at $34E0
  (stride80). Its only callee, THINTERG 0:3E0D, was read completely (68B):
  signed interior coordinate checks, Byte map read/Integer result, fallback2,
  retf4. This is not a missing-callee-signature blocker.
- 17:4F4F (1031B): leaf Boolean result, two Word indices plus six Byte
  comparisons in sixteen physical argument bytes. Direction records are
  paired Words, stride4, at $3C2E/$3C30. The shared five-record extent is
  independently established by the following twenty-byte save/load span.
- 17:6CBA (557B): leaf; kind $22/$23/$24, six-byte frame entries in
  ninety-six-byte rows, Word direction remapping at $33F0, sprite index
  and signed half-width/height offsets. No unresolved callee.
- 17:6EE7 (452B): leaf; kind $20/$21, same $33F0 and six-byte frame views,
  signed half dimensions evaluated inline. No unresolved callee.
- 17:8950 and 17:8A07: eight buffer transfers, beginning with the complete
  twenty-byte $3C2E direction object, then four heap blocks and three Words.
  Actual System entry $0CBE writes, $0CB7 reads. Both entry sequences and
  their shared $0CC3..$0D1E body were read, including the $0C72 file guard:
  file var, untyped buffer var, Word count, optional far result pointer,
  retf14. DOS AH=$40/$3F and nil result semantics prove the signatures.
  Existing heap/Word owners are known; the first initialized object alone
  prevents a correct source binding. No fake file helper is introduced.

Receipts remain in ignored `.scratch/17-*.asm`,
`.scratch/4c55-final-callee.asm`, and
`.scratch/8950-block-io-shared.asm`. No body, byte score or stored verdict
is claimed for these seven stubs. Resume by integrating the loader fix,
regenerating the single DATAVAL owner, then using borrowed views at the
logical offsets and repeating the normal build/measurement loop.

## 2026-11-13 - DATWIN 4:10B6 vertical scrollbar release

Recovered independent lower/upper arrow restoration from the existing
$601A bitmap, two flag clears/Refresh calls, unconditional drag clear
and LongInt timer Tag reset. Canonical private byte array begins at
$1B8, so indices $19/$18/$15 retain fields $1D1/$1D0/$1CD without extra
receiver reloads. Timer receiver is the existing MAP.P6532 field $190;
Tag's two stores are $0C/$0E. All canvas/handle/GDI/Refresh callees reuse
the complete library audits. No new storage or message call is added.

Probe `.scratch/10b6/PROGRAM.DPR`: 295B, 101/101 shapes, 245/295 raw
bytes; strict DS/direct-call-only comparison passes (`10b6-identity.json`).
Locked build/NE comparison and 51 recovered-form checks pass before commit.
The c7c4b98 import audit retains the baseline twelve module entries and
224 ordinal pairs, no additions; seventeen reference imports remain
missing. Receipt: `.scratch/g03-import-60.json`, using declared relocation
records rather than encoded data offsets. The full checkpoint was again
interrupted before completion; its partial eight failures are not a passed
run. No raw verdict or live scrollbar interaction claimed.

## 2026-11-13 - DATWIN 4:181F horizontal scrollbar release

Recovered the two independent 16-pixel arrow restores from existing
bitmap $601E, clears of $1CF/$1CE, unconditional $1CC drag clear and
LongInt timer Tag zero. Direct private byte-array indices $17/$16/$14
preserve native field offsets without a receiver temporary. Width-based
source/destination positions and the original two-word HDC frame stay
intact. Existing bitmap/image Canvas, Handle, BitBlt and Refresh audits
establish every call; no global owner or external declaration is added.

Probe `.scratch/181f/PROGRAM.DPR`: 295B, 101/101 shapes, 245/295 raw
bytes; strict DS/call-only comparison passes (`181f-identity.json`).
Locked whole-program build/NE comparison and 51 recovered-form checks
pass before commit. No raw verdict or live mouse interaction claimed.

## 2026-11-13 - DATWIN 4:0D92 vertical scrollbar press

Recovered exact Shift=[ssLeft] gate, upper/lower arrow drawing and flags,
unit/page movement, repeat Tags 1/4/2/3 and thumb grab state. Page steps
are sixteen; comparisons against the LongInt position retain signed
promotion. The grab offset truncates the LongInt difference to Integer,
then the previous drag coordinate stores an Integer subtraction widened
to LongInt. Private-array views preserve fields $1BA/$1C8 and $1CD.

Up/down bitmap cells $6022/$6026 borrow existing Pad5FE4[$3E]/[$42].
The position getter 4:0B38 (188B) and delta wrapper 4:0CF7 were read in
full; direct Canvas/Handle/GDI/Refresh calls reuse their complete audits.
All physical mouse-event parameters and the two-Word HDC frame remain.

Probe `.scratch/0d92/PROGRAM.DPR`: 528B, 182/182 shapes, 444/528 raw
bytes; strict comparison leaves only DS/call operands different
(`0d92-identity.json`). All flags, arithmetic, field offsets and branch
bytes are checked without masking. Locked build/NE comparison and 51
recovered-form checks pass before commit. No raw verdict or live dragging
claimed; existing delta-wrapper dependencies still limit live behavior.

## 2026-11-13 - DATWIN 4:0FA2 vertical scrollbar drag

Recovered held-left/drag-flag/interior guards, signed LongInt position
clamp, scaled movement with Integer subtractions before widening, and
previous-position update. Native denominator is Height minus48; midpoint
is Integer (Height minus47) div2. Preserve these separate widths and the
single four-byte LongInt local. Private views retain fields $1BA, $1BC,
$1BE and shared $1C8; no receiver cache or new storage is introduced.

Complete System multiply 33:14A4 (61B) and signed divide 33:14E1 (166B)
were read, including their CPU dispatch, fallback arithmetic and divide
error branch. Existing 4:0CF7 is the actual delta callee. No CPU flag
contents are inferred from encoded DGROUP.

Probe `.scratch/0fa2/PROGRAM.DPR`: 276B, 96/96 shapes, 264/276 raw
bytes. Every non-call byte agrees; the twelve differences are confined
to the three direct-call operands (`0fa2-identity.json`). Locked full
build/NE comparison and 51 recovered-form checks pass before commit.
No raw verdict or live dragging claimed; the shared delta dependency
still requires its remaining movement implementation.

## 2026-11-13 - DATWIN 4:172A horizontal scrollbar drag

Recovered left-held/interior/drag guards, Integer position clamp and
LongInt scaled movement through 4:147F. Unlike 4:0FA2, the local position
is Integer at [bp-2]; an unused Word preserves the native four-byte frame.
Widen the local only when subtracting shared previous position $1C8.
Width-minus48 denominator and Integer midpoint division remain native.
Private views preserve $1B8/$1C2/$1C4 and $1C8, without new storage.

Complete 4:147F and System arithmetic bodies were reviewed; the latter
are the same multiply/divide providers established for 4:0FA2. Probe
`.scratch/172a/PROGRAM.DPR`: 245B, 84/84 shapes, 233/245 raw bytes.
Every non-call byte agrees; the three actual call operands account for
all twelve differences (`172a-identity.json`). Locked full build/NE
comparison and 51 recovered-form checks pass before commit. No raw
verdict or live dragging claimed; remaining shared movement dependencies
still limit live behavior.

## 2026-11-13 - DATWIN 4:151A horizontal scrollbar press

Recovered exact left-Shift gate, left/right arrow blits, unit/page deltas,
repeat Tags 5/8/6/7 and thumb grab state. Horizontal page steps are
18, not the vertical sixteen. Existing MAP.G602A/G602E own the two arrow
bitmap pointers; private-array views retain flags $1CE/$1CF/$1CC,
Integer grab offset $1B8 and shared LongInt previous coordinate $1C8.
No globals or external declarations are added.

Complete 4:12C0/4:147F and the existing VCL/GDI bodies establish the
callees. Probe `.scratch/151a/PROGRAM.DPR`: 528B, 182/182 shapes,
444/528 raw bytes; strict DS/direct-call-only comparison passes
(`151a-identity.json`). All signed comparisons, page-step literals,
flags, field offsets and branch bytes remain unmasked. Locked full
build/NE comparison and 51 recovered-form checks pass before commit.
No raw verdict or live interaction claimed; the shared movement callee
is the next independent reconstruction.

## 2026-11-13 - ANIM 17:6C8B reserved-slot reset repair

The existing reset used MAP.TSlot22B.B18: two Words plus twenty padding
bytes place that field at $18. Native 17:6C8B explicitly writes Byte $17
for reserved indices0..35. Reuse ANIM's existing forty-byte TSlotW17
view and its B17 field, preserving stride, Word loop index and both
counter clears. No other storage/type definition changes and no public
ABI changes. There are no current source callers; the measured 4:07DC
movement reconstruction will introduce the actual reset dependency.

Probe `.scratch/6c8b/PROGRAM.DPR`: 47B, 17/17 shapes, 41/47 raw bytes.
Only three DS displacements differ; the field displacement $17 is checked
without masking (`6c8b-identity.json`). This is a field-identity repair,
not a shape-only score improvement. Locked build/NE comparison and 51
recovered-form checks pass before commit. No raw verdict or live reserved
sprite reset claimed.

## 2026-11-13 - ANIM 17:7FB1 redraw refresh bindings

Replaced the two empty Far8062/StubFFFF22C6 calls with the inherited
TControl.Refresh method on the actual main TImage at $184. All other
redraw gates and game calls stay native. Source-wide caller review found
no other users of these two local placeholders, so remove their unused
exports/definitions. No shim or new object is introduced.

The complete 181B/53-instruction native body was read. Both encoded call
sites resolve through complete NE chains to 29:22C6. Both probe calls
resolve to one compiled Refresh whose entire 19 bytes equal the native
body without masking (`7fb1-refresh-identity.json`). Probe
`.scratch/7fb1/PROGRAM.DPR`: 181B, 53/53 shapes, 111/181 raw bytes;
strict comparison permits DS and proven direct near/far call operands
only (`7fb1-identity.json`). Locked build/NE comparison and 51 recovered-
form checks pass before commit. No raw caller verdict or live redraw
claimed; the larger 17:7A14 population body still needs reconstruction.

## 2026-11-13 - DATWIN 4:07DC oriented map movement

Recovered all four signed coordinate transforms, orientation-specific
bounds, native max-then-min clamp calls, origin recomputation and map
shift. Reset reserved animation kinds before the case and run the actual
animation redraw afterwards, including unsupported orientation values.
Complete ANIM 6C8B (47B), ANIM 7FB1 (181B), DARSTELL 0144 (1562B), local
0697 and the max/min bodies establish all six callee identities and the
physical eight-byte argument contract. The two ANIM dependencies were
repaired separately before this caller; DARSTELL's source body remains
outside this lane and incomplete.

Use two Integers plus var TState4. Source-wide review found only three
callers, all in DATWIN; update their record-address expressions together.
The two live scrollbar callers are checked against the preceding full
image with all non-address bytes preserved and their new call targets
resolved to this complete 633B body. The keyboard helper is currently
unlinked because its parent is still empty; an isolated before/after
probe checks that caller separately, retaining its existing 109B/38
instructions and explicit SS-frame limitation.

Probe `.scratch/07dc/PROGRAM.DPR`: 633B, 234/234 shapes, 527/633 raw
bytes; only the mode DS displacement and direct-call operands differ
(`07dc-identity.json`). Caller receipts: `07dc-callers-after.json` and
`07dc-parent-identity.json`. Locked full build/NE comparison, caller checks
and 51 recovered-form tests pass before commit. No raw verdict or live
scrolling claimed; map shift and population implementations still limit
end-to-end behavior.

## 2026-11-13 - DATWIN genuine empty bodies and code tails

Five remaining empty declarations are native no-ops; retain their empty
Pascal bodies rather than adding statements to change source counts:

- 4:0549 (0x00040549), InselboxOkbuttonClick: seven stored bytes, retf8.
- 4:0558 (0x00040558), GlobalboxOkbuttonClick: seven stored bytes, retf8.
- 4:055F (0x0004055F): seven stored bytes, retf4.
- 4:3F47 (0x00043F47): seven stored bytes, retf4.
- 4:3F4E (0x00043F4E): six stored bytes plus one zero-filled byte,
  retf4. Its existing two-Word Pascal declaration already matches.

The complete raw no-op compiler bodies from the existing caller probe
match all seven logical bytes at each address without operand masking.
Four have 7/7 stored bytes equal; the final routine has 6/6 stored bytes
plus the evidenced zero-filled high immediate byte. DATWIN's segment has
length16212 and min-allocation16213. The raw decoder stops at LEAVE when
it cannot decode the partial RETF immediate, so the shorter catalog span
is not evidence of a missing return. ANIM similarly stores length35517
with min-allocation35518; its final read wrapper's logical RETF4 completes
at the zero-filled tail. No loader or inventory is patched in this lane.
Receipt: `.scratch/noop-identity.json`. No linked-function verdict is
claimed for these already-correct no-ops.

The full checkpoint at 168a21b completed: Ruff passes, 165 tests ran in
33.644s, eight failure identities exactly equal the prior completed
checkpoint, one skip. The eight are the seven independently established
native baseline failures plus frozen-status freshness. Import audit has
the same twelve module entries/224 ordinal pairs, no additions; seventeen
reference imports remain absent. Receipts: `.scratch/g03-check-69.log`,
`.scratch/g03-check-69-identity.json`, `.scratch/g03-import-69.json`.

## 2026-11-13 - DATWIN 4:1984 main image press

Recovered Shift-empty state normalization, mouse-coordinate stores,
left/double-left dispatch, compass flag updates, centered right-button
movement and default cursor reset. Right movement stores signed screen
center coordinates in the two Integer views of $1D2/$1D4, then preserves
native negation-before-addition and divisions by32/18. Existing overview
brackets, image Refresh, var-state movement and scrollbar update use
established receivers and physical event arguments. No new storage.

Complete AUKTION 5:3DD0 (106B, no args) and MENU 16:3195 (88B, no args)
were read and resolved through full NE chains. The MENU call is unqualified
to avoid inherited TForm.Menu shadowing the unit. Cursor, overview and
local movement/compass callees reuse their complete audits. The four-byte
TPoint local retains the native frame.

Probe `.scratch/1984/PROGRAM.DPR`: 354B, 119/119 shapes, 290/354 raw
bytes; strict DS/direct-call-only comparison passes (`1984-identity.json`).
Locked full build/NE comparison and 51 recovered-form checks pass before
commit. No raw verdict or live interaction claimed; external dispatch,
map shift and population source bodies still limit end-to-end behavior.

The 4:1984 integration also consolidates 4:04BC's two unused Word formals
into one unused Pointer receiver. Both new source calls are in DATWIN;
no other source callers exist. Native 4:04BC does not read those four
argument bytes and still retf4. Its existing body/frame and known compass
header gap are unaffected; this is a declaration binding, not another
reconstructed body or byte-match claim.

The final linked 4:1984 body independently confirms the same 354B/119
instructions and 290/354 raw bytes. Both compass call sites resolve to
one 83B callee that retf4 and never reads its formal arguments, validating
the receiver-declaration consolidation. Receipts:
`.scratch/1984-full-identity.json`, `.scratch/1984-callee-identity.json`.

## 2026-11-13 - DATWIN 4:2D4C compiler static link

Moved the keyboard movement helper into THauptschirm.FormKeyDown's local
declarations. Keep its single source-body row and managed identity; the
generator emits that row once in its owning method, with no standalone
unit definition/interface declaration. Metadata still reads the same
row. The keyboard parent itself remains an empty stub, with its native
reserved Word declared; no parent-body completion is claimed here.

Two visible Integer arguments plus the compiler's hidden BP Word retain
native near ret6. Captured actual Self supplies the $407 guard and movement
receiver, removing the explicit Ptr(SSeg,...) view/cache. This supersedes
the earlier 109B/38-instruction workaround and its fifteen-byte gap.
All map, Refresh and local callees were already resolved.

Probe `.scratch/2d4c-nested/PROGRAM.DPR`: 94B, 33/33 shapes, 68/94 raw
bytes; strict DS/direct-call-only comparison passes
(`2d4c-nested-identity.json`). The generation regression checks that the
helper is emitted exactly once inside its parent and keeps the actual
receiver. Locked full build/NE comparison and 51 recovered-form checks
pass before commit. No raw verdict or live keyboard interaction claimed.
Next migrate the other two existing keyboard helpers, then their parent.

## 2026-11-13 - DATWIN 4:2D31 nested direction helper

Moved the existing direction wrapper into the keyboard handler. Its Byte
value and compiler-supplied BP Word retain native near ret4; the old second
visible Word was only the emulated static link. Keep the existing actual
DATEN/KOMPASS bindings and explicit header-adaptation shortcut. No new
callee, storage or source definition is introduced.

Nested probe `.scratch/2d31-nested/PROGRAM.DPR`: 33B/13 instructions vs
native27B/11, F1 .9166667, unchanged from the prior best body. The six-byte
gap is exactly XOR AH,AH for DATEN's current Word argument and the second
LES needed by KOMPASS's two-Word receiver header. Removing only those two
accounted instructions leaves every non-address operand identical to the
native body. Receipt: `.scratch/2d31-nested-identity.json`; audit:
`.scratch/nested-key-measure.py`. The logical Byte parameter also avoids
unnecessary widening in its future keyboard caller.

Locked full build/NE comparison and 51 recovered-form checks pass before
commit. No raw match or live rotation claimed. Restore the canonical
external Byte/Pointer declarations at integration to remove the gap;
the keyboard parent remains unfinished in this commit.

## 2026-11-13 - DATWIN 4:2DAA nested mode helper

Moved the existing mode wrapper under the keyboard method with one Byte
argument and the implicit BP Word, preserving native near ret4. The Byte
store, saved callback pointer, nil/message-pump/restore sequence and
actual DATEN redraw call remain unchanged. The helper retains one source
row/managed identity; the generator emits all three keyboard helpers in
native order only inside their owner. The parent body is still a stub.

Nested probe `.scratch/2daa-nested/PROGRAM.DPR`: 95B, 27/27 shapes,
77/95 raw bytes; strict DS/direct-call comparison passes
(`2daa-nested-identity.json`, `.scratch/nested-key-measure.py`). Complete
Application.ProcessMessages and DATEN 2:2C8B bodies were already reviewed.
Locked full build/NE comparison and 51 recovered-form checks pass before
commit. No raw verdict or live mode change claimed. Next implement the
parent against these now-correct static-link contracts.

## 2026-11-13 - DATWIN 4:2E09 main keyboard dispatch

Recovered the published keyboard method with its native two-byte frame,
three compiler-nested helpers, complete modifier/key ladders, direction
banks and debug arms. Direction banks are four-byte views of the existing
eight-byte Pair007E owner; the debug flag is Pair006E[1]. No iterated-data
contents or new storage were inferred. Timer adjustments preserve Word
wrap before widening and the native signed maximum/minimum calls.
The existing addressless Proc4_2E09 dispatcher forwards to the method so
BAUFEN/KOMPASS callers retain their public interface.

Complete native extent: 1035B, 423 instructions, retf14. Probe and linked
body both have 1035B/423 shapes; full image segment2:2631 has 992/1035 raw
bytes equal. Strict comparison excludes only absolute DS operands, the
two proven indexed direction-bank bases and direct call operands; every
other byte agrees. Receipts: `.scratch/2e09-probe-identity.json`,
`.scratch/2e09-full-identity.json`. The call audit resolves all three near
helpers and five distinct far providers, verifies the complete linked
nested bodies (including the already-accounted six-byte direction-helper
gap), and compares complete Show/timer-setter/bounds providers outside
calls: `.scratch/2e09-callees-identity.json`.

Locked full build/NE comparison and 51 recovered-form checks pass.
This is operand-checked structural agreement, not raw function or whole
image identity. Debug/provider game semantics and live keyboard use are
unverified. Next recover the timer and initialization bodies.

## 2026-11-13 - ANIM 17:6975 footprint cleanup

Recovered the complete 567B coordinate cleanup: remove matching slots,
reject terrain FF/C, derive the footprint origin, traverse its signed
width/height bounds, create kind25 entries, clear both occupancy grids,
and apply the native ordered kind exceptions to overlapping slots.
The two coordinate formals are Integer (same four physical bytes),
matching the native 16-bit comparisons with signed slot coordinates.
Existing callers need no interface adaptation. Reused existing slot,
tile-table, coordinate and grid declarations; no storage added.

Complete direct callees reviewed: ANIM 2DF2 (657B/retf2), THINTERG 3DC9
(68B/Integer/retf4), GFX 154C (134B/var coordinate/retf8), and the already
cached ANIM 0324 body (10464B/retf6). Probe
`.scratch/6975/PROGRAM.DPR`: 567B, 189/189 shapes, 501/567 raw bytes;
every byte outside proven absolute DS and direct-call operands agrees
(`.scratch/6975-probe-identity.json`). The full image builds, but this
routine is not linked by the current incomplete timer/caller chain; no
full-image provider measurement is claimed. The nearest generic scan
candidate is unrelated and is not accepted as evidence.

Locked build/NE comparison and 51 recovered-form checks pass. Native
callee bodies remaining stubs and live occupancy behavior are unverified.
Next recover independent routines or resolve their exact initialized
owner dependencies before retaining blockers.

## 2026-11-13 - four further ANIM initialized-table blockers

Complete cached native bodies establish additional direct dependencies on
the absent logical initialized DGROUP owners recorded above. These remain
empty until the canonical data unit is regenerated after the iterated-data
loader fix; creating zero-filled replacement owners would change behavior.

- 5386: 920B/313 instructions, Boolean result in AL, retf4; reads the
  paired Word deltas at 3C2E/3C30, stride4. Both actual callees are resolved
  and fully reviewed: THINTERG 3E0D (68B/Integer/retf4) and ANIM 4F4F
  (1031B/Boolean/retf16). Its current procedure declaration also needs
  conversion to Boolean when the body and callers can be implemented.
- 5F3E: 2091B/663 instructions, retf4; reads the same paired deltas and
  transfers per-direction four-byte rows from heap root6FDE into occupancy
  grids. Its sole distinct direct callee is the reviewed THINTERG 3E0D.
- 70AB: 1331B/463 instructions, near ret2, no calls; every sprite-selection
  branch requires the Word orientation map at 33F0 with stride16. The
  special 1B/23 arms read frame records at heap6FE2+748/976; other arms use
  the same six-byte frame layout already established by the loader uses.
- 75DE: 930B/320 instructions, retf2; requires orientation maps33F0 and3430
  (Word elements, row strides16/32), plus existing heap roots6FC6/6FE2/6FEA.
  Both actual callees were fully reviewed: System 14A4 (61B LongInt
  multiply) and GFX 1FDB (178B Byte height result, retf4).

Inputs are `.scratch/17-5386.asm`, `17-5f3e.asm`, `17-70ab.asm`,
`17-75de.asm`; callee bindings are in `calls-17-*.json`, and the complete
height callee is `3496-callee-6-1fdb.asm`. No byte score or implementation
verdict is claimed. The blocker is an out-of-lane initialized storage
owner, not an unresolved callee signature. Next inspect the remaining
callers and recover the independent main timer.

## 2026-11-13 - remaining ANIM initialized owners

Resolved direct call sites with the public NE fixup-chain API, decoded
all discovered direct-callee bodies completely, and audited their BP
operands/return cleanup against source declarations. Complete decoded
bytes, hashes and argument uses are retained in
`.scratch/remainder-callee-audit.json`; game-body disassembly is in
`.scratch/callee-SEG-OFF.asm`. Nonstandard System entries are separate:
previous Text assignment/reset/read/readln/close receipts plus the bounded
System string-copy/concat/delete, EOF, Halt, multiply and Random reads.
The six renderer imports resolve to GDI ordinal34 (BitBlt), not game
callees. No raw iterated DGROUP bytes were treated as logical tables.

Four remaining ANIM bodies have these concrete out-of-lane dependencies:

- 0324: complete executable extent10464B, 3545 instructions, retf6.
  Direct initialized reads include Word lookup3BB2; orientation coordinate
  pairs34B0/34B2/34B4/34B6/34B8/34BA (row stride12); ten-byte rows36A0
  and36AA; count3622. None has a canonical initialized source owner in
  this checkout. The 19-argument near slot writer0025 is resolved from
  its full302B body (four Byte formals, one LongInt, remainder Words,
  ret38); helper000C is Byte/retf4. Game callees4AE2/4C55/4BFA/75DE,
  terrain readers, GFX154C, the four FAHRZEUG motion helpers and sound
  dispatch all have complete native BP/return evidence. No call edge is
  being left unresolved as the blocker.
- 3A19: 4285B, 1397 instructions, retf14. Reads orientation row maps at
  37A2/37A4/37A6/37A8, with signed orientation and row strides240/8.
  These initialized words have no canonical owner. Existing heap bitmap
  and canvas roots are available. Complete actual game/library callees
  were decoded, including image Canvas247B/retf4, Canvas.Handle45B/retf4,
  height178B/Byte/retf4 and renderer GFX23D3/retf20. Bitmap allocation or
  a synthetic zero table cannot replace the missing row-map contents.
- 7A14: 1231B, 405 instructions, near return, frame10. Requires coordinate
  tables34B0..34BA (stride12), kind-indexed3356 (stride12), terrain maps
  31E0/31E2 (stride16), and3A58/3A5A (stride8). These are initialized
  data, not heap roots. Every direct game callee has BP/return evidence;
  the four FAHRZEUG leaf callees are719/719/394/394B, each retf2.
  The already-recorded orientation helpers also depend on missing owners.
- 80A7: 1509B, 571 instructions, near return, frame776. The five text-table
  passes and destinations are resolved: 683x11 Words at6FEA;
  40x47x4 Bytes at6FDA; 101x4 Bytes at6FDE; sixteen 31-record banks of
  six-byte frames at6FE2; eight16-record banks at6FC6. The fourth pass
  bounds each bank with a signed Word from initialized3620, stride4;
  its companion3622 is also used by0324. A zero bound changes the read
  count and file position. Canonical initialized3620 rows must come from
  the data-owner regeneration; all Text/String/StrToInt contracts are
  resolved (StrToInt32:0795 returns AX:DX, retf4). No loader patch made.

The concrete next step for these four is integration of the coordinator's
iterated-DGROUP fix and canonical initialized data regeneration. Then bind
views to those owners and implement one body per measured commit. The
current Pascal stubs are retained; no match, runtime correctness or source
completion is claimed for them.

## 2026-11-13 - remaining DATWIN owner dependencies

Timer4:1E9B (1541B/retf8) requires the complete initialized menu rectangle
bank at12C0: BAUFEN3:394E's full76B body proves indices0..22, two signed
Words per four-byte row, total92B. The timer reads the left Word and hint
lookup banks1626/1627/163C. No complete12C0 owner exists: extending a
view from the current14B PadData1000_01F2 or from138B
PadData1200_0000 would cross separately generated encoded chunks; their
old CE address bias does not establish logical initialized contents.
Restore the canonical92B table after the iterated-data fix, rather than
read beyond one source object or allocate another zero-filled table.

The timer's complete game/library callee BP/return audit is included in
`remainder-callee-audit.json`; all three cursor imports resolve USER17.
Hit gates14:0294 and23:02E9 both return AL and pop10 bytes; tooltip8:3DC7
pops10 and consumes a signed Byte selector plus coordinates and receiver;
8:3EAD pops4. Native date formatter6:0148 has a hidden string-result
pointer but retf4, whereas its current out-of-lane source procedure pops8.
That ABI is resolved, not the primary blocker; a typed function cast alone
would not repair the current provider's cleanup. The remaining timer
branches, signed thresholds and Word timer-tag dispatch are already read.

Initializer4:2501 (826B/retf4) installs three inline mouse objects at
Self+40C/2F1/1DB. The actual constructors24:0559 (125B/retf30) and24:083B
(144B/retf28) are fully read: each sets DI=9 before System468. The complete
74B constructor helper stores the supplied near VMT Word at Self+9.
The caller supplies native initialized VMTs150A/152A/154E. There is no
canonical relocated VMT/type provider for these objects in the current
mouse unit; DATWIN's existing synthetic TDerived32C0 has empty slot bodies
and explicitly never installs a VMT. Passing a raw native table offset or
installing that synthetic type would introduce incorrect dispatch.
The other direct callees (geometry, heading, origin, bounds, DATEN2B3B,
bitmap constructor, four control setters, Show and System strings) all
have complete native BP/return evidence. Resolve the actual mouse object
VMT/type owners after logical data/fixup integration; do not treat the
current all-Word constructor placeholders as those providers.

These two bodies remain empty with concrete owner dependencies. No partial
body is retained or measured as complete. No timer or initialization
runtime check is claimed.

## 2026-11-13 - sixth native no-op and checkpoint75

DATWIN0550 is also a genuine no-op, with an unused four-byte local and
retf4. Its existing Spare550:LongInt declaration is already correct.
The isolated compiler probe `.scratch/0550/PROGRAM.DPR` matches all8
stored native bytes and all3 instructions (`0550-probe-identity.json`).
Together with the five prior no-ops, this settles all six empty native
no-op bodies without adding statements or counting them as new work.

Completed `make check` checkpoint at ce4846c: 165 tests in21.148s,
exactly the same eight failure identities as checkpoint69, and one skip;
Ruff passes. This includes the deliberately frozen generated-status
failure. The other seven native failures already reproduced at the clean
baseline; no new failure identity appears (`g03-check-75-identity.json`).
The post-test import census retains all224 baseline ordinal pairs and the
same17 missing reference imports, with no extras (`g03-import-75.json`).
Metadata1304 bindings and23 asset-free form layouts pass their freshness
checks; docs validation passes. The keyboard body was remeasured against
the current full image and retains1035B/423 shapes/992 raw bytes equal.
Live gameplay, raw image identity and the remaining blocked bodies are
unverified. STATUS.md/status.json remain uncommitted for integration.
