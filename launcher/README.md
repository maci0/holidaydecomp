# Holiday Island launcher

From the repository root, run `python launcher/holiday.py` with Python 3.10 or later and Tk. On Linux, use a compatible `wine` on `PATH` and set `WINEPREFIX` as needed. Wine 8.0 with 32-bit support has run the original 16-bit editions. On Windows, the launcher starts the EXE directly. The 16-bit builds require Windows with Win16 support.

Choose a game version, asset pack and **Language**. For **16-bit Classic**, switching between **Deutsch** and **English** selects the matching executable and installation folder. The other versions use one executable for both languages.

The launcher checks `play/<version>-<pack>/` for the executable, preferring 16-bit HD with Free HD assets when installed. **Browse…** selects an existing installation until the launcher closes. **Reset** restores the default folder.

| Game version | Folder prefix | Executable |
| --- | --- | --- |
| 16-bit Classic | `german` (DE) or `english` (EN) | `HOLIDAY.EXE` (DE) or `HOLIDAYE.EXE` (EN) |
| 16-bit HD | `hd` | `HOLIDAYHD.EXE` |
| 32-bit Classic | `classic32` | `HOLIDAY32.EXE` |
| 32-bit HD | `hd32` | `HOLIDAY32HD.EXE` |

- **Free · Classic** (`free`) uses the indexed replacement assets.
- **Free · HD** (`rgb`) uses the 24-bit replacement assets with either HD version.
- **Original** (`original`) uses your own prepared retail media. Match the language of either 16-bit retail build. For bilingual builds, prepare the 12-scenario English set and the `Deutsch` files together with the appropriate runtime. See the [build and launch guide](../docs/build.md) and [retail installation instructions](../docs/install.md).

**Original text** selects a separate `play/<version>-<pack>-text/` installation with free media and compatible retail text. Run the free pack's `install.sh` into that folder with `HOLIDAY_TEXT_DE` and/or `HOLIDAY_TEXT_EN` set to your extracted German and English installation roots. Both roots need `TEXTE`. The English root also needs `UPGRADE`.

Each version and pack uses its own game folder for settings, scores and saves. The launcher starts the installed EXE from that folder and leaves installation to the game's setup process or the pack installer. For example, `play/hd32-rgb/` needs `HOLIDAY32HD.EXE` alongside the prepared HD files.

Both HD versions and 32-bit Classic support English, German, saved language, a startup language prompt and **Skip intro**. HD adds a terrain fixes toggle and independent **Interface scale** and **Map scale** settings. Both default to 1×.

Choose **Free · HD** and **Map scale → 2×** for larger terrain, buildings, palms and vehicles. A current RGB installation supplies double-size artwork in `GRAFIK2`. Older packs and other profiles enlarge the installed 1× graphics. **Interface scale** controls menus and buttons.

**Window size** offers presets including 1920×1080, ultrawide 3440×1440 and 4K 3840×2160. You can type any width × height from 640×480 up to 8192 pixels per axis and 35,389,440 pixels total. **Game default** fits the primary desktop within those limits. The game clips explicit sizes to the desktop. The 2× interface requires at least 1280×960 after clipping and rounds odd dimensions down to the nearest even pixel.

## LAN multiplayer

Select **32-bit HD** to choose between **Solo**, **Host LAN** and **Join LAN**. Both LAN modes use `HOLIDAY32MP.EXE` from `play/mp32-<pack>/`, with the `-text` suffix when using **Original text** with a free pack. The launcher prefers a solo installation when available and selects **Host LAN** if it finds only a multiplayer installation.

1. Select **Host LAN**, choose the language and HD settings, then click **Host LAN game**. Choose **2 players** for a new island or **Load LAN game** to resume a `.lan` save. When the map opens, share the host's IPv4 address.
2. On the guest computer, select **Join LAN** and enter that IPv4 address. Choose the local language, graphics and display settings. Click **Join LAN game** to connect over TCP port 17492.
3. On the host, verify the guest’s address and select **Allow Guest**. Use **Pass turn** to give the guest control of company 2. The guest uses the same button to return control.

The host can press Ctrl+S during either turn. Only the host needs the save file.
Both computers need a full installation. Each draws the shared island from
its own assets. Use a trusted network. See [LAN rules and limits](../docs/build.md#play-on-a-lan)
for victory conditions, reconnection and unsupported modes.

## Wine 8 on Linux

Wine 11.23 reached the Win16 HD menu and stalled at **Prepare game** in testing. Select **Wine 8 compatibility (Docker)** for a 16-bit build to use Wine 8.0 from the project's `rebrew/delphi:1.0-win16` image. This requires a local Docker daemon, `xauth`, and an X11 or XWayland display. If the image is missing, run `uv run --frozen rebrew toolchain pull delphi-1.0` from the repository root.

The container uses your user ID, a temporary Wine prefix and the selected installation for settings and saves. Prepare the game with local media paths. This mode uses the active X11 cookie and socket, host IPC for X11 shared memory, and unconfined seccomp for Wine's 32-bit memory operations. It runs with networking disabled and connects to desktop sound through the local PulseAudio or PipeWire socket when present.

Run the launcher tests with `python -m unittest discover -s launcher`.

The banner crops the 1280×720 Westwind coast from the [Holiday Island free asset pack](https://github.com/maci0/holiday-free-data/blob/main/screenshots/hd-coast-de.png), published under [CC0](https://github.com/maci0/holiday-free-data/blob/main/LICENSE).
