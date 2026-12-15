# C compilers against Delphi 1 code

Can a C compiler reproduce the Delphi 1 bytes of `original/holiday.exe`?
Game procedures are hand-translated to C, compiled, and compared function by
function with the reference. Relocated bytes (every FIXUPP position in the C
object, plus far-call operands) are masked on both sides. Nothing in the
build or the gates depends on this.

```sh
experiments/c-match/asm.sh         # Borland -S + asmopt.py + wasm + delphify.py: 10/10, 5/6, 3/4, 4/5, 5/6 exact
experiments/c-match/borland.sh     # Borland object + delphify.py only: 9/10, 2/6, 0/4 exact
experiments/c-match/sweep.sh       # Open Watcom 2.0 flag sweep: 0/10
uv run --frozen python experiments/c-match/compare.py OBJ --show   # side-by-side listing
uv run --frozen pytest tools/cbuild                         # asmopt.py rule and safety tests
```

| File | Role |
|------|------|
| `funcs.c` | straight translations (field offsets from the reference disassembly) |
| `borland.c` | best Borland translations, batch 1 (leaf procedures) |
| `batch2.c` | batch 2: string result, DS globals, LongInt, boolean chains |
| `batch3.c` | batch 3: `for`/`while` loops, a System helper in a loop, a nested procedure |
| `batch4.c` | batch 4: random sample, written once, no rules added |
| `batch5.c` | batch 5: second random sample, scored after the batch 4 rules |
| `variants.c`, `di.c` | phrasings tried; a public `NAME_Vn` is compared with `NAME` |
| `tools/cbuild/delphify.py` | length-preserving object rewrite (below) |
| `tools/cbuild/asmopt.py` | assembly rewrite before assembling; may change code length (below) |
| `tools/cbuild/bcc-asm.sh` | runs inside the Borland image: `BCC -S`, copies the `.asm` out |
| `tools/cbuild/test_asmopt.py` | rule and safety tests for `asmopt.py` |
| `compare.py` | reads the OMF object directly (`wdis` segfaults in the Watcom image) |
| `flags.txt` | Watcom flag sets for `sweep.sh` |

Images default to `fx8-d2-fixed/borland:3.1-decompme-win16` (`BORLAND_IMAGE`)
and `fx9-v1196/watcom:2.0-win16` (`WATCOM_IMAGE`). Output goes to
`build/experiments/c-match/`.

## Result (2026-12-11)

| Pipeline | Exact |
|----------|-------|
| Open Watcom 2.0, 10 flag sets (`-0`/`-2`/`-3`, `-od`/`-os`/`-ot`/`-ox`, `-of+`, `-zdp`, `-r`) | 0/10 |
| Borland C++ 3.1 `-ml -2 -O`, straight C (`funcs.c`) | 1/10 |
| Borland C++ 3.1 `-ml -2 -O -r-`, `borland.c` | 2/10 |
| the same, then `delphify.py` | 9/10 |
| batch 2 (`batch2.c`), Borland `-O -r-` | 0/6 |
| the same, then `delphify.py` | 2/6 |
| batch 3 (`batch3.c`), Borland `-O -r-`, with or without `delphify.py` | 0/4 |
| `asm.sh`: Borland `-S`, `asmopt.py`, `wasm`, `delphify.py`, batches 1/2/3 | 10/10, 5/6, 3/4 |
| `asm.sh`, batch 4 (random, first try) | 1/5 |
| `asm.sh`, batch 4 after `far_args` (fitted to it) | 3/5 |
| `asm.sh`, batch 4 after `unspilled_with` (not fitted to it) | 4/5 |
| `asm.sh`, batch 5 (fresh random, first try) | 5/6 |

Borland C++ 5.0 (its 16-bit `BCC.EXE`) gives the same per-function results as
3.1 at `-ml -2 -O`. Turbo C 2.0 rejects `-2`; Turbo C++ 1.01 builds, but its object was
not compared.

### Borland C++ 3.1

Without `-O` it emits a `jmp $+2` to the epilogue. With `-O` it already uses
Delphi's frame (`enter N, 0` / `leave`), stores the function result in
`[bp-1]`/`[bp-2]` and reloads it, addresses far pointers with
`les … es:[…]`, and computes `mod` with `idiv`. The Pascal calling
convention matches exactly. The remaining differences:

- **Index register.** Borland addresses through BX, Delphi through DI.
  Register variables move Borland to SI/DI, but its ABI then saves them with
  `push`/`pop`, which Delphi never does (`di.c`).
- **Frame encoding.** A frame without locals is `push bp; mov bp, sp` in
  both, but Borland encodes `mov bp, sp` as `8B EC` (Delphi `89 E5`) and
  closes with `pop bp` (Delphi `leave`).
- **Expression shape.** Booleans and evaluation order follow Delphi only
  when the C names the register: `_AL = 0` / `_AL = 1` in
  `PackedMapPositionsEqual`, `_AX = CellX + CellY` in
  `ProjectOverviewPixelY`. `_AX`/`_AL`/`_CX` are Borland pseudo-register
  variables, ordinary expressions rather than inline assembly.

