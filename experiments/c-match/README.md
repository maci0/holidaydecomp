# C compilers against Delphi 1 code

Can a C compiler reproduce the Delphi 1 bytes of `original/holiday.exe`? Ten
small game procedures are hand-translated to C, compiled, and compared
function by function with the reference (far-call operands masked, since both
sides are relocated). Nothing in the build or the gates depends on this.

```sh
experiments/c-match/borland.sh     # Borland C++ 3.1 + delphify.py: 9/10 exact
experiments/c-match/sweep.sh       # Open Watcom 2.0 flag sweep: 0/10
uv run --frozen python experiments/c-match/compare.py OBJ --show   # side-by-side listing
```

| File | Role |
|------|------|
| `funcs.c` | straight translations (field offsets from the reference disassembly) |
| `borland.c` | best Borland translations |
| `variants.c`, `di.c` | phrasings tried; a public `NAME_Vn` is compared with `NAME` |
| `delphify.py` | length-preserving object rewrite (below) |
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

**Unmatched: `GetOppositeCardinalDirection`.** Delphi widens the byte with
`xor ah, ah`, emits `cwd` before `mov cx, 4`, and takes the remainder with the
one-byte `xchg dx, ax`. Borland's closest form (`variants.c` V5 and V8) uses `mov ah, 0`, loads CX first, and moves with `mov ax, dx`,
one byte longer, so a length-preserving rewrite cannot reach it.

### Open Watcom 2.0

Watcom matches the calling convention (same `[bp+N]` argument slots, same
`retf N`/`ret N`) but not the code: `push bp; mov bp, sp` instead of `enter`
under every flag set tried; the result kept in a register (spilled twice at
`-od`, with `si`/`di` saved); far pointers through `lds` unless `-zdp`, then
ES:BX; `mod 4` as an `and` sequence; inverted boolean branches.

## Limits

Ten procedures, chosen small and free of strings, sets, objects and nested
procedures. Those constructs call Delphi's System unit helpers with Delphi's
own conventions, so these numbers say nothing about them yet.
