Summary: review original Delphi unit boundaries and edition sharing
Signals: `src/main/HOLIDAY.DPR`, `src/main/*.PAS`, `docs/source-layout.md`

Check whether related routines, private data and types share an original unit or edition implementation using unit/form RTTI, procedure/data order, init, xrefs, maps, resources and edition diffs. Keep confirmed boundaries distinct from reconstruction choices; never merge unrelated units for file count or fake merges via implementation includes.

For each candidate, audit interfaces, `uses`, form resources, init/finalization, code placement and metadata bindings; preserve Delphi 1 compiler and build order. Preview source-organization/metadata actions, apply one bounded change at the generator owner, compare reference layouts/imports if available, and verify both builds per [review index](README.md). If output shifts, investigate or revert and record the uncertainty.
