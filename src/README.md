# Source tree

All editions build `main/HOLIDAY.DPR`. `EXPANDED` selects the code of 1997, `ENGLISH` or `ERWEITERT` its edition ([table](../docs/build.md#build-the-retail-editions-from-source)). DPR/unit dependencies select edition units; conditionals handle in-unit differences.

| Directory | Ownership |
| --- | --- |
| `main/` | Shared game program and reconstructed retail Pascal units, ordered for the native compiler |
| `win32/` | Win32 data-span support unit (`SPANDATA.PAS`) shared by 32-bit Classic and Plus |
| `plus/` | Plus-only units (`PLUSVIEW`, `PLUSKEYS`, `PLUSTEXT`, `FRAMES`, `PERFVIEW`, plus `lan/` and `achievements/`) |
| `forms/` | Canonical form model with overrides per edition |
| `forms/main/`, `forms/english/`, `forms/erweitert/`, `forms/japan/` | Generated text snapshots |
| `english/`, `erweitert/` | Native function inventories of the 1997 games (`japan` has the code of `english`) |
| `data/` | Canonical owner-specific Pascal initializers and text icon model |
| `art/` | HD wood and network keys, rendered by `tools/render_hd_art.py` in Blender |
| `runtime/` | Runtime providers and provenance-reviewed SDK primitives |
| `probes/graphics/` | Standalone Pascal units compiled by Graphics verification tests |
| `main/library/` | Compiler compatibility declarations |

Edit Pascal directly in `main/` and initializers in `data/`; the build stages local includes/resources into `main/`. Unit order, include lookup and form unit names affect output and require full comparisons after edits.

## Naming measurements

`uv run --frozen python tools/naming_stats.py` acquires the project lock and scans declaration sites across tracked `.pas`, `.dpr` and `.inc` files under `src/` (including SDK declarations): inline/multiline headers, parameters, types, constants, variables, arrays, record/class members (declarations and definitions counted separately).

Performs two file-local passes (with/without `EXPANDED` and `ENGLISH`), reading includes independently of the dependency graph (so English-only units can contribute to both passes). Combined totals count each site once; reports per-pass, per-kind, per-file counts and source hashes. Categories reflect spelling patterns only (address/positional placeholders, explicit unknown/layout names, loop/coordinate names, descriptive candidates); validate descriptive candidates against callers/owners/native evidence.

## Naming snapshot

4 December 2026 scan (66 tracked Pascal files, including SDK declarations and probes):

| Category | Combined | German define pass | English define pass |
| --- | ---: | ---: | ---: |
| Address or positional placeholders | 0 | 0 | 0 |
| Unknown or layout names | 1,130 | 1,086 | 1,091 |
| Conventional loop or coordinate names | 1,142 | 1,136 | 1,128 |
| Descriptive candidates | 17,928 | 17,645 | 17,481 |
| Total | 20,200 | 19,867 | 19,700 |

Classifier-rule changes can shift counts without Pascal renames (current rules catch more address-encoded types/members and avoid `Head1`/`Head2` false positives; under these rules `v0.17.0` had 2,248 placeholders vs 0 here). Positional type names outside these patterns and explicit unknown storage still require review; rerun after edits.

## Opening the project in Delphi 1

`main/HOLIDAY.DPR` is the Delphi 1 project. In a disposable staging directory, run `uv run --frozen python tools/prepare_build_inputs.py` (German `HOLIDAY.RES`), or with `english` (`HOLIDAYE.RES`) or `erweitert` (`HOLIDAYX.RES`) as argument, to stage owner includes, `SDKPRIM.INC` and the compiled form/icon RES beside the DPR (checked-in DFM snapshots document the model; the project loads the RES).

1. **File > Open Project** → staged `HOLIDAY.DPR` from a DOS-compatible directory.
2. **Options > Project > Compiler**: disable stack checking (`-$S-`). **Directories/Conditionals**: add `EXPANDED;ENGLISH` to **Conditional Defines** for English or `EXPANDED;ERWEITERT` for German expanded (none for German 1996). Saving writes `HOLIDAY.OPT`.
3. **Compile > Build All** when changing edition/settings; preserve DPR `uses` order, form creation order and published RTTI names.
4. Use matching Delphi 1 Win16 RTL/VCL, resolving staged `GRAPHICS.PAS` + `SDKPRIM.INC` ahead of stock `Graphics.DCU`, keeping stock SDK search paths and excluding `main/library`. Package with pinned W8LOSS for byte-identical EXEs.

Project format and menu names follow chapter 4 of [Borland's 1995 Delphi User's Guide](https://electronicsandbooks.com/edt/manual/Software/Borland/Delphi/Delphi%20-%20Delphi%20User%27s%20Guide%20-%20Delphi%20for%20Windows%20c19950123%20%5B466%5D.pdf#page=116). Staged DCC builds pass for all editions; graphical IDE/form-designer sessions are untested.
