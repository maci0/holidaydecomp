# Shared form sources

Edit [layouts.json](layouts.json) for either edition. Properties store German
values and Delphi wire types. Optional `english` overrides `value`, `wire_type`
or both. Both editions share component and property order.

- [German snapshots and callback index](main/README.md)
- [English snapshots and callback index](english/README.md)

Run `make forms` to refresh the snapshots. The snapshot files are ordinary
Delphi DFM text. The generator resolves the overrides before resource
compilation. The project selects `HOLIDAY.RES` or `HOLIDAYE.RES` through
the Pascal `ENGLISH` conditional. See the [form workflow](../../docs/forms.md).
