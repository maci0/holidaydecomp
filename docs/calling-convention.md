# Delphi 1 calling convention

Read the native stack and test declarations with the stock compiler. See [source-shape effects](codegen-patterns.md) and [examples](findings.md).

## Frames and arguments

With `push bp; mov bp,sp`, the nearest argument word is at `[bp+4]` (near) or `[bp+6]` (far). `ret N` / `retf N` indicates stack cleanup bytes, not parameter count or types.

Pascal order puts earlier explicit formals at higher offsets. Far pointers and LongInts take two words; byte arguments can occupy word slots. Infer types from loads, sign extension, uses and caller evidence, not cleanup size alone.

`les di,[bp+N]` loads a far pointer; `mov di,es:[di+9]` reads a word (replacing it with `les` changes value kind and call shape).

## Hidden receiver and results

Implicit `Self` is a far pointer at `[bp+6]` in reviewed event families, below explicit arguments. `retf 8` can therefore consume `Self` + unread `Sender`; forwarding `[bp+6]` in a published method often forwards `Self`, not an explicit parameter.

## Mouse event frames

Offsets below come from a DCC1 probe referencing every formal distinctly (compiled in minimal and Forms builds), corroborated by native `9:0x2955` MouseMove (`byte [bp+0xE],8` for Shift; `les di,[bp+6]` for Self).

`MouseDown`/`MouseUp` (`retf 0x10`):

| Argument | Slot |
| --- | --- |
| Self | `[bp+6]` offset / `[bp+8]` segment |
| Y | `[bp+0xA]` |
| X | `[bp+0xC]` |
| Shift | `[bp+0xE]`, byte (`test 8`) |
| Button | `[bp+0x10]`, byte |
| Sender | `[bp+0x12]` offset / `[bp+0x14]` segment |

`MouseMove` (`retf 0xE`):

| Argument | Slot |
| --- | --- |
| Self | `[bp+6]` offset / `[bp+8]` segment |
| Y | `[bp+0xA]` |
| X | `[bp+0xC]` |
| Shift | `[bp+0xE]`, byte |
| Sender | `[bp+0x10]` offset / `[bp+0x12]` segment |

Native `9:0x286B`/`9:0x287D` push `[bp+0xC]` then `[bp+0xA]` (X then Y, never reading Sender). Push order alone does not settle whether the callee expects two Words, a LongInt or a pointer.

VCL close handlers take `Sender: TObject; var Action: TCloseAction`: with `Self`, the two far arguments explain `retf 0xC` (12 bytes). Action's `var` reference and enum width are part of the ABI.

Integer, LongInt and Boolean results can reserve hidden local slots reloaded into AX, DX:AX or AL. `enter K,0` includes compiler temporaries/results; do not infer locals from K alone.

## Signedness and arithmetic

`cbw` sign-extends AL into AX (supporting `ShortInt` indices, not zero extension); see [DATEN flag setters](findings.md#signed-flag-index).

Runtime LongInt multiplication is numeric arithmetic, not pointer evidence; preserve low-32 wrapping and overflow settings ([volume expression](findings.md#numeric-volume)).

## Near and far declarations

Interface declarations are far in measured families; `{$F-}` alone does not make a public declaration near. Near markers and implementation placement are part of the source contract; verify caller slots and return cleanup together.

## Inherited-object VMT probes (language mechanism only)

A nonvirtual ancestor with 9 data bytes places the VMT word at receiver+9; a DCC1 probe (`mov di,es:[di+9]`) matches native `4:0x32C0` byte-for-byte. Each prior virtual method shifts dispatch slots by 4 bytes (1st virtual `lcall [di+8]`, 6th `lcall [di+0x1c]` = 8 + 5x4). Scratch-only illustration (not a native type claim):

```pascal
TBase = object F0, F1, F2, F3, F4, F5, F6, F7, F8: Byte; procedure InitBase; end;
TDerived = object(TBase)
  procedure Virt0; virtual;
  function Hit(Second, First: Word; P: Pointer): Boolean; virtual;
end;
```

That probe's packed record placed the derived object at +0x1DD (421+2+2+52=477 vs target +0x1DB), and push/field forms still differ. Native type identity, ancestor and method names remain unknown (single DCC1 minimal probes, capstone + Rebrew NE loader; no raw game bytes cited).

The opaque reconstruction view in committed `4:0x32C0` (receiver +0x1DB, VMT+9, slot +0x1C) was footprint-tested in standalone Forms probes (`delphi-1.0`, `-B -$S- -GS`): 125234 bytes code / 3376 bytes data without vs 125292 / 3376 with (+58 bytes code, 0 data; DGROUP byte-identical: 2402 bytes on disk, 3376 minalloc, 88 fixups; receiver offsets unchanged). Receipt `.scratch/micro-10/probes/vmtfootprint/RECEIPT.txt` is deleted by `make clean`; treat as historical until rerun and stored in `docs/evidence/`.

This covers only non-allocating instance views in standalone probes; it does not generalize to all virtual types (Forms/TForm VMT lives in library data), claims no VMT identity/extent, and is not HOLIDAY link proof (`Far22C6` stays unresolved `lcall 0,0xFFFF`).
