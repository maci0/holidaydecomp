# Build from C

`tools/pas2c.py SRC_DIR OUT_DIR` losslessly translates every `.PAS`, `.INC` and `.DPR` in `SRC_DIR` into C-like syntax (`begin`/`end` → braces, `if( ... )`, `switch`, `==`, `!=`, C strings/hex, `/* */` comments, preserving whitespace); `pas2c.to_pas` restores Pascal identically (`tools/test_pas2c.py` verifies every unit). Because declarations, sets and ranges remain Pascal and only Delphi 1 reproduces shipped bytes, `build_from_c.py` lowers back to Pascal and compiles:

```sh
uv run --frozen python tools/build_from_c.py
```

Stages a copy in `.scratch/c-build`, regenerates `src/main` from C, builds both targets, and prints `MATCH` if both `dist` EXEs match `status.json` SHA-256 hashes (else exit 1).

## Routines compiled by a C compiler

`src/c/<area>/<name>.c` contains real C routines grouped into `game/` (`accounting.c`, `construction.c`, `map.c`, ...), `render/` (`graphics.c`, `map_render.c`, `bitmap_controls.c`) and `ui/` (per-window: `build_menu.c`, `finance_menu.c`, ...). Line 1 names the Pascal unit (`/* BAUMENU.PAS: ... */`, read by `tools/cbuild/sources.py`); each file has a sibling header, and `src/c/include` holds `rtl.h`, `vcl.h`, `win16.h`, `data.h` (DGROUP by offset), `types.h` and `platform.h`.

Compiled with `-ml -p` (functions default to far pascal, pointers to far). `platform.h` defines fixed-width types (Borland C++ 3.1 lacks `<stdint.h>`), `NEAR`/`FAR`/`CDECL` (empty on other compilers), and non-Borland variables for Borland pseudo-registers (`_AX`, `_DL`, ...). `types.h` macros (`FAR_CELL`, `MAKE_LONG`, ...) expand to register-pinned spellings under `__BORLANDC__` and plain expressions elsewhere.

Forms are structs named after their Pascal classes (unit header, starting with `TFormFields` from `vcl.h`). UIBASE controls (`TBitmapControl` and descendants) nest their parent struct first so inherited calls pass `&Self->Control`. Virtual calls use `VMT_METHOD` (controls) or `TGraphic__LoadFromFile`/`TWinControl__SetFocus` (VCL). English-only form fields sit under `#ifdef ENGLISH`.

### Lowering passes (`tools/cbuild/`)

Lines under `#ifdef ENGLISH` are selected before expansions. Except `case` ranges, source is C89 (`lint-c.sh` enforces `-Wdeclaration-after-statement`; `tools/cbuild/translate.py` emits matching spelling).

