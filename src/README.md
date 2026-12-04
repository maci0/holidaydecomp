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
| `probes/graphics/` | Standalone Pascal units compiled by the Graphics verification tests |
| `main/library/` | Compiler compatibility declarations |

Edit Pascal generation through `tools/gen_tree.py` and its anchored patch tool.
Edit initializers in `data/`. The build stages local includes and resources into
`main/`. Existing unit order, include lookup and native form unit names affect
reproduction and require complete comparisons after changes.

## Naming measurements

Run `uv run --frozen python tools/naming_stats.py` from the repository root.
The report counts declaration sites in tracked `.pas`, `.dpr`, and `.inc`
files under `src/`, including SDK declarations. It covers inline and
multiline headers, parameters, types, constants, variables, and record and
class members. An array contributes its declared name just like any other
type, variable, constant, or field. A routine declaration and its definition
are separate sites.

The scanner reads each file for German and English, with `ENGLISH` defined
for the English pass. The combined total counts a shared declaration once
and distinct declarations in both branches separately. Tracked includes
are scanned as standalone files. The report includes per-language,
per-kind, and per-file counts, plus the source hashes for the snapshot.

The four categories describe spelling patterns: address or positional
placeholders, explicit unknown or layout names, conventional loop or
coordinate names, and descriptive candidates. Validate candidate names
against callers, storage owners, or other native evidence before treating
their meaning as established.

## Naming snapshot

The integrated 4 December 2026 source has the following declaration-site counts.
The spelling rules identify candidates for review and carry no semantic verdict.

| Category | Earlier census | Current source |
| --- | ---: | ---: |
| Address or positional placeholders | 2,654 | 2,385 |
| Unknown or layout names | 1,050 | 1,044 |
| Conventional loop or coordinate names | 1,274 | 1,270 |
| Descriptive candidates | 15,127 | 15,440 |

Shared source counts once in the combined census. The current German pass has
2,187 placeholders and the English pass has 2,196. Both include SDK declarations.
Rerun the census after edits to obtain current counts.

## Opening the project in Delphi 1

`main/HOLIDAY.DPR` is already the Delphi 1 project. Work in a disposable
source staging directory. Run `uv run --frozen python tools/prepare_build_inputs.py`
from its root to place the canonical owner includes, `SDKPRIM.INC` and the
German `HOLIDAY.RES` beside the DPR. For English, run
`uv run --frozen python tools/prepare_build_inputs.py english`
there to encode the English form model and text icon into its resource
properties and icon. Keep either staged resource alongside the DPR when
opening it in Windows. The checked-in form snapshots document the resource
model. The project loads compiled form streams from the selected RES.

1. In Delphi 1, choose **File > Open Project** and open the staged
   `HOLIDAY.DPR` from its DOS-compatible project directory.
2. In **Options > Project > Compiler**, clear stack checking (DCC `-$S-`).
   In **Directories/Conditionals**, add `ENGLISH` to **Conditional Defines**
   for English and omit it for German. Delphi 1 saves project-specific
   settings in `HOLIDAY.OPT` when the project is saved.
3. Use **Compile > Build All** when switching languages or settings. The DPR
   starts with the stock `Forms` and `WinProcs` units, then `STATEIO` and
   `BACKGROU`. English adds `MIDIPLAY` immediately after `BACKGROU`; the
   remaining unit order is in the DPR and ends with `SEG24`. Keep that order,
   the application form creation order, and the published RTTI names intact.
4. Use the Delphi 1 Win16 RTL and VCL from the matching compiler installation.
   The staged `GRAPHICS.PAS` and `SDKPRIM.INC` supply the project's Graphics
   provider. Resolve it from the staged source before the stock Graphics DCU.
   Keep the stock SDK search paths for other dependencies and leave
   `main/library` out of the unit search path. Apply packaging with the pinned
   W8LOSS tool when checking complete German executable equality.

The project file format and option names come from chapter 4 of
[Borland's 1995 Delphi User's Guide](https://electronicsandbooks.com/edt/manual/Software/Borland/Delphi/Delphi%20-%20Delphi%20User%27s%20Guide%20-%20Delphi%20for%20Windows%20c19950123%20%5B466%5D.pdf#page=116).
The staged project has been compiled with DCC for both language branches. A
graphical IDE session and form-designer behavior have yet to be tested.
