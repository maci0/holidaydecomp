# Codegen patterns

These rules describe stock Delphi 1 specifically. Compile and compare each spelling against native code. See [stack interpretation](calling-convention.md) and [unresolved spellings](codegen-walls.md).

## Comments and source syntax

The pinned Delphi 1 compiler rejected `//` at program scope with Error 36, “BEGIN expected.” A brace-comment control compiled successfully. The [syntax receipt](evidence/comment-syntax.json) records both inputs and outcomes.

Native address comments use `{ ADDRESS: MAIN 0x... }`. They are references to managed identities, not evidence of a byte verdict. Delphi 1 rejects overlong source lines with `Error 11: Line too long`; committed lines compile at up to 127 characters.

## Pointer argument shapes

A four-byte value Pointer can compile into two memory-word pushes, while a `var` object/record view can produce `les` followed by `push es; push di` in the reviewed families. The same stack size does not make these instruction forms equal.

Typed far-pointer arithmetic, record field access and local spills can change pointer reloads. Check the full caller and callee contracts before changing a formal merely to select one push sequence.

An address of an existing typed record view can select the native `les` push sequence without changing a pointer formal. The [main timer check](findings.md#complete-main-timer-adoption-2026-12-01) verifies nine such arguments, including their storage owners and target providers.

## Locals and results

An empty body can still require an unused local to reproduce its native frame. [GELD's mouse-move callback](findings.md#empty-callback-frame) is a concrete example. A Boolean expression assigned once can produce a different store/branch shape from explicit true/false arms.

An `absolute` view over a global allocates nothing and moves no frame offset, so a view repeated in several routines of a unit is declared once in its implementation section; both editions rebuild identical either way. A unit-level view name is hidden inside methods by an inherited member of the same name (`TForm.WindowState`).

Signed and unsigned types select different comparison branches even if one test input produces the same result. Local declaration order, result slots and compiler temporaries can move frame offsets.

Record assignment and `Move` can select different runtime providers even when the caller has the same instruction shape. The main timer uses an eight-byte record assignment for native forward copy; an overlap-safe `Move` selected a different routine.

## Case labels and arms

Label order and arm order are part of the generated code. Sorting any of the 30 unsorted label lists (for example ABRECHNE `7, 9, 8, 6:` or UBERMENU `187, VK_ADD:`) changes the EXE, and so does moving INFOBOXU `DispatchInfoBoxAction`'s `3:` arm above its `4:` arm. Unsorted label lists carry a `kept:` note; arms stay in native code order without one. The 9 `case` statements with a single one-label arm (for example GELDMENU `case FinanceViewMode of 0:`) also carry a `kept:` note, since each rewritten as an `if` test changes the EXE; one-arm cases with several labels or a range read as set tests and need none. Individual labels and a range label also compile differently ([seed-case labels](game-binaries.md)).

## Physical and mapped tails

A native routine can end inside an explicitly allocated, zero-filled code tail. Comparing physical file bytes and comparing mapped instructions are different checks. The [code-tail tests](../tools/test_code_tail.py) cover declared zero completion and reject an invented tail without allocation.

Never append zeros to a physical function merely to complete a desired `retf` operand. Use the native segment's declared allocation and retain the physical extent separately.

## Reachability and data placement

DCC's linker can discard unreferenced bodies. Synthetic retention fragments (the stand-in bodies in [REACH](../src/main/REACH.PAS)) remain isolated compiler support; [runtime scope](build.md#runtime-scope) keeps their dummy or nil arguments out of execution. The program does not link the retention units or call their loaders. Recovered procedure bodies stay in the units as candidates; [evidence rules](evidence.md) govern how to report their linkage. Native startup contains the module guard, title, form creation, background setup and Run.

Aliases, array elements, unit order and generated data blocks can move DGROUP displacements. Equal instruction shape with a changed data address is not raw equality. Verify the backing object and operands rather than masking every displacement.

## Unit order and code segments

Uses-clause order, not the DPR list, sets the link order: the program first, then units in reverse order of first compile completion in DCC's depth-first walk of interface and implementation uses. Code and DGROUP data both follow it. Code segments are packed first fit: a unit joins the lowest-numbered segment of its `{$C}` attribute class that stays at most 16,384 bytes, otherwise it opens the next segment at offset 2. A small unit can therefore backfill an earlier segment, and reordering uses moves DGROUP. Rule, toy evidence and the native-order plan: [link-order finding](findings.md#2026-11-13-dcc-unit-link-order-and-code-segment-packing).

## Short-circuit literal gates

A literal left operand in a short-circuit Boolean expression can remain a
runtime test even when a standalone constant condition is folded away.
UpdateConstructionPreview uses this form to preserve the native six-byte gate
before its cost comparison. Its complete-body check includes the gate, cost
branch and nine case destinations. See the [preview finding](findings.md#signed-construction-preview-coordinates-and-literal-gate).
