# Holiday Island, original Win16 source

Object Pascal reconstruction of the retail Win16 game. The German and English
editions build from one source tree and match the original executables byte for
byte. No original executable is needed to build.

## Build

Install Git, Make, Docker and the uv version in [pyproject.toml](pyproject.toml).

```sh
uv sync --frozen
uv run --frozen rebrew toolchain pull delphi-1.0
make check
```

`make check` builds `dist/HOLIDAY.EXE` (German) and `dist/HOLIDAYE.EXE` (English)
and compares both with [SHA256SUMS](SHA256SUMS). `./build.sh main` or
`./build.sh english` builds one edition. The first build downloads the
checksum-pinned W8LOSS packager.

## Layout

| Path | Contents |
| --- | --- |
| [src/main](src/main) | Game program and units; `ENGLISH` selects the English edition |
| [src/data](src/data/README.md) | Initial data and icon |
| [src/forms](src/forms/README.md) | Form layouts for both editions |
| `src/runtime` | Graphics unit and SDK primitives |
| `src/holiuvbe` | `holiuvbe.exe`, rebuilt with `make holiuvbe` (Watcom C/C++ 10.5) |
| `rebrew-*.toml` | Function and data metadata: names, addresses, match results |

## Reference

- [Native format and addresses](docs/native-format.md)
- [Game binaries](docs/game-binaries.md)
- [Source units](docs/units.md) and [their evidence](docs/source-layout.md)
- [Forms](docs/forms.md)
- [Game model](docs/game-model.md)
- [Data ownership](docs/data-ownership.md)
- [Calling convention](docs/calling-convention.md), [codegen patterns](docs/codegen-patterns.md) and [codegen walls](docs/codegen-walls.md)
- [Finding log](docs/findings.md)

Some notes name analysis tools and tests that are not part of this tree.
The recorded match results predate the export: with the originals in `original/`,
`uv run --frozen rebrew verify` refreshes them.
