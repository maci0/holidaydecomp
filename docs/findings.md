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
