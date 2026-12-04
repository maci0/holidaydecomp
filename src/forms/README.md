# Shared form sources

Edit [layouts.json](layouts.json) to change either edition. A property stores
its German value and Delphi wire type directly. An optional `english` object
overrides `value`, `wire_type`, or both for English. Component and property
order are shared.

- [German snapshots and callback index](main/README.md)
- [English snapshots and callback index](english/README.md)

Run `make forms` to refresh the snapshots. The snapshot files are ordinary
Delphi DFM text. The generator resolves the overrides before resource
compilation. The project selects `HOLIDAY.RES` or `HOLIDAYE.RES` through
the Pascal `ENGLISH` conditional. See the [form workflow](../../docs/forms.md).
