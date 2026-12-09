# Form reconstruction

The [German](../src/forms/main/README.md) and [English](../src/forms/english/README.md) indexes list layouts, shared Pascal owners, handlers and bound native addresses from their respective metadata namespaces. Unbound English handlers stay unbound.

## What is tracked

The [shared model](../src/forms/layouts.json) preserves component and property
order, Delphi wire types, geometry, labels, font settings, and event names.
Each property carries its German value and wire type. An optional `english`
object overrides just the value, the wire type, or both. Both variants have
23 forms, 82 component nodes, and 137 event connections. English has 92
property-value differences and four wire-type differences.

| Target | Generated snapshots | Local resource | Comparison reference |
| --- | --- | --- | --- |
| main | [German](../src/forms/main/README.md) | src/main/HOLIDAY.RES | original/holiday.exe |
| english | [English](../src/forms/english/README.md) | src/main/HOLIDAYE.RES | original/holiday_en.exe |

All known form classes occur exactly once. The model omits binary properties.
The normal source build supplies the standalone application icon and the
main-window `Icon.Data` value from the textual icon model. Forms use RCDATA
(type 10). The icon image uses numeric ID 1/type 3 and its MAINICON directory
uses type 14. External game bitmaps, movies, and sounds remain separate.

## Edit and rebuild

```sh
make forms
make build
```

Edit JSON first. `make forms` renders both editions’ snapshots and callback
indexes without reference EXEs. `make build` packs German `HOLIDAY.RES`.
`./build.sh english` packs `HOLIDAYE.RES` and sets Pascal `ENGLISH`.
The shared model uses `src/data/icon.json` for comparison builds and
`src/data/free-data-icon.json` with `--free-data`. Delphi receives resolved
resources because DFM has no Pascal preprocessing. Each snapshot shows one edition.

Changes to the component roster or handler names also require review of the Pascal form units and native class layout. The callback check rejects a handler that has no implementation; it does not infer a new private field or original allocation.

`tools/gen_forms.py --import-reference` reads both references, checks their
shared tree and imports nonbinary layout properties. Replacing the model needs
`--force`. Render English with `--target english` or both with `make forms`.
Optional `--resource` can restore omitted payloads for local reference research.

[dfm_extract.py](../tools/dfm_extract.py) writes reference research views under
ignored `build/forms-reference/`. To package the raw form streams for local
inspection, run:

```sh
uv run --frozen rebrew binary forms original/holiday.exe --pack-res build/reference-forms.RES --json
```

The export includes the verified form streams. Use `make build` to compile
the tracked form layout model and restore the local application icon.

## What a form does not establish

A decoded or round-tripped form establishes structure and wiring, not the event body. A listed callback can still be an empty stub. Correct geometry also does not prove runtime class layout, original private fields or complete rendering.

The form index derives callback addresses from managed identities. Addresses annotate the Pascal implementations with compatible brace comments; they are not inserted into DFM syntax. [Form tests](../tools/test_form_sources.py) check round trips, asset-free snapshots, resource types, callback definitions and exact local form streams when the reference is present. The [English compiler fixture](../tools/test_english_bindings.py) compiles the actual shared program with English resources and checks all 23 complete linked form streams plus the application icon against the English reference. It also checks that canonical source and shared model and German resource inputs remain unchanged. This proves the linked form payloads and icon, not the complete NE resource table, SDK resources or executable equality.

## Runtime appearance

Layouts can be inspected without the game media, but a visually faithful, functioning UI still requires reconstructed behavior and appropriate local inputs.
