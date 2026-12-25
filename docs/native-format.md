# Native format and addresses

The German reference is 16-bit Windows 3.1 **NE** with an MZ stub (not Win32 PE; Windows 95 compatibility does not imply PE). Keep separate hashes and inventories for other languages and patches.

It has 35 NE segments: program code 0–24, library/runtime 25–33, DGROUP 34 (zero-based). See [unit map](units.md) and [ownership evidence](source-layout.md#ownership-evidence).

## Native addresses

Analytical addresses pack a **zero-based segment index** and offset under the `MAIN` Rebrew namespace (neither a file offset nor a protected-mode selector):

```text
20:0x2453 -> 20 * 0x10000 + 0x2453 -> MAIN.0x00142453
```

NE headers number segments from one; [segments.json](../layout/main/segments.json) records both `index` (zero-based) and `number` (one-based) with `index_base`.

Source lookup (generated comments use lowercase hex; `-i` matches both):

```sh
git grep -n -i -F '{ ADDRESS: MAIN 0x00142453 }' -- src/main
```

[rebrew-functions.toml](../rebrew-functions.toml) holds bindings and native sizes; [function_structure.json](../src/main/function_structure.json) holds discovery extents. Unreconstructed identities stay unbound; bound empty scaffolds do not prove behavior.

## Calls and relocations

Far-call segment words can be relocation placeholders: resolve the NE fixup and target segment before naming a callee (same offset in different segments ≠ same callee). Convert internal fixups' one-based segment numbers to zero-based indices, and check operand widths and near/far returns before choosing a Pascal signature ([decompile.py](../tools/decompile.py) and Rebrew's NE loader).

## DGROUP and mapped bytes

Reference DGROUP stores 11,641 bytes and allocates 30,598 bytes (remainder loader-initialized). DS-relative offsets are not instruction VAs; read heap/stack/code allocation fields from the parsed header per segment.

Physically short code tails completed by mapped zero bytes stay distinct from on-disk bytes ([physical and mapped tails](codegen-patterns.md#physical-and-mapped-tails)).