- **Loops (`tools/cbuild/loops.py`, `asmopt.py`)**: `while` and list `for` are top-tested (`pretested_loops` hoists Borland's bottom test). Counted `for (I = A; I <= E; I++)` (or `>=`/`I--`, braces required) is lowered by `loops.py` to terminate after `I = E`, then `rotate_loops` lays out Delphi's entry jump, top increment and bottom `jne` (`I` ends at `E`, not `E + 1`; do not read `I` afterward). Constant bounds use literals or uppercase macros; non-constant bounds get a pre-entry check. Few `for (;;)` remain (to prevent statement merging or non-top exits).
- **Switches (`tools/cbuild/cases.py`)**: `switch` lowers to Delphi's `AL`/`AX` comparison chain in source label order (order affects bytes). Borland compiles natively: ≥5 labels covering half their range (jump table in both), fallthrough/mid-arm `break`/non-final `default`, or a lone `0`/empty arm. Range labels `case 'A' ... 'Z':` (gcc extension, spaces required) never become tables. Selector type picks register and signedness (e.g. `switch ((int)Mode)` for signed comparison of `uint16_t`); build demands a cast if ambiguous.
- **Returns (`tools/cbuild/results.py`)**: `return X;` lowers to Delphi's result local loaded at a single exit. Explicit `Result` stays where a path leaves it unset, a macro writes it, or code rereads it.
- **Arms (`tools/cbuild/arms.py`, `asmopt.py`)**: `-O-` plus per-arm `_CX = N` (dropped by `asmopt.py`) prevent Borland from tail-merging `if`/`switch` arms (`arms.py` omits braces on some arms, so only `lint-c.sh` catches multi-statement unbraced macros). `AdvanceActorEventState` omits `_CX` on `case` arms due to Borland table limits.
- **Locals and frames (`tools/cbuild/locals.py`)**: Delphi allocates top-down in declaration order (even-aligning >1-byte vars). `locals.py` reverses them into struct `L` (declaration order affects bytes). `Unused` vars (`(void)Unused;`) hold dead slots; routines with inner-block declarations stay unrewritten; `##`-built names are unseen. `with` pointers (`With...`) copy via `ES:DI`; union `Shared` aliases a string with another local. Comments before a definition tell `asmopt.py` what the C cannot say: `/* FRAME n */` (frame size where unused original slots differ), `/* REF ARGS */`/`/* VALUE ARGS */` (variables or pointers passed; also on declarations), `/* STRING RESULT */` (returns a Pascal string or record; also on declarations), `/* IF CHAIN */` (`if`s, not a `case`), `/* ADD NEGATIVE n */` and `/* ADD n SUBTRACT k */` (constants added as written). `ODD(X)` is Pascal's `Odd`; `TRY`, `EXCEPT`, `FINALLY` and their `END_` macros are its exception blocks (`rtl.h`).
- **Table stores (`tools/cbuild/stores.py`)**: plain `Map[X][Y] = F(X);` computes the RHS into the first free register (`DX` for 1 varying subscript, `CX` for 2, `SI` for 3; `DL`/`CL` for byte; `DX` for 2 in DGROUP; stack via `rtl.h` `LONG_STORE` for 32-bit; sums form in `AX` even for bytes). Skips constants, `DI`-only cells (DGROUP/frame array by word var), 32-bit cells in a calling row, and lone params of inlined `static` routines. If a macro stores its param with some constant callers, registers wrap other args. Explicit registers remain where the cell macro names one or type is unclear.
- **Operands (`tools/cbuild/operands.py`)**: non-memory/non-constant RHS evaluates first into `DX`, `CX`, or `SI` via `types.h` `RIGHT_FIRST(Register, Left, Op, Right)` (skipping lone macro/inline params, register operands and byte-byte comparisons). 32-bit RHS uses stack helpers (`LONG_SUM`, `LONG_GREATER`, ... in `rtl.h`) unless Borland matches; 16-bit RHS uses stack (`WORD_SUM`, `INT_REMAINDER`, ...) if LHS calls or exhausts registers. Source retains 10 `RIGHT_FIRST` (in macros) and one each of `LONG_AT_LEAST`, `INT_QUOTIENT`, `WORD_SUM`.
- **Sums and based tables (`tools/cbuild/sums.py`, `tools/cbuild/based.py`)**: `sums.py` wraps sums in `types.h` `UNFOLDED(Sum)` (`AX`) to block Borland constant folding, index folding, 8-bit byte-cast sums and zero-flag reuse (kept in source for macro params and a few loads). `based.py` rewrites non-zero-based Pascal tables like `Ratings[Actor - 1]` to `(Ratings - 1)[Actor]`.
- **Objects and field compares (`tools/cbuild/objects.py`)**: `TObject` args (including `FreeMem` pointers), e.g. `Refresh(Form->Image)`, become `*(TObject *)&Form->Image` to push in place; 16-bit var comparisons with pointer fields (`X < Self->Width`) preload `AX`.
- **Subscripts (`tools/cbuild/cells.py`)**: `Map[X][Y]` and `Steps[Plane][Row][Column]` compute the last index first into `DX`/`CX`/`SI` via `MAP_CELL`, `FAR_CELL`, `FAR_CELL3` (`types.h`) and `NEAR_CELL` (DGROUP). Skips constant indexes, `&cell`, calling rows, dividing byte rows, and near tables with word-var rows or stores. Macros called with both constant and variable indexes count as constant (`MENU_BOUND` vs `CONTROL_BOUND`). Enclosing-frame tables (`ENCLOSING_VALUE`) scale the index in `AX`. One `MAP_CELL` remains in source (dead comparison Borland would drop).

### Build and linking pipeline

`tools/c_build.py` inlines headers, compiles with Borland C++ 3.1 (`-S -ml -p -2 -O- -r- -w-par`), rewrites assembly (`tools/cbuild/asmopt.py`), assembles with Open Watcom `wasm`, lengthens Delphi forward jumps (`tools/cbuild/reach.py`), patches objects (`tools/cbuild/delphify.py`), and links via `external` + `{$L}`:

```sh
uv run --frozen python tools/c_build.py            # build both EXEs, compare hashes
uv run --frozen python tools/c_build.py --check DUMMY   # per-routine EXACT/diff, by Pascal unit
uv run --frozen python tools/cbuild/callees.py         # after --check: every call and data reference names the original target
tools/cbuild/lint-c.sh                                 # clang-format, cppcheck, and gcc for every edition
```

`src/c/cppcheck.supp` documents byte-match-required suppressions (unused vars, word views of longs, kept uninitialized read). gcc only checks syntax (`-fsyntax-only`); code runs only as 16-bit.

Because Delphi places `{$L}` code at segment end, each C file covers a suffix of its unit in ascending `/* ADDRESS: MAIN ... */` order through the last routine, staged as `C<UNIT[:7]>.INC` (rebrew's delphi16 stage skips `.obj` siblings). `Type__Method` maps to object symbol `TYPE@METHOD` (`Self` is last param). Files compile twice (`-DENGLISH` second; German-only code sits under `#ifndef ENGLISH`).

`#ifdef SPLICE` routines bypass DCC linking: in German builds, Pascal becomes an exact-size filler (BASM calls, C-only typed-constant reads, or Pascal bodies for code literals/class refs so smart linking retains them), and `tools/cbuild/link.py` writes C code and threads NE fixups, allowing System helpers and arbitrary placement (English keeps Pascal).

## The English and HD editions

The full build does not link C into the English spliced routines or the HD game. This
compares them with that edition's code instead:

```sh
./build.sh english && uv run --frozen python tools/c_build.py --check --edition english
./build.sh hd && uv run --frozen python tools/c_build.py --check --edition hd
```

The first compares with `original/holiday_en.exe` and needs `bin/english/HOLIDAY.MAP`; the
second with the 16-bit HD game built from the Pascal, `dist/HOLIDAYHD.EXE`, which is kept
only for this comparison. Currently all
1289 and 1300 routines match. `tools/cbuild/editions.py` finds a routine by its bytes in its
unit, or elsewhere where the HD source moved it, and fails if a name in the C stands for two
addresses or for another routine. A name used once for the wrong variable is not noticed.

HD code sits under `#ifdef HD`, always with `ENGLISH`. A routine only the English game has is
under `#if defined(SPLICE) && defined(ENGLISH)` and marked `/* ADDRESS: ENGLISH ... */`; one
only the HD game has carries no address.

`CODE_TEXT("...")` is a Pascal string constant. Delphi puts those of a routine right before its
code, each once, and the build finds them there; a macro with one therefore stands after the
routine's `ADDRESS` comment.

`HDVIEW`, `HDTEXT`, `PERFVIEW` and `HOLIDAY.DPR` have no C, nor do the empty state hooks of
`MIDIPLAY`, `MAPTOOLS` and `WAVEFX`. Win32 and LAN code stays in the Pascal.

## Checks and limits

Full builds run `tools/cbuild/callees.py` first, failing unless every C call/data name matches the original target and relocated sites/jump tables match. Currently all 1267 routines across 36 units build from C with both EXEs matching (1187 linked, 80 spliced).

Limits: DCC rejects System standard routines as `EXTRN` (`GetMem`, `FreeMem`, `Move`, `FillChar`, `Copy`, `Random`: "Error 52: Invalid EXTRN definition"), string/file/LongInt helpers are unnamed, and constructors like `TBitmap.Create` fail identically (System methods like `TObject.Free` and cross-unit routines link); string-result functions use a different ABI.

An earlier mechanical transpile in [experiments/p2c](../experiments/p2c) compiles no unit.
