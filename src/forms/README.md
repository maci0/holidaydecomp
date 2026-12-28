# Shared form sources

Edit [layouts.json](layouts.json) for every edition. Properties store the values
and Delphi wire types of the German 1996 game. Optional overrides change
`value`, `wire_type` or both: `expanded` in all 1997 games, then `english`,
`erweitert` or `japan` in one. All editions share component and property order.

- [German snapshots and callback index](main/README.md)
- [English snapshots and callback index](english/README.md)
- [German expanded snapshots and callback index](erweitert/README.md)
- [Snapshots and callback index of the Japanese disc](japan/README.md)

Run `make forms` to refresh the snapshots. The snapshot files are ordinary
Delphi DFM text. The generator resolves the overrides before resource
compilation. The project selects `HOLIDAY.RES`, `HOLIDAYE.RES` or `HOLIDAYX.RES`
through the Pascal `EXPANDED` and `ENGLISH` conditionals. See the [form workflow](../../docs/forms.md).
