# C compilers against Delphi 1 code

Tests whether a C compiler reproduces Delphi 1 bytes of `original/holiday.exe`. Hand-translated C procedures are compiled and compared per function against the reference, masking relocated bytes (every OMF FIXUPP site plus far-call operands) on both sides. No build or gate depends on this.

```sh
experiments/c-match/asm.sh         # Borland -S + asmopt.py + wasm + delphify.py: 10/10, 5/6, 3/4, 4/5, 5/6 exact
experiments/c-match/borland.sh     # Borland object + delphify.py only: 9/10, 2/6, 0/4 exact
experiments/c-match/sweep.sh       # Open Watcom 2.0 flag sweep: 0/10
uv run --frozen python experiments/c-match/compare.py OBJ --show   # side-by-side listing
uv run --frozen pytest tools/cbuild                         # asmopt.py rule and safety tests
```

| File | Role |
|------|------|
| `funcs.c` | straight translations (field offsets from reference disassembly) |
| `borland.c` | best Borland translations, batch 1 (leaf procedures) |
| `batch2.c` | batch 2: string result, DS globals, LongInt, boolean chains |
| `batch3.c` | batch 3: `for`/`while` loops, System helper in a loop, nested procedure |
| `batch4.c` | batch 4: random sample, written once, no rules added |
| `batch5.c` | batch 5: second random sample, scored after batch 4 rules |
| `variants.c`, `di.c` | phrasings tried; public `NAME_Vn` compared against `NAME` |
| `tools/cbuild/delphify.py` | length-preserving object rewrite (below) |
| `tools/cbuild/asmopt.py` | pre-assembly rewrite; may change code length (below) |
| `tools/cbuild/bcc-asm.sh` | runs `BCC -S` inside Borland image and copies `.asm` out |
| `tools/cbuild/test_asmopt.py` | rule and safety tests for `asmopt.py` |
| `compare.py` | parses OMF directly (`wdis` segfaults in Watcom image) |
| `flags.txt` | Watcom flag sets for `sweep.sh` |

Default images: `fx8-d2-fixed/borland:3.1-decompme-win16` (`BORLAND_IMAGE`) and `fx9-v1196/watcom:2.0-win16` (`WATCOM_IMAGE`). Output: `build/experiments/c-match/`.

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

Borland C++ 5.0 (16-bit `BCC.EXE`) gives identical per-function results to 3.1 at `-ml -2 -O`. Turbo C 2.0 rejects `-2`; Turbo C++ 1.01 builds (uncompared).

### Borland C++ 3.1

Without `-O` it emits `jmp $+2` to the epilogue. With `-O` it matches Delphi's frame (`enter N, 0` / `leave`), result slot (`[bp-1]`/`[bp-2]`), `les … es:[…]` addressing, `idiv` for `mod`, and Pascal ABI. Remaining gaps:

- **Index register**: Borland uses BX, Delphi DI. Register variables move Borland to SI/DI but add callee-save `push`/`pop` that Delphi omits (`di.c`).
- **Frame encoding**: frameless `push bp; mov bp, sp` encodes `mov` as `8B EC` (Delphi `89 E5`) and closes with `pop bp` (Delphi `leave`).
- **Expression shape**: booleans/evaluation order match only using Borland pseudo-registers (ordinary expressions, not inline asm), e.g. `_AL = 0`/`_AL = 1` in `PackedMapPositionsEqual`, `_AX = CellX + CellY` in `ProjectOverviewPixelY` (`_AX`/`_AL`/`_CX`).

`delphify.py` performs length-preserving post-compile edits (preserving jumps and FIXUPPs):
- BX → DI when a function avoids DI/BL/BH and uses BX only as a ModRM word register or sole memory base (sound only with `-r-` everywhere since Delphi treats DI as scratch while Borland preserves it).
- `8B EC` → `89 E5`; `pop bp` before return → `leave` (local-free frame).
- Same-register `or`/`and`/`sub`/`xor` (`or al, al`) → Delphi's direction bit.
- `mov ah, 0` → `xor ah, ah` when flags are dead before the next jump/label.

**Unmatched: `GetOppositeCardinalDirection`**: Delphi emits `xor ah, ah; cwd; mov cx, 4; ...; xchg dx, ax` (1-byte). Closest Borland forms (`variants.c` V5, V8) emit `mov ah, 0`, load CX first, and use `mov ax, dx` (+1 byte).

### Batch 2

`GetRotatedTileVariant` (DS globals, far call, `imul`, using `_DX` to order the call first) and `IsRegionTileClear` (near/far calls, boolean `and`) match. Remaining gaps exceed length-preserving rewrites:

- **Far pointer reuse**: Delphi loads `les di, [bp+6]` once across `ControlContainsPoint`; Borland reloads per statement and spills ES for two far reads (`batch2.c` `ControlContainsPoint_V1` matches order only; `-Z`, `-Oc`, `-Og` have no effect).
- **LongInt**: Delphi sums `AccountValues[i] + Amount` in DX:AX, moves to BX:CX and recomputes address; Borland swaps word order with `push`/`pop` (or in-memory `+=`). `GetActorBalance` stores high word first and Borland merges Delphi's two identical `else` arms.
- **String results**: Delphi pops only its argument (`retf 4`), leaving the hidden result pointer for the caller; C `pascal` pops all args (`retf 8`). Delphi loads month names via `les di, es:[di]`, while Borland splits across DX and a pushed segment word.

