# Workflow traps

These are project-specific mistakes to avoid. Tool behavior and durable state belong in [workflow](workflow.md); confidence rules belong in [evidence](evidence.md).

## Source and cleanup

Generated reconstructed Pascal is tracked source: `.gitignore` and `make clean` must not touch it ([cleanup](build.md#cleanup) and its regression test).

Do not confuse generated authored code with extracted media/resource bytes. The tracked form model is asset-free and used by the resource build; raw reference extraction goes to ignored build output.

## Compiler and native addresses

Test syntax on the actual toolchain; modern Delphi conventions cannot be assumed ([comment syntax](codegen-patterns.md#comments-and-source-syntax)). One-based NE segment numbers, zero-based analytical indices, file offsets and live selectors are different values ([native addresses](native-format.md#native-addresses)).

A `retf 4` cleanup can describe one pointer, two words or a scalar, and far-call segment words can be placeholders; see [calls and relocations](native-format.md#calls-and-relocations) and [frames and arguments](calling-convention.md#frames-and-arguments).

## Counting and matching

A non-empty body is not a completed body, and a shape score or masked match is not raw byte identity. [Evidence rules](evidence.md) and [measurement](measurement.md) define coverage, linkage and overlap.

Archived headline scores and old assertion strings do not define the current metric. [Measurement](measurement.md) owns the definition and [status](../STATUS.md) owns current numbers.

## Checks and caches

Run the actual project gate and read which tests executed. A `-k` expression matching zero tests does not validate the change. A missing input that causes skips is a reported limitation. Use fresh images, plus the map from the same invocation when a probe build writes one; do not compare a stale probe while editing a different source.

Keep metadata writes, source edits and builds serialized. Retire bounded probes after recording their results, and preserve unique research rather than deleting it as a cache.
