# Win16 target layout

`segments.json` records zero-based `index`, one-based NE segment `number`, file offsets, extents and flags from the local reference. Native procedure identities use zero-based `segment * 0x10000 + offset`; these are the addresses in `rebrew-functions.toml` and `src/main/function_structure.json`. See the [native format guide](../../docs/native-format.md).

Target `main` uses `MAIN`, `ne`, `x86_16` and `delphi-1.0`. Compile all of `src/main/HOLIDAY.DPR`. Per-function C/COFF linking is inapplicable.

Rebrew 6.20's `build layout` emits PE linker scaffolding and rejects NE input. No fake PE `rebrew-layout.toml` or extracted byte blobs are supplied. `rebrew doctor` therefore warns about the absent PE layout package; the whole-program Delphi build and NE comparison are the applicable checks.
