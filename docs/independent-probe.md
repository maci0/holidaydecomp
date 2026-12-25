# Independent Delphi probe evidence

Independent Pascal receipts from [the source probe](https://github.com/maci0/openholiday/tree/f723a1e/delphi). [src/main](../src/main) owns project source; isolated matches verify neither those units nor the linked game.

## Accepted source constraints

Built with stock Delphi Compiler 8.0 (`-B -GD`, same Win16 image), comparing complete bodies, resolving changed call/literal/data operands to targets, and requiring negative controls (altered targets/globals/constants) to fail. Library prefix checks establish only those prefixes, not full library identity.

Applicable constraints:

- Calendar fields: bytes at +4/+5, word at +6; constructor loads twelve `string[15]` month names; stream methods transfer 1, 1 and 2 bytes.
- Serialized grid planes are full-sized: region rows stride 502 bytes; smaller terrain plane is 126×126 bytes; coordinate cache DS:5536 holds 11×61 signed-word pairs initialized in original loop order.
- Expand initialized DGROUP before interpreting addresses. DS:1572 begins five-word screen-layout records (first: `(0, 0, 0, 640, 479)`). Bitmap filename order ≠ handle order: toolbar on/off DS:6006/600A, info/status DS:600E/6012, scrollbar thumb DS:6016, tracks DS:601A/601E, arrow sheets DS:6022..602E.
- Placement footprints: 127 allocated 16-byte records (`$7F0` bytes). Signed-divisor fields must retain width and signedness even when unnamed.
- Overview `FormKeyDown` has a nested scroll helper at one-based seg24:4C59; its static-link argument is part of the ABI (not a public method). Complete return instructions (including both `retf` operand bytes) belong to each native extent.

This probe placed the utility prefix at original offsets without reproducing unit order, globals, startup or EXE hash. See [measurement](measurement.md); probe results are not promoted to EXACT/RELOC.

## Win16 file-I/O diagnostic

Under Wine 11.23 virtual desktop, heap-calendar writes via both the recovered stream wrapper and direct fields wrote `00000000`, while a global record filled from the same getters wrote `0f01cc07` (15 January 1996):

| Buffer | Write path | Captured bytes |
| --- | --- | --- |
| Heap calendar | Original-shape wrapper and three transfers | `00000000` |
| Heap calendar fields | Three direct transfers | `00000000` |
| Global record | One four-byte transfer | `0f01cc07` |

Constructor, getters, Self/stream slots, field offsets, RTL write callee and shared BlockRead/BlockWrite (outside `InOutRes`) all matched with no source mismatch. Under Wine 11.23 (new WoW64), DOS transfers into heap buffers reach `int 21h` with DS set to DGROUP instead of the buffer selector ([runtime validation](findings.md#wine-runtime-validation-2026-12-09)): a traced heap read overwrote DGROUP; the zero heap writes are consistent with the same substitution (write path untraced). 32-bit Wine 8.0 runs the game correctly (probe not repeated there). Keep the recovered Pascal unchanged.
