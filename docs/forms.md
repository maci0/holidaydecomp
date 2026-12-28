# Form reconstruction

[German](../src/forms/main/README.md), [English](../src/forms/english/README.md), [German expanded](../src/forms/erweitert/README.md) and [Japanese-disc](../src/forms/japan/README.md) indexes list layouts, shared Pascal owners, handlers and bound native addresses from their metadata namespaces.

## What is tracked

[layouts.json](../src/forms/layouts.json) preserves component/property order, Delphi wire types, geometry, labels, fonts and event names. Properties store the values/wire types of the German 1996 game. Optional overrides change the value, wire type or both: `expanded` for all 1997 games, then `english`, `erweitert` or `japan` for one of them. All four editions have 23 forms, 82 components and 137 event connections. Compared with the 1996 game, `english` differs in 92 property values (four wire types), `japan` in 82 (four) and `erweitert` in 32 (one).

| Target | Generated snapshots | Local resource | Comparison reference |
| --- | --- | --- | --- |
| main | [German](../src/forms/main/README.md) | src/main/HOLIDAY.RES | original/holiday.exe |
| english | [English](../src/forms/english/README.md) | src/main/HOLIDAYE.RES | original/holiday_en.exe |
| erweitert | [German expanded](../src/forms/erweitert/README.md) | src/main/HOLIDAYX.RES | original/holiday_erw.exe |
| japan | [Japanese disc](../src/forms/japan/README.md) | src/main/HOLIDAYE.RES | original/holiday_jp.exe |

Each form class occurs once. The model omits binary properties; the normal build supplies the application icon and main-window `Icon.Data` from the textual icon model. Forms use RCDATA (type 10), icon image uses numeric ID 1/type 3, and MAINICON directory uses type 14. External bitmaps, movies and sounds remain separate.

## Edit and rebuild

```sh
make forms
make build
```

Edit JSON first. `make forms` renders the snapshots and callback indexes of all editions without reference EXEs. `./build.sh <target>` packs the resource in the table. All use `src/data/icon.json`; the icon group of `japan` has 0xC0 in its reserved byte. Delphi receives resolved resources because DFM has no Pascal preprocessing; each snapshot covers one edition.

Component-roster or handler-name edits also require reviewing Pascal form units and native class layout. Callback validation rejects unimplemented handlers without inferring private fields or original allocations.

`tools/gen_forms.py --import-reference` reads the four references, checks their shared tree and imports nonbinary properties (`--force` to overwrite). Render one edition with `--target NAME` or all with `make forms`; `--resource` optionally restores omitted payloads for local reference research.

[dfm_extract.py](../tools/dfm_extract.py) writes reference views to ignored `build/forms-reference/`. Pack raw form streams locally:

```sh
uv run --frozen rebrew binary forms original/holiday.exe --pack-res build/reference-forms.RES --json
```

Use `make build` to compile the tracked model and restore the local icon.

## What a form does not establish

Decoding or round-tripping proves structure and wiring, not event bodies (which may be empty stubs), runtime class layout, private fields or rendering.

Callback addresses derive from managed identities and annotate Pascal implementations via brace comments, never DFM syntax. [Form tests](../tools/test_form_sources.py) verify round trips, asset-free snapshots, resource types, callback definitions and (with references present) exact local form streams. [English compiler fixture](../tools/test_english_bindings.py) compiles the shared program with English resources and verifies all 23 linked form streams and the icon against the English reference while confirming canonical source, model and German inputs stay unchanged, proving linked form payloads and icon, not the full NE resource table, SDK resources or EXE equality.

## Runtime appearance

Layouts inspect without media, but faithful UI still requires reconstructed behavior and local assets.
