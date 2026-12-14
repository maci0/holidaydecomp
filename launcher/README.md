# Holiday Island launcher

From the repository root, run `python launcher/holiday.py` with Python 3.10 or later and Tk. On Linux, use a compatible `wine` on `PATH` and set `WINEPREFIX` as needed. Wine 8.0 with 32-bit support has run the original 16-bit editions. On Windows, the launcher starts the EXE directly. The 16-bit builds require Windows with Win16 support.

Choose a game version and asset pack. The launcher looks in `play/<version>-<pack>/` and shows whether the executable is present. It opens on 16-bit HD with Free HD assets when installed, and checks other folders if that executable is missing. **Browse…** selects an existing installation for that combination. **Reset** returns to the default folder. A custom folder selection lasts until the launcher closes.

| Game version | Folder prefix | Executable |
| --- | --- | --- |
| 16-bit German | `german` | `HOLIDAY.EXE` |
| 16-bit English | `english` | `HOLIDAYE.EXE` |
| 16-bit HD | `hd` | `HOLIDAYHD.EXE` |
| 32-bit Classic | `classic32` | `HOLIDAY32.EXE` |
| 32-bit HD | `hd32` | `HOLIDAY32HD.EXE` |

- **Free · Classic** (`free`) uses the indexed replacement assets.
- **Free · HD** (`rgb`) uses the 24-bit replacement assets with either HD version.
- **Original** (`original`) uses your own prepared retail media. Match the language of either 16-bit retail build. For bilingual builds, prepare the 12-scenario English set and the `Deutsch` files together with the appropriate runtime. See the [build and launch guide](../docs/build.md) and [retail installation instructions](../docs/install.md).

Each version and pack uses its own game folder for settings, scores and saves. The launcher starts the installed EXE from that folder and leaves installation to the game's setup process or the pack installer. For example, `play/hd32-rgb/` needs `HOLIDAY32HD.EXE` alongside the prepared HD files.

Both HD versions and 32-bit Classic support English, German, the language saved by the game, an on-startup language prompt and **Skip intro**. The HD versions also support a custom window from 640×480 to 1920×1080, 1× or 2× interface scaling and a terrain fixes toggle. The game clamps the window to the available display. The 2× interface requires at least 1280×960 after clamping.

## Wine 8 on Linux

Wine 11.23 reached the Win16 HD menu and stalled at **Prepare game** in testing. Select **Wine 8 compatibility (Docker)** for a 16-bit build to use Wine 8.0 from the project's `rebrew/delphi:1.0-win16` image. This requires a local Docker daemon, `xauth`, and an X11 or XWayland display. If the image is missing, run `uv run --frozen rebrew toolchain pull delphi-1.0` from the repository root.

The container uses your user ID, a temporary Wine prefix and the selected installation for settings and saves. Prepare the game with local media paths. This mode uses the active X11 cookie and socket, host IPC for X11 shared memory, and unconfined seccomp for Wine's 32-bit memory operations. It runs with networking disabled and connects to desktop sound through the local PulseAudio or PipeWire socket when present.

Run the launcher tests with `python -m unittest discover -s launcher`.

The banner crops the 1280×720 Westwind coast from the [Holiday Island free asset pack](https://github.com/maci0/holiday-free-data/blob/main/screenshots/hd-coast-de.png), published under [CC0](https://github.com/maci0/holiday-free-data/blob/main/LICENSE).
