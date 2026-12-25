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
macros such as `FAR_CELL` and `MAKE_LONG` keep the register-pinned spelling the byte match
needs under `__BORLANDC__` and give other compilers the plain expression.

Every form
the C reads is a struct named after its Pascal class (in the unit's header, starting with
`TFormFields` from `vcl.h`), and the UIBASE controls (`TBitmapControl` and the objects
built on it) nest their parent struct first, so a method passes `&Self->Control` where
Pascal calls the inherited one. Virtual calls go through `VMT_METHOD` (controls) or
`TGraphic__LoadFromFile`/`TWinControl__SetFocus` (VCL objects); forms with English-only
fields declare them under `#ifdef ENGLISH`, as the Pascal does.

Loops are ordinary C. A `while`, or a `for` along a list, is tested at the top as in
Delphi: `asmopt.py`'s `pretested_loops` moves Borland's test up from the bottom.
`for (I = A; I <= E; I++)` (or `>=` with `I--`) is Pascal's counted loop.
`tools/cbuild/loops.py` spells it out before Borland reads it, as a loop that ends
after the pass with `I = E`, and `rotate_loops` lays that out as Delphi does (entry
jump, increment first, bottom `jne`). `I` therefore keeps the value `E` after the
loop, where plain C leaves `E + 1`; code must not read it there. The loop needs
braces. A constant bound uses numbers or macros in capitals; Delphi tests any other
range once before the loop. Few `for (;;)` remain, where Borland would merge
repeated statements or the exit is not a test at the top.

A `switch` is Pascal's `case`. Delphi loads the selector into `AL` or `AX` and
compares it with the labels in turn, so `tools/cbuild/cases.py` spells it out that
way, in source order: label order is part of the match. Borland compiles these itself:

- at least five labels that fill half their range, a jump table in both compilers;
- arms that fall through or `break` from their middle, or a `default` that is not last;
- a lone label that is 0 or has an empty arm.

