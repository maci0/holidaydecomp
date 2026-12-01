# Form reconstruction

The [form source index](../src/main/forms/README.md) is the canonical list of layouts, Pascal owners, event handlers and bound native callback addresses.

## What is tracked

`src/main/forms/layouts.json` is the editable model. It preserves component order, Delphi property wire types, geometry, short labels, font settings and event names. The `.DFM` files are generated readable Delphi text. Rebrew's codec encodes the same model into the local `HOLIDAY.RES` used by the build.

All known form classes must occur exactly once. The tracked model omits binary properties, including the observed main-window `Icon.Data` payload. Local resource compilation restores those binary properties and the standalone application icon from your reference without changing the model or snapshots. Forms use RCDATA (type 10); the icon image uses numeric ID 1/type 3 and its MAINICON directory uses type 14. External game bitmaps, movies and sound files are not part of these layouts.

## Edit and rebuild

```sh
make forms
make build
```

Edit the JSON model first; `make forms` renders DFM snapshots and the callback index and needs no reference. `make build` reruns `make generate`, which renders the snapshots again and packs `HOLIDAY.RES` with local reference assets before compiling. Resource compilation requires `original/holiday.exe`. Do not edit only a snapshot and assume it controls the next resource build. The structured model keeps the wire types that Rebrew's form decoder/encoder understands; there is no text-DFM parser.

Changes to the component roster or handler names also require review of the Pascal generator and native class layout. The callback check rejects a handler that has no implementation; it does not infer a new private field or original allocation.

The one-time `tools/gen_forms.py --import-reference` command imports layout properties while omitting binary values. Replacing an existing model requires explicit `--force`; normal generation never imports over source edits.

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

The form index derives callback addresses from managed identities. Addresses annotate the Pascal implementations with compatible brace comments; they are not inserted into DFM syntax. [Form tests](../tools/test_form_sources.py) check round trips, asset-free snapshots, resource types, callback definitions and exact local form streams when the reference is present.

## Runtime appearance

Layouts can be inspected without the game media, but a visually faithful, functioning UI still requires reconstructed behavior and appropriate local inputs.
