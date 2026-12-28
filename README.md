<p align="center">
  <img src="assets/header.webp" alt="Holiday Island: a white hotel with red roofs, palms, a pier and a sailboat in front of a low sun" width="100%">
</p>

# holidaydecomp

[![Decompiled](https://decompilati.onl/badge/holiday-island.svg)](https://decompilati.onl/projects/holiday-island)
[![Matching](https://decompilati.onl/badge/holiday-island/matching.svg)](https://decompilati.onl/projects/holiday-island)

Build hotels, beach bars and roads on your own island, bid for landmarks, and keep the resort out of debt. **Holiday Island** came out in 1996 for Windows 3.1. This project reconstructs its Object Pascal source, builds all four known retail executables byte for byte, and adds a modern-screen version with LAN and internet two-player play.

<a href="https://github.com/maci0/holidaydecomp/releases/latest"><img src="assets/get-launcher.svg" alt="Get the launcher for Windows and Linux" width="330"></a>

[Play](docs/play.md) · [Build](#build) · [Documentation](docs/README.md) · [State machine atlas](https://maci0.github.io/holidaydecomp/) · [Changelog](CHANGELOG.md)

![A beach resort with landmarks, roads and a river in Holiday Island Plus](assets/hd-resort.webp)

*`HOLIDAYPLUS.EXE` at 1920×1080 with 2× map scale and the [free assets](https://github.com/maci0/holiday-free-data).*

## Play

Download the Windows or Linux launcher from the [latest release](https://github.com/maci0/holidaydecomp/releases/latest) to install from your original CD/ISO or download the free assets. See [Install and play](docs/play.md) for setup and two-player play.

![The launcher's Play page](launcher/native.png)

![Finance and building windows over tennis courts and holiday homes](assets/hd-windows.webp)

## Versions

| Executable | What it is | Build |
| --- | --- | --- |
| `HOLIDAYPLUS.EXE` | Enhanced 32-bit game with all launcher options | `make win32` |
| `HOLIDAY32.EXE` (German, 1996), `HOLIDAY32X.EXE` (German expanded, 1997), `HOLIDAY32E.EXE` (English, 1997) | Retail editions compiled for Win32 without options or fixes; each requires its edition's original files | `make win32` |
| `HOLIDAY.EXE` | German game of 1996, byte-identical | `make build` |
| `HOLIDAYE.EXE` | English game of September 1997, byte-identical | `./build.sh english` |
| `HOLIDAYX.EXE` | German *Erweiterte Version* of October 1997, byte-identical | `./build.sh erweitert` |
| `HOLIDAYJ.EXE` | English game on the Japanese disc, August 1997, byte-identical | `./build.sh japan` |

The 1996 game has six scenarios, the 1997 ones twelve. No English version of the 1996 game is known.

`HOLIDAYPLUS.EXE` adds:

- window sizes up to 8K with separate interface and map scales
- 24-bit or indexed graphics in German and English
- two-player games over LAN or internet
- VSync, frame limit, optional terrain fixes and 50 [local achievements](docs/achievements.md)

Win32 builds are experimental: gameplay and saves are not fully tested.
All versions build from [one Pascal source tree](src/main).

## Status

All four retail executables rebuild byte for byte, with every one of the game's own functions in its original place ([measurement](docs/measurement.md#status-graphs), [STATUS.md](STATUS.md)). Naming and annotations remain in progress.

![Both rebuilt retail files are identical to the originals: file match, function matches and origin of the code](assets/reconstruction-status.svg)

![Address-ordered map of both games' functions and their verdicts](assets/function-map.svg)

## Build

Requires Linux x86-64, Git, GNU Make, uv 0.14.0 and Docker. No original game file is needed to build the retail editions:

```sh
git clone https://github.com/maci0/holidaydecomp.git
cd holidaydecomp
uv python install 3.15.2
uv sync --frozen
uv run --frozen rebrew toolchain pull delphi-1.0
make build                  # dist/HOLIDAY.EXE
./build.sh english          # dist/HOLIDAYE.EXE
./build.sh erweitert        # dist/HOLIDAYX.EXE
./build.sh japan            # dist/HOLIDAYJ.EXE
```

See [build guide](docs/build.md) for expected hashes and Win32 and launcher builds (which require additional tools). The Pascal sources can also be [lowered to C](docs/c-build.md) via `pas2bcc`. To run a 16-bit original, [extract assets](docs/assets.md) from your CD and [assemble a game directory](docs/install.md).

## Other Holiday Island projects

- [Doridian/VacationDestination](https://github.com/Doridian/VacationDestination) — Non-matching decompilation and native Rust port (Windows, Linux, macOS, WebAssembly) with multiplayer.
- [BockwurstWilly/HolidayIsland-SourcePort](https://github.com/BockwurstWilly/HolidayIsland-SourcePort) — Routine-by-routine C++17 + SDL3 port for Windows 10/11 with original save compatibility.
- [Emil007/Project-Sunburn](https://github.com/Emil007/Project-Sunburn) — Custom TypeScript Win16 runtime that executes the original CD binary on desktop and in the browser.
- [dtnprt/OpenHolidayIsland](https://github.com/dtnprt/OpenHolidayIsland) — C# (.NET 10) + SDL3 engine reimplementation with classic and modern UI options.
- [darookee/openHI](https://github.com/darookee/openHI) — Earlier Lua / LÖVE open-source implementation attempt.
- [Dan2908/VacIsland](https://github.com/Dan2908/VacIsland) — Holiday Island inspired C++ project.

## Contribute

Edit Pascal in [src/main](src/main), then rebuild and compare all four retail editions.
[src/data](src/data) holds initial data, [src/forms](src/forms/README.md) forms,
[src/runtime](src/runtime) the runtime library, [src/c/include](src/c/include) the C runtime headers for `pas2bcc` and
[tools](tools) build/analysis scripts.

```sh
make check
make docs-check
```

Start with [source layout](docs/source-layout.md), [documentation](docs/README.md) and [project rules](AGENTS.md). Do not commit original game files, graphics or compilers.
