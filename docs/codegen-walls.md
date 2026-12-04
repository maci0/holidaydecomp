# Negative results and unresolved codegen

A failed spelling rejects that spelling under those inputs. It does not prove the compiler can never express the native shape. [Research history](research-history.md) retains the old notebooks; [investigation guide](investigation.md) describes how to resume a bounded probe.

| Family | Observed obstacle | Required next evidence |
| --- | --- | --- |
| Word-sized dispatch receiver | Native `mov di,es:[di+9]` followed by an indirect call differs from a far-pointer `les` spelling | Exact receiver/layout and source type without inventing an allocation; probe results in [calling convention](calling-convention.md#inherited-object-vmt-probes-language-mechanism-only) |
| Borrowed stack destination | Older probes for `6:0x0263` and `17:0x3A19` (an interior address of the inventoried procedure `17:0x39B1`) could not preserve both borrowed argument use and cleanup | Complete caller chain and stack ownership; receipts are historical |
| Pointer forwarding | Word pushes and `les`/register pushes use the same four-byte value but differ in code | A tested parameter/source view with the same ABI |
| Frame temporaries | Boolean/result/local choices produce different `enter` sizes or spill offsets | A complete local/result-slot map and one controlled declaration change |
| Empty callback frame | An empty event body can lose the native reserved local | Retain the known local and prove the compiled callback extent |
| Symbol retention | A correct-looking body disappears when unreachable | A documented reachability control, kept distinct from native roots |

The old signature notebook (`docs/signature-recovery-codegen.md` in the [private archive](research-history.md#private-archive-lookup)) explains why cleanup-size arity guesses and far-pointer guesses failed. Its current lessons are in [calling convention](calling-convention.md); its entire historical count table is not a present-day verdict.

Before broad sweeps, fix one compiler input at a time and preserve a successful control. For recovered game bodies, do not introduce assembly, postlink rewriting, copied function bytes, guessed types or changed masks to turn an unresolved candidate into an exact claim. Original SDK assembly and unchanged pinned SDK members follow the separate provider rules in [AGENTS.md](../AGENTS.md#project-rules); they do not count as recovered game code.

`2:0x2225` is now explained by a 204-byte aggregate return with two value-record parameters. The complete 433-byte probe agrees outside its one closed copy-helper operand; the source is still a candidate, not a raw linked verdict. See [the record-return finding](findings.md#recover-aggregate-record-addition-2026-11-12).

The modified Graphics bitmap stream family has a separate Object Pascal
reconstruction probe in [READBMP.PAS](../src/probes/graphics/READBMP.PAS).
[Its native compiler test](../tools/test_graphics_recovery.py) compares ten complete
bodies covering 1,118 bytes, including the 501-byte `TBitmap.ReadStream`, against
the German reference. It binds direct calls, public API providers, canvas-list
storage, class references and exception tables explicitly, leaving virtual slots
unchanged. The private signatures and internal-image field layouts come from the
pristine Delphi 1 interface metadata; bitmap-canvas implementation field roles
come from their native constructor and users.

[GRAPHRSC.PAS](../src/probes/graphics/GRAPHRSC.PAS) and its
[resource compiler test](../tools/test_graphics_resources.py) add five complete
global functions and two helpers covering 624 bytes: color conversion and naming,
palette invalidation, canvas handle deselection and memory allocation. Their
explicit operands bind stock SDK operations and non-owning resource views; all
37 semantic color-table entries and their far string references are checked.
Together the isolated probes cover 17 complete functions totaling 1,742 native
bytes without placeholder bodies or inline assembly.

The isolated probes remain evidence for their individual contracts. The normal
build now uses the complete reconstructed [GRAPHICS.PAS](../src/runtime/GRAPHICS.PAS),
which the tree generator stages alongside the game units. Its retained code,
constants, class layouts and source order reproduce the German reference.
Unlinked SDK declarations can retain empty bodies; they do not enter that image.

[SDKPRIM.INC](../src/runtime/SDKPRIM.INC) reconstructs the original SDK's two
assembler primitives, `GetHashCode` and `BlockCompare`, using symbolic
instructions and compiler-generated frames and returns. Their complete 24-byte
and 26-byte outputs match members 392 and 400 of checksum-pinned Delphi 1
`GRAPHICS.DCU`; this is not a claim of verbatim original source text. The
[SDK primitive test](../tools/test_sdk_primitives.py) checks complete member
hashes, independently links the stock provider, and checks near-call cleanup
and source placement. This SDK assembly is separate from recovered game code.

The [provider checks](../tools/test_graphics_provider.py) compile against pristine
Controls and Forms DCUs. They check the retained bodies, native empty canvas hook,
file-sharing mode and complete segment flags, then package the actual German
program with the checksum-pinned W8LOSS optimizer and compare every file byte.
The packaged German EXE matches all 672,992 reference bytes and SHA-256
`dfdfe07f7cc34cc1717c1a1419f2ab773a13d074e8bbcb0d33659c3e6575dd07`.
The raw linker output remains separate from the packaged image.

Two edition-specific routine variants preserve the current English build's stock
SDK behavior. This compatibility does not establish English reference equality.
Compilation and file equality do not constitute runtime testing.
