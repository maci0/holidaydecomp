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
