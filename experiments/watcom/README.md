# Open Watcom: can C reproduce Delphi 1 code?

Compiles hand-written C translations of ten small game procedures with Open
Watcom 2.0 (16-bit `wcc`, large model) under several flag sets and compares
each function with the Delphi 1 bytes in `original/holiday.exe`. Nothing in
the build or the gates depends on it.

```sh
experiments/watcom/sweep.sh
uv run --frozen python experiments/watcom/compare.py build/experiments/watcom/f4.obj --show
```

`funcs.c` holds the translations (field offsets from the reference
disassembly), `flags.txt` the flag sets, and `compare.py` reads the OMF object
itself (`wdis` segfaults in this image) and masks far-call operands. The image
defaults to `fx9-v1196/watcom:2.0-win16`; override with `WATCOM_IMAGE`.
Objects land in `build/experiments/watcom/fN.obj`, numbered by line of
`flags.txt`.

## Result (2026-12-11)

0 of 10 functions match under any of the 10 flag sets (`-0`/`-2`/`-3`,
`-od`/`-os`/`-ot`/`-ox`, `-of+`, `-zdp`, `-r`).

What already matches: the Pascal calling convention. Watcom's `__pascal`
reads every argument from the same `[bp+N]` slot as Delphi and returns with
the same `retf N`/`ret N`, for near and far procedures, word, byte, far
pointer and by-value record arguments.

What does not:

- **Prologue.** Delphi frames every function with a result with `enter N, 0`
  / `leave` (the one procedure, `ClearByteBuffer`, gets `push bp; mov bp, sp`
  and `leave`); Watcom emits
  `push bp; mov bp, sp` (and `sub sp, N`) under every flag set tried.
- **Function result.** Delphi stores the result to `[bp-1]`/`[bp-2]` and
  reloads it. Watcom keeps it in a register when optimizing; at `-od` it
  spills it twice and saves `si`/`di`.
- **Segment and index registers.** Without `-zdp` Watcom loads far pointers
  with `lds` and clobbers DS. With `-zdp` it uses `les … es:[…]` like Delphi,
  but indexes through BX where Delphi uses DI. Register choice is not
  controllable outside call boundaries (`#pragma aux`).
- **Arithmetic.** `mod 4` is a real `idiv` in Delphi and an `and`-based
  sequence in Watcom; `+ 2` is `inc ax; inc ax` against `add ax, 2`.
- **Booleans.** Delphi branches to `mov al, 0` / `mov al, 1` and stores
  the result; Watcom inverts the branches and tail-shares the return.

The shared calling convention means Watcom-compiled C can call, and be called
by, Delphi-compiled code. Byte identity would need a code generator that
emits Delphi's prologue, result slot, ES:DI addressing and unoptimized
arithmetic, which Watcom's does not; the rest would be inline assembly.