`delphify.py` handles the first two after compilation. Each edit keeps
instruction length, so jumps and FIXUPP records stay valid:

- BX → DI in a function that never touches DI, BL or BH and uses BX only as
  a ModRM word register or sole memory base. Delphi treats DI as scratch,
  Borland preserves it, so this is sound only if no caller keeps a value in DI
  across a call: compile everything with `-r-`.
- `8B EC` → `89 E5`.
- `pop bp` before a return → `leave` in a frame without locals.
- Same-register `or`/`and`/`sub`/`xor` (`or al, al`) → the other direction
  bit, which Delphi emits.
- `mov ah, 0` → `xor ah, ah` where the flags are dead: the next flag access
  on the straight-line path rewrites them all, with no jump or label first.

**Unmatched: `GetOppositeCardinalDirection`.** Delphi widens the byte with
`xor ah, ah`, emits `cwd` before `mov cx, 4`, and takes the remainder with the
one-byte `xchg dx, ax`. Borland's closest form (`variants.c` V5 and V8) uses `mov ah, 0`, loads CX first, and moves with `mov ax, dx`,
one byte longer, so a length-preserving rewrite cannot reach it.

### Batch 2

`GetRotatedTileVariant` (DS globals, far call, `imul`) and
`IsRegionTileClear` (near and far calls, boolean `and`) match, the first only
with `_DX` holding the call result so the call comes first. Every other
difference is a code generator choice a length-preserving rewrite cannot
change:

- **Far pointer reuse.** Delphi loads `les di, [bp+6]` once and reuses ES:DI
  across the whole boolean chain of `ControlContainsPoint`. Borland reloads it
  for every statement and spills ES for an expression with two far reads
  (`batch2.c` `ControlContainsPoint_V1` matches Delphi's statement order but
  not the reloads). `-Z`, `-Oc` and `-Og` do not change it.
- **LongInt.** Delphi computes `AccountValues[i] + Amount` into DX:AX, copies
  it to BX:CX and recomputes the address; Borland swaps the word order and
  holds the sum with `push`/`pop`, or with `+=` adds in memory.
  `GetActorBalance` stores the high word of the result first, and Borland
  merges Delphi's two identical `else` arms into one.
- **String results.** Delphi's function returning `string` pops only its own
  argument (`retf 4`) and leaves the hidden result pointer for the caller; a C
  `pascal` function pops every parameter (`retf 8`). Delphi also loads the
  month-name table with `les di, es:[di]`, where Borland splits the far pointer
  across DX and a pushed segment word.

### Batch 3

- **Loops.** Delphi's `for` and `while` shape (initialize, jump into the
  body, increment at the top, compare and branch back at the bottom) comes
  out of Borland unchanged when the C spells it with `goto` (`_V1`); a C
  `for` rotates the loop differently.
- **`ResetMidiPlaylist_V2`** differs from Delphi by one instruction:
  Delphi keeps the `je` to the next instruction that the empty
  `if … then ;` produces, and `-O` deletes it. Without `-O` Borland splits
  the loop branch into `je`/`jmp`. Zeroing through `_AX` and storing the
  LongInt as two Word halves, low first, matched everything else.
- **LongInt order** again: Borland loads and stores the high word first.
  Splitting the store by hand (`InitializeAuctionBidLimits_V2`,
  `FreePlacementList_V2`) brings the order back but makes Borland recompute
  the address or save DI.
- **Nested procedure.** `EnterCell` is expressible: the parent's BP is a
  hidden last argument, and a `Byte _ss *` parameter reaches the outer
  locals through `ss:[di-N]` as Delphi does. Borland reloads DI from
  `[bp+4]` for each statement where Delphi loads it once, the far-pointer
  reuse gap from batch 2.

### Assembly pipeline

`asm.sh` compiles with `BCC -S` instead of to an object, rewrites the
assembly with `asmopt.py`, assembles it with Open Watcom's `wasm` and then
applies `delphify.py`. Unchanged Borland assembly assembled by `wasm` gives
Borland's own object, byte for byte and relocation for relocation, for every
function in all three batches. A rewrite may therefore change code length: the
assembler lays out jumps and FIXUPP records again.

`asmopt.py` rules, each guarded by a register, alias or liveness check
(liveness tracks byte halves; the return type parsed from the C source decides
what AX/DX hold at `ret`):

- **reload**: drop a `les`/`mov` reload of a pointer the register already
  holds; collapse Borland's `push es; les si; …; pop es` when ES:BX already
  holds the pointer. A label, a call, or a store that may alias the source
  forgets the value.
- **LongInt order**: handle the low word before the high word; a copy through
  AX/DX swaps the registers when both are dead after.
- **arm duplication**: re-expand the `else` arm Borland merged, and send the
  `then` arm to the inner `if`'s own exit jump, as Delphi does.
