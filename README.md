<p align="center">
  <img src="assets/logo.png" alt="holidaydecomp" width="560">
</p>

# holidaydecomp

The source code of **Holiday Island**, the 1996 resort-building game for Windows 3.1,
reconstructed in Object Pascal. It builds the German and English originals byte for byte,
and a version for modern screens with a two-player game on a LAN or over the internet.

[Play](docs/play.md) · [Build](#build) · [Documentation](docs/README.md) · [State machine atlas](https://maci0.github.io/holidaydecomp/) · [Changelog](CHANGELOG.md)

![A beach resort with landmarks, roads and a river in the HD game](assets/hd-resort.webp)

*`HOLIDAY32HD.EXE` at 1920×1080 with 2× map scale and the [free assets](https://github.com/maci0/holiday-free-data).*

## Play

Get the launcher for Windows or Linux from the
[latest release](https://github.com/maci0/holidaydecomp/releases/latest). It installs the
game from your original CD or its ISO image, or downloads the free assets if you have neither.
[Install and play](docs/play.md) explains each step, including two-player games.

![The launcher's Play page](launcher/native.png)

![Finance and building windows over tennis courts and holiday homes](assets/hd-windows.webp)

## Versions

| Executable | What it is | Build |
| --- | --- | --- |
| `HOLIDAY32HD.EXE` | The enhanced 32-bit game, with all options in the launcher | `make win32` |
| `HOLIDAY32.EXE` (German), `HOLIDAY32E.EXE` (English) | The originals compiled for Win32, with no options or fixes. Each needs the original CD of its language. | `make win32` |
| `HOLIDAYHD.EXE` | The 16-bit HD game, without LAN | `make hd` |
| `HOLIDAY.EXE` (German), `HOLIDAYE.EXE` (English) | The originals, byte-identical to retail | `make build`, `./build.sh english` |

`HOLIDAY32HD.EXE` adds:

- any window size up to 8K, with separate interface and map scales
- 24-bit or indexed graphics, in German and English
- games for two players, on a LAN or over the internet
- VSync, a frame limit and optional terrain fixes

The 32-bit versions are experimental: gameplay and saves are not fully tested.
All versions come from [one Pascal source tree](src/main).

## Status

Both retail executables match completely. The graphs show how much of the code is verified
function by function; [measurement](docs/measurement.md#status-graphs) explains them and
[STATUS.md](STATUS.md) has the numbers. Naming and annotations are still improving.

![Code accounting, function verdicts and packaged-file equality for the German and English targets](assets/reconstruction-status.svg)

![Address-ordered function map of verdicts per target](assets/function-map.svg)

## Build

You need Linux x86-64, Git, GNU Make, uv 0.14.0 and Docker. No original game file is
needed to build the originals:

```sh
git clone https://github.com/maci0/holidaydecomp.git
cd holidaydecomp
uv python install 3.15.2
uv sync --frozen
uv run --frozen rebrew toolchain pull delphi-1.0
make build                  # dist/HOLIDAY.EXE
./build.sh english          # dist/HOLIDAYE.EXE
```

The [build guide](docs/build.md) has the expected hashes and the HD, Win32 and launcher
builds, which need more tools. The game's code also [builds from C](docs/c-build.md) to the
same bytes. To run a 16-bit original, [extract the assets](docs/assets.md) from your CD and
[assemble a game directory](docs/install.md).

## Contribute

Edit the Pascal in [src/main](src/main), then rebuild both originals and compare them.
[src/data](src/data) holds the initial data, [src/forms](src/forms/README.md) the forms,
[src/runtime](src/runtime) the runtime library, [src/c](src/c) the C sources and
[tools](tools) the build and analysis scripts.

```sh
make check
make docs-check
```

Start with [current work](docs/TODO.md), the [source layout](docs/source-layout.md) and the
[project rules](AGENTS.md). Original game files, graphics and compilers do not belong in
this repository.