### Batch 3

- **Loops**: `goto` (`_V1`) reproduces Delphi's `for`/`while` layout (init, jump into body, top increment, bottom branch); C `for` rotates differently.
- **`ResetMidiPlaylist_V2`**: differs by one instruction: Delphi keeps the `je` to next instruction from empty `if … then ;`, which `-O` deletes (without `-O` Borland splits into `je`/`jmp`). Zeroing via `_AX` and low-first Word-half LongInt stores matched the rest.
- **LongInt order**: Borland loads/stores high word first; manual splitting (`InitializeAuctionBidLimits_V2`, `FreePlacementList_V2`) forces address recomputation or DI saves.
- **Nested procedure**: `EnterCell` works via hidden parent BP param and `Byte _ss *` (`ss:[di-N]`), but Borland reloads DI from `[bp+4]` each statement (batch 2 gap).

### Assembly pipeline

`asm.sh` runs `BCC -S` → `asmopt.py` → Open Watcom `wasm` → `delphify.py`. Unmodified assembly through `wasm` matches Borland's object byte-for-byte and relocation-for-relocation across batches 1–3, allowing length-changing rewrites with re-laid jumps/FIXUPPs.

`asmopt.py` rules (guarded by register/alias/byte-half liveness checks, with return type from C governing AX/DX at `ret`):
- **reload**: drop redundant `les`/`mov` pointer reloads; fold `push es; les si; …; pop es` when ES:BX holds the pointer (invalidated by labels, calls or aliasing stores).
- **LongInt order**: low word before high word; swap AX/DX copies when both are dead afterward.
- **arm duplication**: split Borland's merged `else` arm and route `then` to the inner `if`'s exit jump.
- **index**, **store order**, **division** (`cwd` first, `xchg dx, ax` remainder), **BX → DI** (including short `push bx`/`mov bx, imm`), **LongInt read-modify-write** (hold sum in CX:BX across address recompute).

Unmatched under every pipeline:
- `GetCalendarMonthName`: Delphi string-result `retf 4` leaves hidden pointer for caller vs C `pascal` popping all args (changing `ret` breaks Borland callers).
- `ResetMidiPlaylist`: `-O` deletes the empty `if … then ;` jump (`je` to next insn), leaving only `cmp` without condition info.

### Batch 4: random sample

Six procedures from `random.Random(20261211).sample` of the 234 EXACT `MAIN` routines of 20-80 bytes (`rebrew-functions.toml`). Skipping `EnterCell` (batch 3), the remaining 5 scored 1/5 (`RedrawTopMapRows`) with no new rules. Misses:
- **Far pointer forwarding**: Delphi uses `les di, [bp+6]; push es; push di` (and `add di, 4` for `@Queue^.X`); Borland pushes two words or computes offset in AX (`ClearCoordinateQueue`, `WriteModeButtonStates`).
- **Global addresses & nil**: Delphi emits `mov di, offset; push ds; push di` and `xor ax, ax; push ax; push ax`; Borland pushes immediates.
- **`with` temporary**: Delphi reserves a frame slot but keeps ES:DI live; Borland stores/reloads the slot, defeating reload elimination.
- **Empty `case` arm**: Delphi emits `cmp ax, 0x10; jne next`; Borland sign-extends `cmp ax, 10h` and inverts around `jmp $+2`.

### Batch 5: second random sample

Adding `far_args` (restricted to frame slots declared as far pointers after an initial version regressed LongInt/Word-pair pushes in batches 2–3) lifted batch 4 to 3/5 (fitted).

Batch 5 drew 6 fresh procedures (`random.Random(20261212).sample` of the same 234, skipping batch 4) with no new rules: 5/6 exact on first try (`ReleaseByteBuffer`, `ReadCoordinateQueue`, `InitializeCoordinateQueue`, `ResetModeButtonStates`, `HasValidListSelection`). Only miss: `StopOverviewHorizontalScroll` (VCL `Tag` LongInt zero via AX + `les`-forwarded timer pointer vs Borland immediates/memory words).

Later, allowing zero-displacement `es:[di]` in the far-field rule (for GFX `BlockWrite`'s untyped `var`) broke `ReleaseByteBuffer` (sample declares FreeMem's `Pointer` as far pointer → `les` instead of two-word push), dropping batch 5 to 4/6 (sample kept unchanged). Batch b41's `xor ax, ax` LongInt-zero store later matched `StopOverviewHorizontalScroll`, restoring 5/6 (`ReleaseByteBuffer` sole miss).

### Open Watcom 2.0

Matches ABI (`[bp+N]`, `retf N`/`ret N`) but diverges in codegen: `push bp; mov bp, sp` instead of `enter` across all flag sets; register results (`-od` double-spills, saves `si`/`di`); `lds` for far pointers (ES:BX under `-zdp`); `and` for `mod 4`; inverted boolean branches.

## Limits

Batches 1–3 (20 functions) were size-picked, not sampled; sets and objects are untested; rules were fitted to those 20 (18/20). Random first-try rates (1/5, then 5/6) have wide margins at n=6. Many matches require non-idiomatic Delphi-shaped C (`goto` loops, `_AX`, split LongInt stores).
