# Build from C

`tools/pas2c.py SRC_DIR OUT_DIR` translates every `.PAS`, `.INC` and `.DPR` in
`SRC_DIR` into C syntax (`begin`/`end` as braces, `if( ... )`, `switch`, `==`,
`!=`, C strings and hex, `/* */` comments), keeping all whitespace. The
translation is lossless: `pas2c.to_pas` restores the Pascal exactly. Only
Delphi 1 reproduces the shipped bytes and no C compiler accepts the output
(declarations, sets and ranges stay Pascal), so building the C means lowering
it back and compiling that:

```sh
uv run --frozen python tools/build_from_c.py
```

It stages a project copy in `.scratch/c-build`, replaces `src/main` with Pascal
regenerated from the C, builds both targets and prints `MATCH` when each
`dist` EXE has the reference SHA-256 from `status.json` (exit 1 otherwise).
`tools/test_pas2c.py` checks the round trip of every unit.

## Routines compiled by a C compiler

`src/c/<area>/<name>.c` holds routines written in real C, grouped as `game/`
(simulation and data: `accounting.c`, `construction.c`, `map.c`, ...), `render/`
(`graphics.c`, `map_render.c`, `bitmap_controls.c`) and `ui/` (one file per window:
`build_menu.c`, `finance_menu.c`, ...). Each file names its Pascal unit on its first
line (`/* BAUMENU.PAS: ... */`, read by `tools/cbuild/sources.py`) and has its
header beside it; `src/c/include` holds the shared `rtl.h`, `vcl.h`, `win16.h`,
`data.h` (the data segment by offset), `types.h` and `platform.h`.

The build
compiles with `-ml -p`, so a plain function is far pascal and a plain pointer far;
`platform.h` gives the fixed-width types (Borland C++ 3.1 has no `<stdint.h>`) and
the `NEAR`, `FAR` and `CDECL` exceptions, empty for other compilers, where Borland's
register pseudo-variables (`_AX`, `_DL`, ...) become ordinary variables. `types.h`
macros such as `EXTENT(First, Last)` keep the register-pinned spelling the byte match
needs under `__BORLANDC__` and give other compilers the plain expression.

Every form
the C reads is a struct named after its Pascal class (in the unit's header, starting with
`TFormFields` from `vcl.h`), and the UIBASE controls (`TBitmapControl` and the objects
built on it) nest their parent struct first, so a method passes `&Self->Control` where
Pascal calls the inherited one. Virtual calls go through `VMT_METHOD` (controls) or
`TGraphic__LoadFromFile`/`TWinControl__SetFocus` (VCL objects); forms with English-only
fields declare them under `#ifdef ENGLISH`, as the Pascal does.

Loops Delphi tests at the
top are `for (;;) { if (...) break; ... }`: a C `while` puts the test at the bottom and
changes the bytes. Pascal `for` loops are `for (I = A;; I++) { ...; if (I == E) break; }`,
which `asmopt.py`'s `rotate_loops` lays out as Delphi does (entry jump, increment first,
bottom `jne`).

The C is C89 (Borland C++ 3.1), so declarations open their block;
`lint-c.sh` checks that with `-Wdeclaration-after-statement`. `tools/cbuild/translate.py` emits the same spelling.

`tools/c_build.py` inlines the headers and compiles each file with Borland C++ 3.1
(`-S -ml -p -2 -O -r- -w-par`), rewrites the assembly with
`tools/cbuild/asmopt.py`, assembles it with Open Watcom `wasm`, lengthens the forward
jumps Delphi would (`tools/cbuild/reach.py`), patches it with `tools/cbuild/delphify.py`, and links the object into the Delphi build through
`external` declarations and `{$L}`:

```sh
uv run --frozen python tools/c_build.py            # build both EXEs, compare hashes
uv run --frozen python tools/c_build.py --check DUMMY   # per-routine EXACT/diff, by Pascal unit
uv run --frozen python tools/cbuild/callees.py         # after --check: every call and data reference names the original target
tools/cbuild/lint-c.sh                                 # clang-format, cppcheck, and gcc in all three configurations
```

`src/c/cppcheck.supp` lists, with reasons, the cppcheck findings the byte match
requires (frame pad members, word views of longs, a kept uninitialized read). gcc
only type-checks the C (`-fsyntax-only`); the code runs only as the 16-bit
build. `PositionAndShowInfoBox` in `ui/info_box.c` is fenced from clang-format:
asmopt reads its statement line layout.

Delphi places linked code at the end of the unit's code segment, so each file
must cover a suffix of its unit: routines in ascending `/* ADDRESS: MAIN ... */`
order, ending at the unit's last routine. The object is staged as
`C<UNIT[:7]>.INC` because rebrew's delphi16 stage copies no `.obj` siblings.
A C name `Type__Method` is the object-file name `TYPE@METHOD`, so C can call
and define Delphi methods (`Self` is the last parameter).

Each file is
compiled twice, the second time with `-DENGLISH`; routines that are German-only
in the Pascal sit under `#ifndef ENGLISH`.

Routines under `#ifdef SPLICE`
skip the DCC link: in the German build their Pascal becomes a filler of the
C code's exact size (BASM calls, reads of typed constants only C uses, a Pascal
body for code-segment literals or game class references, so smart linking keeps what the Pascal kept), and
`tools/cbuild/link.py` writes the C code into it and threads its fixups into
the NE relocation chains, so they may call System helpers and sit anywhere in a
unit (the English EXE keeps their Pascal).

First the full build runs
`tools/cbuild/callees.py`, which fails unless every call and data name in the C
resolves to the original's target and every routine's relocated sites and jump
tables equal the original's. Currently all 1267 routines, in 36 units, build from
C with both EXEs matching: 1187 are linked and 80 spliced into the built EXE.

Known limits: DCC rejects every System
standard routine as an EXTRN (`GetMem`, `FreeMem`, `Move`, `FillChar`, `Copy`,
`Random`: "Error 52: Invalid EXTRN definition"), and string, file and LongInt
helpers have no name at all, so a unit's C suffix stops at the first routine
that uses one (constructors such as `TBitmap.Create` fail the same way; System methods such as `TObject.Free` and other units' routines
link);
string-result functions use a different calling convention; `-O` deletes
empty-branch jumps Delphi keeps.

An earlier attempt at a mechanical Pascal-to-C transpile, in [experiments/p2c](../experiments/p2c), compiles no unit.
