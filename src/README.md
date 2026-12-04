# Source tree

Both language builds compile the shared program in `main/HOLIDAY.DPR`.
The English configuration selects `ENGLISH`. The DPR and unit dependencies
select the edition's Pascal units, and conditional blocks handle differences
within shared units.

| Directory | Ownership |
| --- | --- |
| `main/` | Shared game program and Pascal units, ordered for the native compiler |
| `forms/` | Canonical form model with English overrides |
| `forms/main/`, `forms/english/` | Generated German and English text snapshots |
| `english/` | English native function inventory |
| `data/` | Canonical owner-specific Pascal initializers and text icon model |
| `runtime/` | Runtime providers and provenance-reviewed SDK primitives |
| `probes/graphics/` | Standalone Pascal units compiled by the Graphics verification tests |
| `main/library/` | Compiler compatibility declarations |

Edit Pascal generation through `tools/gen_tree.py` and its anchored patch tool.
Edit initializers in `data/`. The build stages local includes and resources into
`main/`. Existing unit order, include lookup and native form unit names affect
reproduction and require complete comparisons after changes.

## Naming measurements

Run `uv run --frozen python tools/naming_stats.py` from the repository root.
The command takes the project lock before reading the generated source.
The report counts declaration sites in tracked `.pas`, `.dpr`, and `.inc`
files under `src/`, including SDK declarations. It covers inline and
multiline headers, parameters, types, constants, variables, and record and
class members. An array contributes its declared name just like any other
type, variable, constant, or field. A routine declaration and its definition
are separate sites.

The scanner makes two file-local passes over every tracked Pascal file,
starting with `ENGLISH` defined only for the English pass. It reads tracked
includes independently and ignores the unit dependency graph. A unit selected
only in the English build can therefore contribute to both passes. The combined
total counts each declaration site once across the two passes. The report
includes per-pass, per-kind, and per-file counts, plus the source hashes.

The four categories describe spelling patterns: address or positional
placeholders, explicit unknown or layout names, conventional loop or
coordinate names, and descriptive candidates. Validate candidate names
against callers, storage owners, or other native evidence before treating
their meaning as established.

## Naming snapshot

The 4 December 2026 scan covered 66 tracked Pascal files,
including SDK declarations and standalone probes.

| Category | Combined | German define pass | English define pass |
| --- | ---: | ---: | ---: |
| Address or positional placeholders | 0 | 0 | 0 |
| Unknown or layout names | 1,317 | 1,135 | 1,139 |
| Conventional loop or coordinate names | 1,138 | 1,132 | 1,124 |
| Descriptive candidates | 18,224 | 17,752 | 17,579 |
| Total | 20,679 | 20,019 | 19,842 |

The snapshot uses the current spelling rules. Changes to those rules can move
sites between categories without a Pascal rename. The classifier now recognizes
more address-encoded type and member names and avoids the `Head1`/`Head2` false
positives. With these same rules, `v0.17.0` has 2,248 placeholders; this snapshot
has zero classifier-detected placeholders. Positional type names outside these
patterns and explicit unknown storage still need evidence review. Rerun the census after edits to obtain current counts.

## Opening the project in Delphi 1

`main/HOLIDAY.DPR` is already the Delphi 1 project. Work in a disposable
source staging directory. Run `uv run --frozen python tools/prepare_build_inputs.py`
from its root to place the canonical owner includes, `SDKPRIM.INC` and the
German `HOLIDAY.RES` beside the DPR. For English, run
`uv run --frozen python tools/prepare_build_inputs.py english`
there to stage the English form model and text icon as `HOLIDAYE.RES`.
Keep the selected edition's resource alongside the DPR when opening it in
Windows. The checked-in form snapshots document the resource
model. The project loads compiled form streams from the selected RES.

1. In Delphi 1, choose **File > Open Project** and open the staged
   `HOLIDAY.DPR` from its DOS-compatible project directory.
2. In **Options > Project > Compiler**, clear stack checking (DCC `-$S-`).
   In **Directories/Conditionals**, add `ENGLISH` to **Conditional Defines**
   for English and omit it for German. Delphi 1 saves project-specific
   settings in `HOLIDAY.OPT` when the project is saved.
3. Use **Compile > Build All** when switching languages or settings. Keep
   the selected `uses` order from the DPR, the application form creation order,
   and the published RTTI names intact.
4. Use the Delphi 1 Win16 RTL and VCL from the matching compiler installation.
   The staged `GRAPHICS.PAS` and `SDKPRIM.INC` supply the project's Graphics
   provider. Resolve it from the staged source before the stock Graphics DCU.
   Keep the stock SDK search paths for other dependencies and leave
   `main/library` out of the unit search path. Apply packaging with the pinned
   W8LOSS tool when checking complete executable equality for either edition.

The project file format and option names come from chapter 4 of
[Borland's 1995 Delphi User's Guide](https://electronicsandbooks.com/edt/manual/Software/Borland/Delphi/Delphi%20-%20Delphi%20User%27s%20Guide%20-%20Delphi%20for%20Windows%20c19950123%20%5B466%5D.pdf#page=116).
The staged project has been compiled with DCC for both language branches. A
graphical IDE session and form-designer behavior have yet to be tested.
