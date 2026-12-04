# Source tree

Both language builds compile the shared program in `main/HOLIDAY.DPR`.
The English configuration selects `ENGLISH`. Language-dependent code belongs
behind conditional compilation in those shared units.

| Directory | Ownership |
| --- | --- |
| `main/` | Shared game program and Pascal units, ordered for the native compiler |
| `main/forms/` | German form model and generated text snapshots |
| `english/forms/` | English form model and generated text snapshots |
| `english/` | English native function inventory |
| `data/` | Canonical owner-specific Pascal initializers and text icon model |
| `runtime/` | Runtime providers and provenance-reviewed SDK primitives |
| `main/library/` | Compiler compatibility declarations |

Edit Pascal generation through `tools/gen_tree.py` and its anchored patch tool.
Edit initializers in `data/`. The build stages local includes and resources into
`main/`. Existing unit order, include lookup and native form unit names affect
reproduction and require complete comparisons after changes.

## Naming measurements

Run `uv run --frozen python tools/naming_stats.py` from the repository root.
The report counts unique declaration spellings within each tracked source file.
Repeated declarations in different files count separately. The line-based scan
excludes inline declarations and does not establish semantic correctness.

The first snapshot contains 701 address-based or generic placeholder spellings,
510 explicit unknown or layout spellings, and 7,289 descriptive candidates.
These categories include SDK declarations. Review candidates against their
callers and storage owners before treating their names as established.
