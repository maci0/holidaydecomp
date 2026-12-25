# Negative results and unresolved codegen

A failed probe rejects only its spelling and inputs. See [old notebooks](research-history.md) and [how to resume a bounded probe](investigation.md).

| Family | Observed obstacle | Required next evidence |
| --- | --- | --- |
| Word-sized dispatch receiver | Native `mov di,es:[di+9]` + indirect call differs from far-pointer `les` | Exact receiver/layout and source type without inventing allocation ([VMT probes](calling-convention.md#inherited-object-vmt-probes-language-mechanism-only)) |
| Borrowed stack destination | Probes for `6:0x0263` and `17:0x3A19` (interior of `17:0x39B1`) lost borrowed arg use or cleanup | Complete caller chain and stack ownership (receipts historical) |
| Pointer forwarding | Word pushes vs `les`/register pushes pass equal 4 B values with different code | Tested parameter/source view with identical ABI |
| Frame temporaries | Boolean/result/local choices shift `enter` size or spill offsets | Complete local/result-slot map and single controlled declaration edit |
| Empty callback frame | Empty event body can drop reserved local | Retain known local and verify compiled callback extent |
| Symbol retention | Unreachable body gets stripped | Documented reachability control distinct from native roots |

`docs/signature-recovery-codegen.md` in the [private archive](research-history.md#private-archive-lookup) records why cleanup-size arity and far-pointer guesses failed (current lessons in [calling convention](calling-convention.md); its count table is historical).

Change one compiler input at a time and keep a passing control. For recovered game code, never use inline assembly, postlink rewriting, copied bytes, guessed types or altered masks to claim EXACT. Original SDK assembly and unchanged pinned SDK members follow separate rules in [AGENTS.md](../AGENTS.md#project-rules) and do not count as recovered game code.

`2:0x2225` is a 204-byte aggregate return taking two value-record parameters: its 433-byte probe matches outside one closed copy-helper operand (candidate only; see [record-return finding](findings.md#recover-aggregate-record-addition-2026-11-12)).

### Graphics SDK reconstruction and probes

- [READBMP.PAS](../src/probes/graphics/READBMP.PAS) + [test_graphics_recovery.py](../tools/test_graphics_recovery.py): 10 complete bodies (1,118 bytes, including 501-byte `TBitmap.ReadStream`) checked against German retail with explicit call, API, canvas-list, class-ref and exception bindings and unchanged virtual slots (signatures/image fields from pristine Delphi 1 metadata; bitmap-canvas fields from constructor/users).
- [GRAPHRSC.PAS](../src/probes/graphics/GRAPHRSC.PAS) + [test_graphics_resources.py](../tools/test_graphics_resources.py): 5 global functions + 2 helpers (624 bytes: color conversion/naming, palette invalidation, canvas handle deselection, allocation), binding stock SDK calls, non-owning views, and all 37 color-table entries/far strings. Combined probes: 17 complete functions, 1,742 bytes, no stubs or inline asm.
- Normal builds stage the complete [GRAPHICS.PAS](../src/runtime/GRAPHICS.PAS) via `tools/prepare_build_inputs.py` (unlinked SDK declarations may keep empty bodies).
- [SDKPRIM.INC](../src/runtime/SDKPRIM.INC) + [test_sdk_primitives.py](../tools/test_sdk_primitives.py): symbolic asm reconstructions of SDK `GetHashCode` (24 bytes) and `BlockCompare` (26 bytes) with compiler frames/returns, matching members 392 and 400 of checksum-pinned Delphi 1 `GRAPHICS.DCU` (not a verbatim-source claim; separate from game code).
- [test_graphics_provider.py](../tools/test_graphics_provider.py): compiles against pristine Controls/Forms DCUs, checks retained bodies, empty canvas hook, file-sharing mode and segment flags, packages with checksum-pinned W8LOSS, and verifies all 672,992 German bytes (SHA-256 `dfdfe07f7cc34cc1717c1a1419f2ab773a13d074e8bbcb0d33659c3e6575dd07`; raw link stays separate).

Two edition-specific variants keep English's stock SDK behavior (does not prove English reference equality, and file equality does not replace runtime testing).
