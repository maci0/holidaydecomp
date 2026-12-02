# Build and compare

[Current work](TODO.md) records the validation scope; [measurement](measurement.md) defines what each result establishes.

## Prerequisites

Use Git, Make, Docker and the exact Python/uv/Rebrew versions in [.python-version](../.python-version), [pyproject.toml](../pyproject.toml) and [uv.lock](../uv.lock). The compiler is the `delphi-1.0` profile from [rebrew-project.toml](../rebrew-project.toml), running the stock Delphi 1 compiler in Docker.

```sh
uv sync --frozen
docker info
uv run --frozen rebrew toolchain pull delphi-1.0
uv run --frozen rebrew doctor --json
```

Existing toolchain installations can be reused: skip the pull when `uv run --frozen rebrew toolchain status delphi-1.0` reports the image is present. Rebrew's optional analysis-tool warnings, and its warning about the absent PE layout package (`rebrew build layout` is PE-only; see [layout notes](../layout/main/README.md)), do not mean those tools are required for the Delphi build.

## Local inputs

Supply your own German reference at `original/holiday.exe`. The reference SHA-256 and rebuilt SHA-256 for the last measurement are recorded in [status.json](../status.json); [native format](native-format.md) covers other editions.

The reference is needed to regenerate the inventory, the tracked Pascal units (`tools/gen_tree.py` reads it) and the local data-only units. Original executables, media, compiler files, raw reference extracts and compiled resources stay ignored. The [tracked form model](forms.md) contains no binary artwork.

## Source checks

```sh
make check
uv run --frozen rebrew init --check
```

These run on an asset-free checkout. Native integration checks skip if their reference/build inputs are absent. A green source-only run does not establish native execution or byte equality.

## Whole-program reconstruction

```sh
make generate
make metadata
make build
make compare
make status-measure
make check
```

`make generate` rewrites the tracked [function_structure.json](../src/main/function_structure.json) inventory, reapplying the reviewed [extent merges](../src/main/function_merges.toml), renders the tracked form model and packs local `HOLIDAY.RES`, generates local `POOLS.PAS`, `TABLES.PAS`, zero-storage `DATAVAL.PAS` views and per-unit data includes, regenerates the tracked Pascal units and copies [templates/REACH.PAS](../templates/REACH.PAS) to `src/main/REACH.PAS`. [Forms](forms.md#edit-and-rebuild) owns the form edit flow. `make build` runs [build.sh](../build.sh), which repeats `make generate` before compiling; the separate first step refreshes sources for `make metadata`.

`build.sh` passes the compiler switch `-$S-` (stack checking off), retains raw DCC output at `bin/main/HOLIDAY.EXE` and packages it as `dist/HOLIDAY.EXE` using stock W8LOSS. `make compare` reads the packaged image. Native source regressions and compiler maps continue to use the raw image. Retain the switch during comparisons. Compile the complete [HOLIDAY.DPR](../src/main/HOLIDAY.DPR); PE/COFF per-function linking is not the target's build convention.

For serialized generation/build/comparison:

```sh
uv run --frozen python tools/regen_build_compare.py
```

The wrapper treats a differing image as a comparison result; read its output. A successful wrapper exit does not mean the images are equal. `make compare` itself reports a differing image with exit 1.

## Stock executable optimizer

The original W8LOSS 1.0 tool is preserved with the complete CD in
[archaic-toolchains/delphi10-cd](https://github.com/archaic-toolchains/delphi10-cd).
Its CD compiler equals the pinned DCC executable byte for byte. An isolated
DOSBox run reproduces the reference's alignment, iterated data representation
and trimmed segment tails. The build runs the same stock optimizer through
Rebrew's existing hardened container runner and DOSBox wrapper. It downloads
only the immutable CD tool, verifies its SHA-256 before caching or running it
and keeps the cache in ignored `toolchain/W8LOSS.EXE`. A mismatched cache is
rejected without replacement. There is no host execution fallback.

Each run keeps a fresh raw-input copy, optimizer copy, output and logs under
`build/w8loss-*`. Only a successful run with a parseable NE output replaces
`dist/HOLIDAY.EXE`; failures preserve the previous package. The raw DCC image
is never replaced by the optimizer. Status measurements name the packaged
artifact and retain both input and output hashes. This packaging step assigns
no per-function byte verdicts.

[The optimizer finding](findings.md#2026-12-02-stock-w8loss-and-complete-cd-preservation)
and [preservation receipt](evidence/w8loss-preservation.json) record the inputs,
comparison and limits of the initial isolated experiment. The build integration
has its own [finding](findings.md#2026-12-02-reproducible-stock-optimizer-stage).

The [German SDK and bitmap-stream finding](findings.md#german-sdk-and-bitmap-stream-residual-2026-12-02)
records the remaining Graphics source change and the rejected import-order probe.
Those experiments preserve the compiler pins and do not replace stock libraries.

## Runtime scope

The tree is a research build, not a validated playable game. It contains empty callbacks. `CallersInit` fragments are omitted at unit initialization, and the program does not link REACH, POOLS or TABLES. `LoadData` is used only by a compiler calibration probe. Keep retention probes in private compile-only artifacts. The complete native main block now has instruction and operand checks; see the [startup finding](findings.md#native-program-startup-without-retention-loaders-2026-12-01). [Remaining work](TODO.md) owns live UI and gameplay validation.

The [independent probe evidence](independent-probe.md) records additional native
source constraints and an unresolved Wine heap-buffer file-I/O diagnostic. It is
not evidence that this application build has run successfully.

## Cleanup

`make clean` removes compiled output (`build`, `bin`, `output`, `dist`), caches (`.rebrew`, `.ruff_cache`, `.pytest_cache`, `__pycache__` under `tools/`), ignored `.scratch/` experiments, extracted data units, `HOLIDAY.RES` and the generator manifest `src/main/.gen_tree_files`. It preserves reconstructed Pascal, tracked form layouts, metadata, the knowledge base and the last measured status receipt. [test_project.py](../tools/test_project.py) checks that it keeps Pascal, form sources, `rebrew-functions.toml` and `STATUS.md` and removes `DATAVAL.PAS`, `build/` and `.scratch/`.
