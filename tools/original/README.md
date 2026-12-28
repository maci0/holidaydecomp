# Holiday Island, original Win16 source

Object Pascal reconstruction of the retail Win16 game. The German edition of
1996, the English and the German expanded one of 1997 and the English game of the
Japanese disc build from one source tree and match the original executables byte
for byte. No original executable is needed to build.

## Build

Install Git, Make, Docker and the uv version in [pyproject.toml](pyproject.toml).

```sh
uv sync --frozen
uv run --frozen rebrew toolchain pull delphi-1.0
make check
```

`make check` builds `dist/HOLIDAY.EXE` (German, 1996), `dist/HOLIDAYE.EXE`
(English, 1997), `dist/HOLIDAYX.EXE` (German "Erweiterte Version", 1997) and
`dist/HOLIDAYJ.EXE` (Japanese disc, 1997) and compares them with
[SHA256SUMS](SHA256SUMS). `./build.sh main`, `english`, `erweitert` or `japan`
builds one edition. The first build downloads the checksum-pinned W8LOSS packager
and, for `japan`, the English message strings of Delphi 1.

## Layout

| Path | Contents |
| --- | --- |
| [src/main](src/main) | Game program and units; `EXPANDED` selects the 1997 code, `ENGLISH` or `ERWEITERT` its edition |
| [src/data](src/data/README.md) | Initial data and icon |
| [src/forms](src/forms/README.md) | Form layouts for all editions |
| `src/runtime` | Graphics unit and SDK primitives |
| `src/holiuvbe` | `holiuvbe.exe`, rebuilt with `make holiuvbe` (Watcom C/C++ 10.5) |
| `rebrew-*.toml` | Function and data metadata: names, addresses, match results |

## Reference

- [Native format and addresses](docs/native-format.md)
- [Game binaries](docs/game-binaries.md)
- [Source units](docs/units.md) and [their evidence](docs/source-layout.md)
- [Forms](docs/forms.md)
- [Data ownership](docs/data-ownership.md)
- [Calling convention](docs/calling-convention.md) and [codegen patterns](docs/codegen-patterns.md)

Some notes name analysis tools and tests that are not part of this tree.
The recorded match results predate the export: with the originals in `original/`,
`uv run --frozen rebrew verify` refreshes them.
