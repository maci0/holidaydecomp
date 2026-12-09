# p2c: Pascal to C

Tries to transpile the committed units to C with
[p2c](https://github.com/FranklinChen/p2c) 2.02.1 (revision `e310946`) and
compile the result with gcc. Nothing in the build or the gates depends on it.

```sh
experiments/p2c/run.sh
```

The script clones and builds p2c under `build/experiments/p2c/src`, translates
each tracked `src/main/*.PAS` unit plus `src/runtime/GRAPHICS.PAS` in Turbo
Pascal mode, runs `gcc -std=gnu17 -fsyntax-only` on each output, and writes
`build/experiments/p2c/report.txt`.

## Result (2026-12-09)

No unit translates to C that compiles, so no C build of the game exists.

- 46 units, 3,168 routine headers. p2c finished 41 units, crashed on 3
  (BAUEN, REACH, START) and hit the 60-second timeout on 2 (ANIM, EREIGN).
- p2c reads Turbo Pascal 6 `object` types, not Delphi `class` types. It stops
  at the first class declaration, so form units and GRAPHICS emit no
  functions. About 304 function headers came out in total, mostly from
  procedural units (MAP 64, ABRECHNE 43, WORLDOBJ 30, SESSION 24), each file
  carrying up to 1,193 p2c warnings (ANIM).
- Every emitted C file includes a header for a Delphi or Windows unit that has
  no C counterpart (`extctrls.h` 14 units, `wintypes.h` 12, `mplayer.h` 9,
  `sysutils.h` 3, `classes.h` 2, `mmsystem.h` 1) or for a game unit p2c never
  produced (`ubermenu.h`, `gfx.h`, `datviews.h`).
- p2c ignores `{$IFDEF}` directives (its note 218), so it reads both edition
  arms and cannot select German or English.

Getting further would need a Delphi front end (classes, properties,
`try`/`except`, `is`/`as`, published methods), C stand-ins for the VCL units
and the Win16 API, and a Win16 target toolchain. p2c provides none of these.
