# Form reconstruction

The [German index](../src/main/forms/README.md) and [English index](../src/english/forms/README.md) list their layouts, shared Pascal owners, event handlers and bound native callback addresses. Each index selects its own metadata namespace; an unbound English handler does not borrow a German address.

## What is tracked

Each target has an editable model preserving component order, Delphi property wire types, geometry, short labels, font settings and event names. The `.DFM` files are generated readable Delphi text. Rebrew's codec compiles the selected model into a local resource file.

| Target | Model | Local resource | Reference |
| --- | --- | --- | --- |
| main | [German layouts](../src/main/forms/layouts.json) | src/main/HOLIDAY.RES | original/holiday.exe |
| english | [English layouts](../src/english/forms/layouts.json) | src/main/HOLIDAYE.RES | original/holiday_en.exe |

Both variants have 23 forms, 82 component nodes and 137 event connections. Their component order and event names agree; 92 property values differ. The English model retains those native values rather than translating the German snapshots.

All known form classes must occur exactly once. The tracked model omits binary properties, including the observed main-window `Icon.Data` payload. Local resource compilation restores those binary properties and the standalone application icon from your reference without changing the model or snapshots. Forms use RCDATA (type 10); the icon image uses numeric ID 1/type 3 and its MAINICON directory uses type 14. External game bitmaps, movies and sound files are not part of these layouts.

## Edit and rebuild

```sh
make forms
make build
```

Edit the JSON model first; `make forms` renders both variants' snapshots and callback indexes without needing either reference. `make build` reruns `make generate`, which packs the German `HOLIDAY.RES` before compiling. Generate the English pack separately:

```sh
uv run --frozen python tools/gen_forms.py --target english --resource src/main/HOLIDAYE.RES
```

The shared program selects HOLIDAYE.RES under ENGLISH and HOLIDAY.RES otherwise. Each resource build restores assets from its configured reference. The default build remains German; the English production grouping and other source differences are still incomplete. Do not edit only a snapshot and assume it controls the next resource build. The structured model keeps the wire types that Rebrew's form decoder/encoder understands; there is no text-DFM parser.

Changes to the component roster or handler names also require review of the Pascal generator and native class layout. The callback check rejects a handler that has no implementation; it does not infer a new private field or original allocation.

The one-time `tools/gen_forms.py --import-reference` command imports layout properties while omitting binary values. Add `--target english` to select the English reference and model. Replacing an existing model requires explicit `--force`; normal generation never imports over source edits.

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

The form index derives callback addresses from managed identities. Addresses annotate the Pascal implementations with compatible brace comments; they are not inserted into DFM syntax. [Form tests](../tools/test_form_sources.py) check round trips, asset-free snapshots, resource types, callback definitions and exact local form streams when the reference is present. The [English compiler fixture](../tools/test_english_bindings.py) compiles the actual shared program with English resources and checks all 23 complete linked form streams plus the application icon against the English reference. It also checks that canonical source and German model/resource inputs remain unchanged. This proves the linked form payloads and icon, not the complete NE resource table, SDK resources or executable equality.

## Runtime appearance

Layouts can be inspected without the game media, but a visually faithful, functioning UI still requires reconstructed behavior and appropriate local inputs.
