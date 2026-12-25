# p2c: Pascal to C

Attempts to transpile committed units via [p2c](https://github.com/FranklinChen/p2c) 2.02.1 (`e310946`) and syntax-check with gcc. No build or gate depends on it.

```sh
experiments/p2c/run.sh
```

Clones/builds p2c in `build/experiments/p2c/src`, translates `src/main/*.PAS` and `src/runtime/GRAPHICS.PAS` in Turbo Pascal mode, runs `gcc -std=gnu17 -fsyntax-only`, and writes `build/experiments/p2c/report.txt`.

## Result (2026-12-09)

Zero units compile as C:

- 46 units, 3,168 routine headers: 41 finished, 3 crashed (BAUEN, REACH, START), 2 timed out at 60 s (ANIM, EREIGN).
- p2c supports Turbo Pascal 6 `object`, not Delphi `class`: stops at the first class declaration (form units and GRAPHICS emit 0 functions; ~304 headers total, mostly procedural units: MAP 64, ABRECHNE 43, WORLDOBJ 30, SESSION 24; up to 1,193 warnings in ANIM).
- Every output includes missing Delphi/Windows headers (`extctrls.h` 14, `wintypes.h` 12, `mplayer.h` 9, `sysutils.h` 3, `classes.h` 2, `mmsystem.h` 1) or ungenerated game headers (`ubermenu.h`, `gfx.h`, `datviews.h`).
- Ignores `{$IFDEF}` (note 218), merging German and English arms.

Progress would require a Delphi front end (classes, properties, `try`/`except`, `is`/`as`, published methods), C VCL/Win16 stand-ins, and a Win16 toolchain.
