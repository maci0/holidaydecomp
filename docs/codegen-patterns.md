# Codegen patterns

Stock Delphi 1 rules; compile and compare every spelling against native code. See [stack interpretation](calling-convention.md) and [unresolved spellings](codegen-walls.md).

## Comments and source syntax

Pinned Delphi 1 rejects `//` at program scope (Error 36, “BEGIN expected”) and accepts brace comments ([syntax receipt](evidence/comment-syntax.json)).

Address comments use `{ ADDRESS: MAIN 0x... }` (managed-identity references, not byte verdicts). Delphi 1 rejects lines over 127 characters (`Error 11: Line too long`).

## Pointer argument shapes

Four-byte value `Pointer` params can emit two memory-word pushes, whereas `var` object/record views can emit `les` + `push es; push di`, equal stack size, different instructions. Typed far-pointer arithmetic, field access and local spills alter pointer reloads; check caller/callee contracts before altering formals for push shape.

Taking the address of an existing typed record view can select `les` pushes without changing a pointer formal ([main timer check](findings.md#complete-main-timer-adoption-2026-12-01) verifies nine such arguments, storage owners and providers).

## Locals and results

Empty bodies can require unused locals for the native frame ([GELD mouse-move](findings.md#empty-callback-frame)). Single Boolean assignments differ from explicit `true`/`false` branches.

`absolute` global views allocate nothing and shift no frame offsets; repeated views in a unit can be declared once in `implementation` with identical builds (note: inherited members like `TForm.WindowState` shadow same-named unit views inside methods).

Signed/unsigned types select different branches; declaration order, result slots and compiler temporaries shift frame offsets. Record assignment vs `Move` selects different runtime helpers (main timer uses an 8-byte record assignment for forward copy; overlap-safe `Move` picks another routine).

## Case labels and arms

Label and arm order affect emitted bytes: sorting any of the 30 unsorted label lists (e.g. ABRECHNE `7, 9, 8, 6:`, UBERMENU `187, VK_ADD:`) or moving `INFOBOXU.DispatchInfoBoxAction`'s `3:` arm above `4:` changes the EXE. Unsorted label lists carry a `kept:` note; arms stay in native order without one. The 9 single-label single-arm `case` statements (e.g. GELDMENU `case FinanceViewMode of 0:`) also carry `kept:` (rewriting to `if` changes the EXE); multi-label or range single-arm cases read as set tests and need none. Individual labels vs ranges also differ ([seed-case labels](game-binaries.md)).

## Physical and mapped tails

Routines can end in an allocated, zero-filled code tail; physical file bytes and mapped instructions are separate checks ([code-tail tests](../tools/test_code_tail.py) verify declared zero completion and reject unallocated tails). Never append physical zeros to complete a `retf`; rely on declared segment allocation and track physical extent separately.

## Reachability and data placement

DCC smart-links out unreferenced bodies. Synthetic retention fragments in [REACH](../src/main/REACH.PAS) stay unlinked ([runtime scope](build.md#runtime-scope)); recovered bodies stay as candidates governed by [evidence rules](evidence.md). Native startup covers module guard, title, form creation, background setup and Run.

Aliases, array elements, unit order and data blocks shift DGROUP displacements; matching shape with shifted data addresses is not raw equality. Verify backing objects and operands instead of masking displacements.

## Unit order and code segments

Uses-clause order (not the DPR list) sets link order for code and DGROUP: program first, then units in reverse order of first compile completion during DCC's depth-first walk of interface and implementation `uses`. Code segments pack first-fit: a unit joins the lowest segment of its `{$C}` class staying ≤16,384 bytes, else opens the next segment at offset 2 (so small units can backfill earlier segments, and reordering `uses` moves DGROUP). See [link-order finding](findings.md#2026-11-13-dcc-unit-link-order-and-code-segment-packing).

## Short-circuit literal gates

A literal left operand in a short-circuit Boolean expression can stay a runtime test even when standalone constant conditions fold away. `UpdateConstructionPreview` relies on this for its native 6-byte gate before the cost check (verified with gate, cost branch and nine case targets in [preview finding](findings.md#signed-construction-preview-coordinates-and-literal-gate)).
