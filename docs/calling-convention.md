# Delphi 1 calling convention

Read the native stack and use the stock compiler to test a proposed declaration. [Codegen patterns](codegen-patterns.md) owns source-shape effects, and [findings](findings.md) links concrete examples.

## Frames and arguments

For a frame beginning with `push bp; mov bp,sp`, a near return places the nearest argument word at `[bp+4]`; a far return places it at `[bp+6]`. A `ret N` or `retf N` states stack cleanup bytes, not the count or types of source parameters.

Delphi's Pascal argument order places earlier explicit formals higher in the argument area. A far pointer or LongInt uses two words. A byte-sized argument can still occupy a word-sized stack slot. Infer the kind from actual loads, signed extension, uses and caller evidence, not cleanup alone.

`les di,[bp+N]` reads a far pointer. `mov di,es:[di+9]` reads a word; replacing it with `les` changes both the value kind and generated call shape.

## Hidden receiver and results

A method's implicit Self is also a far pointer. In the reviewed event families it occupies `[bp+6]`, with explicit arguments above it. Thus `retf 8` can consume Self plus Sender even when Sender is unread. Forwarding `[bp+6]` in a published method often forwards Self; do not relabel it as an explicit parameter.

## Mouse event frames

The Delphi 1 mouse callbacks have distinct layouts, and a body that forwards two words does not by that act forward Sender. The measurements below come from a compiled DCC1 probe whose body references every formal distinctly, so each formal emits a load at its true frame offset; the probe was compiled in minimal and Forms builds, and the native `9:0x2955` MouseMove body corroborates the offsets by testing `byte [bp+0xE],8` (Shift) and `les di,[bp+6]` (Self). Offsets are measured from the probe, not inferred from `retf` sizes.

For `MouseDown`/`MouseUp` (`retf 0x10`):

| Argument | Slot |
| --- | --- |
| Self | `[bp+6]` offset / `[bp+8]` segment |
| Y | `[bp+0xA]` |
| X | `[bp+0xC]` |
| Shift | `[bp+0xE]`, byte (`test 8`) |
| Button | `[bp+0x10]`, byte |
| Sender | `[bp+0x12]` offset / `[bp+0x14]` segment |

For `MouseMove` (`retf 0xE`):

| Argument | Slot |
| --- | --- |
| Self | `[bp+6]` offset / `[bp+8]` segment |
| Y | `[bp+0xA]` |
| X | `[bp+0xC]` |
| Shift | `[bp+0xE]`, byte |
| Sender | `[bp+0x10]` offset / `[bp+0x12]` segment |

The native `9:0x286B`/`9:0x287D` bodies push `[bp+0xC]` then `[bp+0xA]`: X then Y, not Sender, whose slots are never read there. The forwarded pair is a two-word value whose callee-side kind (two Words, LongInt, or pointer-shaped) is not settled by the push order; the callee contract is a separate question from the event frame layout.

A VCL close notification has `Sender: TObject; var Action: TCloseAction`. Together with Self, the two far arguments explain the reviewed `retf 0xC` (12-byte) close-handler frame. The Action reference and enum width matter; a Sender-only declaration changes the ABI.

Integer, LongInt and Boolean results can reserve hidden local slots and be reloaded into AX, DX:AX or AL. `enter K,0` includes compiler-created temporaries/results; do not choose source locals from K alone.

## Signedness and arithmetic

`cbw` sign-extends AL into AX. It is not zero extension, and it supports a ShortInt interpretation when a byte argument becomes an index. The [DATEN flag setters](findings.md#signed-flag-index) retain this distinction.

LongInt multiplication through the runtime helper is numeric arithmetic, not evidence for a pointer type. Preserve low-32-bit behavior and overflow-check settings when comparing the [volume expression](findings.md#numeric-volume).

## Near and far declarations

Delphi 1 interface declarations are far in the measured families; a nearby `{$F-}` alone does not turn that public declaration into the required private near routine. The generator's near marker and implementation placement are therefore part of the source contract. Caller stack slots and return cleanup must be checked together.

## Inherited-object VMT probes (language mechanism only)

A nonvirtual ancestor holding 9 data bytes places the VMT word at receiver+9; a compiled DCC1 probe (`mov di,es:[di+9]`) reproduces the native byte form at `4:0x32C0` exactly. Each preceding virtual method adds 4 bytes to the dispatch slot: first virtual `lcall [di+8]`, sixth virtual `lcall [di+0x1c]` = 8 + 5x4. A minimal illustrative shape (scratch-only, not a native type claim) is:

```pascal
TBase = object F0, F1, F2, F3, F4, F5, F6, F7, F8: Byte; procedure InitBase; end;
TDerived = object(TBase)
  procedure Virt0; virtual;
  function Hit(Second, First: Word; P: Pointer): Boolean; virtual;
end;
```

That probe's packed record placed the derived object at +0x1DD (421+2+2+52=477) against target +0x1DB, and its push/field forms still differ; both remain open. Native type identity, ancestor and method names stay unknown. Method: single DCC1 compiles of minimal probe units, disassembled with capstone and Rebrew's NE loader; no raw game bytes cited.

The reconstruction-only opaque view in the committed 4:0x32C0 source (receiver +0x1DB, VMT+9, slot +0x1C) was footprint-tested in standalone private Forms probes (compiler profile delphi-1.0, `-B -$S- -GS`), not in the committed HOLIDAY link. Without the view the probe totals 125234 bytes code / 3376 bytes data; with it, 125292 / 3376, so the view adds 58 bytes of code and no data. DGROUP is byte-identical in both (2402 bytes on disk, 3376 bytes minalloc, 88 fixups), and the named receiver offsets are unchanged. No receipt is retained: the probe wrote ignored `.scratch/micro-10/probes/vmtfootprint/RECEIPT.txt`, which `make clean` deletes. Treat these figures as a historical observation until the probe is rerun and its receipt is kept in `docs/evidence/`.

The unchanged-DGROUP result covers only this non-allocating instance-view spelling in standalone probes. It does not generalize to all virtual types (Forms/TForm VMT lives in library data), claims no original VMT identity or extent, and is not committed HOLIDAY link proof: the Far22C6 operand stays unresolved (`lcall 0,0xFFFF`) in the probe.
