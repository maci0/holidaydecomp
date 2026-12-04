# Form reconstruction

The [German index](../src/forms/main/README.md) and [English index](../src/forms/english/README.md) list their layouts, shared Pascal owners, event handlers and bound native callback addresses. Each index selects its own metadata namespace; an unbound English handler does not borrow a German address.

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

Edit the JSON model first. `make forms` renders both editions’ snapshots and
callback indexes without reference executables. `make build` packs the German
variant into `HOLIDAY.RES`. `./build.sh english` packs the English variant into
`HOLIDAYE.RES` and enables the Pascal `ENGLISH` conditional. Both builds use
`src/data/icon.json` and the shared form model. DFM text has no Pascal
preprocessing. Delphi sees a resolved resource, and the generated DFM
snapshots each describe one edition.

Changes to the component roster or handler names also require review of the Pascal generator and native class layout. The callback check rejects a handler that has no implementation; it does not infer a new private field or original allocation.

The explicit `tools/gen_forms.py --import-reference` command reads both native
references, checks their shared tree, and imports the layout properties while
omitting binary values. Replacing the model requires `--force`. Use
`--target english` to render the English snapshots after the import, or run
`make forms` to refresh both. The optional `--resource` path is for local
reference research and can restore omitted reference payloads.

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
