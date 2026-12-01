# Independent Delphi probe evidence

This page records the independently compiled Pascal work consolidated from
[the source probe](https://github.com/maci0/openholiday/tree/f723a1e/delphi).
The generated units in [src/main](../src/main) remain this project's source
owner. Matching an isolated probe does not verify those units or the linked game.

## Accepted source constraints

The probe used stock Delphi Compiler 8.0 with `-B -GD` and the same Win16
compiler image. Its checks compared complete routine bodies, then resolved
changed call, literal and data operands to their intended targets. Negative
controls changed targets, globals or constants and had to fail. Library target
prefix checks establish only the compared prefixes, not complete library identity.

These findings apply to the canonical reconstruction:

- Calendar fields are bytes at object offsets +4/+5 and a word at +6. The
  constructor loads twelve `string[15]` month names. Stream methods transfer
  the date in three writes/reads of 1, 1 and 2 bytes.
- Serialized grid planes are full-sized. Region rows stride 502 bytes; the
  smaller terrain plane is 126 by 126 bytes. Coordinate cache DS:5536 holds
  11 by 61 pairs of signed words, initialized with the original loop order.
- The initialized DGROUP must be expanded before interpreting addresses.
  DS:1572 starts five-word screen-layout records; the first is
  `(0, 0, 0, 640, 479)`. Bitmap filename order does not determine handle order:
  toolbar on/off are DS:6006/600A, information/status DS:600E/6012, scrollbar
  thumb DS:6016, tracks DS:601A/601E and arrow sheets DS:6022..602E.
- Placement footprints have 127 allocated 16-byte records (`$7F0` bytes).
  A field used as a signed divisor must retain its width and signedness even
  when its name is unresolved.
- Overview `FormKeyDown` contains a nested scroll helper at one-based
  seg24:4C59. Its static-link argument is part of the ABI; it is not a separate
  public method. Complete return instructions, including both `retf` operand
  bytes, belong to each native extent.

The earlier probe also placed the recovered utility prefix at its original
segment offsets. It did not reproduce the game's complete unit order, globals,
startup or executable hash. Use [measurement](measurement.md) for this project's
current evidence; no probe result is promoted into managed EXACT/RELOC status.

## Win16 file-I/O diagnostic

A Wine 11.23 virtual-desktop run constructed a heap calendar and checked its
getters before and after writing. The recovered stream wrapper and direct
heap-field writes both produced four zero bytes. A global record filled from
the same getters wrote the expected `0f01cc07` (15 January 1996).

| Buffer | Write path | Captured bytes |
| --- | --- | --- |
| Heap calendar | Original-shape wrapper and three transfers | `00000000` |
| Heap calendar fields | Three direct transfers | `00000000` |
| Global record | One four-byte transfer | `0f01cc07` |

The constructor, getters, Self/stream stack slots, field offsets and RTL write
callee were checked. The complete shared BlockRead/BlockWrite body matched
outside verified `InOutRes` addresses. No source-level mismatch was found.
A Wine selector/context problem at `int 21h` is a hypothesis, not an established
root cause. Reading the already-zero output is not an independent read test.

Next controls: write the existing global calendar through its unchanged
three-transfer method, then read a known-good date into the heap calendar.
Trace DS:DX and Wine's translated buffer at the interrupt if that still isolates
the heap. Keep the recovered Pascal unchanged; copying through globals would
conceal the failing boundary. Gameplay, rendering and native Windows 3.1 runtime
execution remain unverified.