- **index**, **store order**, **division** (`cwd` first, remainder through
  `xchg dx, ax`): Delphi's instruction order where the registers allow it.
- **BX → DI** in the assembly, which also covers short forms (`push bx`,
  `mov bx, imm`) the object patch cannot re-encode.
- **LongInt read-modify-write**: the sum lives in CX:BX instead of on the
  stack across the address recompute.

Unmatched under every pipeline:

- `GetCalendarMonthName`: a Delphi function returning `string` pops only its
  own argument and leaves the hidden result pointer to the caller (`retf 4`);
  a C `pascal` function pops every parameter. Changing that `ret` would break
  every Borland-compiled caller.
- `ResetMidiPlaylist`: Delphi keeps the `je` to the next instruction from the
  empty `if … then ;` the source keeps on purpose; Borland's `-O` deletes it
  and leaves the `cmp`, so the assembly no longer says which condition it was.

### Batch 4: random sample

Six procedures drawn with `random.Random(20261211).sample` from the 234 EXACT
`MAIN` procedures of 20-80 bytes (`rebrew-functions.toml`). One, `EnterCell`,
was already in batch 3 and is not counted. The other five were translated
once in the batch 1-3 conventions and scored without adding a rule: 1/5
(`RedrawTopMapRows`). The misses are new patterns, not the old ones:

- **Far pointer arguments passed on.** Delphi forwards a `var`/pointer
  parameter with `les di, [bp+6]; push es; push di`, and an address
  `@Queue^.X` as `les di; add di, 4; push es; push di`. Borland pushes the two
  stored words, or builds the offset in AX (`ClearCoordinateQueue`,
  `WriteModeButtonStates`).
- **Address of a global.** Delphi pushes `ds` then loads `mov di, offset;
  push di`, and a nil far pointer as `xor ax, ax; push ax; push ax`; Borland
  pushes immediates.
- **`with` temporary.** Delphi reserves a frame slot for the `with` pointer
  but keeps it in ES:DI; Borland stores the pointer and reloads it from the
  slot, so the reload rule does not apply.
- **Empty `case` arm.** The kept empty branch is `cmp ax, 0x10; jne next`
  in Delphi; Borland emits the sign-extended `cmp ax, 10h` form and inverts
  the branch around a `jmp $+2`.

### Batch 5: second random sample

After batch 4, `far_args` was added: forward a far pointer parameter through
ES:DI (`les di; [add di, imm16]; push es; push di`), push a global's address
as `mov di, offset; push ds; push di`, and nil as `xor ax, ax; push ax;
push ax`. Its first version also rewrote LongInt and Word-pair arguments,
which are pushed the same way, and regressed batches 2 and 3; it now applies
only to frame slots the C prototype declares as far pointers. That lifted
batch 4 to 3/5, but those rules were fitted to it.

Batch 5 is the check: six procedures from `random.Random(20261212).sample`
of the same 234, skipping the batch 4 ones, written once, nothing added.
5/6 exact on the first try (`ReleaseByteBuffer`, `ReadCoordinateQueue`,
`InitializeCoordinateQueue`, `ResetModeButtonStates`,
`HasValidListSelection`). The miss is the first VCL property write,
`StopOverviewHorizontalScroll`: Delphi zeroes the LongInt `Tag` through AX
and forwards the timer pointer it loads from the form with `les`; Borland
stores two immediates and pushes the pointer's two words from memory.

Later `asmopt.py` rules lowered batch 5 to 4/6: once the far-field rule
accepted `es:[di]` with no displacement (for GFX `BlockWrite`'s untyped `var`
buffer), `ReleaseByteBuffer` lost its match. The sample declares FreeMem's
`Pointer` value parameter as a far pointer, so the rule now passes it through
`les`; Delphi pushes a pointer value as two words. The sample stays as written.

The batch b41 rule that stores a LongInt zero through AX (`xor ax, ax` and two
stores) brought `StopOverviewHorizontalScroll` to a match, so batch 5 is 5/6
again, with `ReleaseByteBuffer` the miss.

### Open Watcom 2.0

Watcom matches the calling convention (same `[bp+N]` argument slots, same
`retf N`/`ret N`) but not the code: `push bp; mov bp, sp` instead of `enter`
under every flag set tried; the result kept in a register (spilled twice at
`-od`, with `si`/`di` saved); far pointers through `lds` unless `-zdp`, then
ES:BX; `mod 4` as an `and` sequence; inverted boolean branches.

## Limits

Twenty procedures, picked by size rather than sampled. Sets and objects are
untested. Each `asmopt.py` rule was written against these twenty functions
and checked by the tests and the comparison, not against the rest of the
program: the 18/20 rate is the rate for procedures shaped like these, after
rules fitted to them. On random samples the first-try rate was 1/5, then 5/6 after one more
rule; six functions per sample are too few for a rate with a useful margin. Many matches also need C written in Delphi's shape
(`goto` loops, Borland pseudo-registers such as `_AX`, LongInt halves stored
separately), which is no longer idiomatic C.