A label may be a range, `case 'A' ... 'Z':` (gcc's extension, spaces required); such a
`switch` never becomes a table. The selector's declared type gives the register and
whether a range is compared as signed: `switch ((int)Mode)` where Delphi compares a
`uint16_t` as signed. The build asks for a cast where it cannot tell.

A function returns its value directly, `return X;`. Delphi keeps the result in a
variable and loads it at the one exit; `tools/cbuild/results.py` adds that variable and
the jumps. `Result` stays in the source where a path leaves it unset, a macro stores it
or the code reads it again.

Delphi compiles every arm of an `if` or `switch` to its own end; Borland merges tails that
are alike. The flag `-O-` stops most of that, and `tools/cbuild/arms.py` ends each arm with
an instruction of its own, `_CX = N`, which `asmopt.py` drops. It puts an arm without braces
in some, so only `lint-c.sh` notices a macro of several statements that lacks them.
`AdvanceActorEventState` has too many arms for a table of Borland's: its `case` arms go
without.

Delphi gives variables their places in the frame from the top down, in the order of their
declarations; one larger than a byte starts at an even offset. Borland orders them its own
way, so `tools/cbuild/locals.py` puts them in a struct, `L`, first declared last. The order
of declarations is part of the match. `Unused` variables, marked `(void)Unused;`, hold
places the original never uses. A routine stays as it is where an inner block
declares a variable. Names a macro builds with `##` are not found. A `with` pointer
is named `With...`: Delphi copies it through `ES:DI`. A union named `Shared` holds a
string and another variable that reuses its bytes.

A routine has the frame its variables need. Comments before a definition tell `asmopt.py`
what the C cannot say:

- `/* FRAME n */`: the size where the original differs, for variables it never uses.
- `/* REF ARGS */`, `/* VALUE ARGS */`: whether variables or pointers are passed; also on a declaration.
- `/* STRING RESULT */`: a function returning a Pascal string or record; also on a declaration.
- `/* IF CHAIN */`: the comparisons are `if`s, not a `case`.
- `/* ADD NEGATIVE n */`, `/* ADD n SUBTRACT k */`: constants Delphi adds as written.

`ODD(X)` is Pascal's `Odd`, and `TRY`, `EXCEPT` and `FINALLY` with their `END_` macros are
its exception blocks (`rtl.h`).

A store to a table cell is an ordinary assignment, `Map[X][Y] = F(X);`. Delphi
computes the value first and holds it in the first register the address leaves free:
`DX` with one subscript that varies, `CX` with two, `SI` with three (`DL`, `CL` for a
byte; `DX` for two in a table of the data segment), a 32-bit value on the stack. A sum is
formed in `AX` even for a byte. `tools/cbuild/stores.py` adds that step, with the
pseudo-routine `LONG_STORE` of `rtl.h` for 32 bits. It leaves alone constants, cells that
`DI` alone reaches (an array in the data segment or the frame, by a word variable), a
32-bit cell in a row that calls a routine, and a lone parameter of an inlined `static` routine. Where a macro stores its parameter and
some uses pass a constant, the register goes around the other arguments. The registers remain in
the source where the cell's own macro names one or its type is unclear.

Arithmetic uses plain operators. Delphi needs the right operand in memory or as a
constant, so one it must compute comes first and waits in a register the left operand
leaves free: `DX`, then `CX`, then `SI`. `tools/cbuild/operands.py` writes that order
with the macro `RIGHT_FIRST(Register, Left, Op, Right)` of `types.h`. The 16-bit rule
leaves alone a lone parameter of a macro or an inlined routine, operands that name a
register, and comparisons of two bytes. A 32-bit right operand waits on the stack,
written with `LONG_SUM`, `LONG_GREATER` and the like of `rtl.h`; forms that Borland
orders as Delphi does stay. A 16-bit one waits there too, with `WORD_SUM`,
`INT_REMAINDER` and the like, where the left operand calls a routine or leaves no
register. Ten uses of `RIGHT_FIRST` remain in the source, in macros where the rule cannot
tell, and one each of `LONG_AT_LEAST`, `INT_QUOTIENT` and `WORD_SUM`, where the rule gives
other code.

Delphi adds term by term; Borland gathers the constants of a sum, puts one of an index
into the address, computes a sum cast to a byte in 8 bits and uses the flags of one compared
with 0. `tools/cbuild/sums.py` holds such a sum in `AX` with the macro `UNFOLDED(Sum)` of
`types.h`. It remains in the source for a macro's parameter and a few loads. A Pascal table
that starts at another index than 0 is indexed as `Ratings[Actor - 1]`; there Delphi, too, puts
the difference into the address, and `tools/cbuild/based.py`, which lists these tables,
passes it on as `(Ratings - 1)[Actor]`.

A `TObject` is any object, or memory for `FreeMem`: a pointer in the C, 32 bits to Borland.
Where a variable is passed as one, `Refresh(Form->Image)`, `tools/cbuild/objects.py` reads it as
`*(TObject *)&Form->Image`, which Borland pushes from its place as Delphi does.

A 16-bit variable compared with a field behind a pointer, `X < Self->Width`, is loaded
into `AX` first, by the same module.

Tables are indexed as `Map[X][Y]` and `Steps[Plane][Row][Column]`.
Delphi computes the last index first and holds its offset in a register that the rest of
the address and a 32-bit value to store leave free: `DX`, then `CX`, then `SI`.
`tools/cbuild/cells.py` writes that with the macros `MAP_CELL`, `FAR_CELL` and
`FAR_CELL3` of `types.h`, and `NEAR_CELL` for a table in the data segment. Constant
indexes, addresses of cells, rows that call a routine, rows of bytes that divide, and
near tables whose row is a word variable or that are stored to stay. A macro used with both
constant and variable indexes counts as constant, hence `MENU_BOUND` beside
`CONTROL_BOUND`. In a table whose address is in the frame of an enclosing routine
(`ENCLOSING_VALUE`), Delphi scales the one index first, in `AX`. One `MAP_CELL` remains in the source,
in a comparison that is never true and that Borland would drop.

Lines under `#ifdef ENGLISH` are chosen before these expansions.

Apart from `case` ranges the C is C89 (Borland C++ 3.1), so declarations open their block;
`lint-c.sh` checks that with `-Wdeclaration-after-statement`. `tools/cbuild/translate.py` emits the same spelling.

`tools/c_build.py` inlines the headers and compiles each file with Borland C++ 3.1
(`-S -ml -p -2 -O- -r- -w-par`), rewrites the assembly with
`tools/cbuild/asmopt.py`, assembles it with Open Watcom `wasm`, lengthens the forward
jumps Delphi would (`tools/cbuild/reach.py`), patches it with `tools/cbuild/delphify.py`, and links the object into the Delphi build through
`external` declarations and `{$L}`:

```sh
uv run --frozen python tools/c_build.py            # build both EXEs, compare hashes
uv run --frozen python tools/c_build.py --check DUMMY   # per-routine EXACT/diff, by Pascal unit
uv run --frozen python tools/cbuild/callees.py         # after --check: every call and data reference names the original target
tools/cbuild/lint-c.sh                                 # clang-format, cppcheck, and gcc for every edition
```

`src/c/cppcheck.supp` lists, with reasons, the cppcheck findings the byte match
requires (unused variables, word views of longs, a kept uninitialized read). gcc
only type-checks the C (`-fsyntax-only`); the code runs only as the 16-bit
build.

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

## The English and HD editions

The full build does not link C into the English spliced routines or the HD game. This
compares them with that edition's code instead:

```sh
./build.sh english && uv run --frozen python tools/c_build.py --check --edition english
./build.sh hd && uv run --frozen python tools/c_build.py --check --edition hd
```

The first compares with `original/holiday_en.exe` and needs `bin/english/HOLIDAY.MAP`; the
second with the 16-bit HD game built from the Pascal, `dist/HOLIDAYHD.EXE`. Currently all
1289 and 1300 routines match. `tools/cbuild/editions.py` finds a routine by its bytes in its
unit, or elsewhere where the HD source moved it, and fails if a name in the C stands for two
addresses or for another routine. A name used once for the wrong variable is not noticed.

HD code sits under `#ifdef HD`, always with `ENGLISH`. A routine only the English game has is
under `#if defined(SPLICE) && defined(ENGLISH)` and marked `/* ADDRESS: ENGLISH ... */`; one
only the HD game has carries no address. `CODE_TEXT("...")` is a string constant the German
original lacks; others are `CODE_LITERAL(offset)`.

`HDVIEW`, `HDTEXT`, `PERFVIEW` and `HOLIDAY.DPR` have no C, nor do the empty state hooks of
`MIDIPLAY`, `MAPTOOLS` and `WAVEFX`. Win32 and LAN code stays in the Pascal.

## Checks and limits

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
string-result functions use a different calling convention.

An earlier attempt at a mechanical Pascal-to-C transpile, in [experiments/p2c](../experiments/p2c), compiles no unit.
