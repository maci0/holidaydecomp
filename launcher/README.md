# Holiday Island launcher

![Play page of the launcher](native.png)

`LAUNCHER.EXE` runs on Windows and under Wine, in English and German. It installs and starts the 32-bit versions and has a lobby for two-player games on a LAN or over the internet. It also starts 16-bit builds it finds, where Windows or Wine can run them. To download it and play, see [Install and play](../docs/play.md).

```sh
make win32 launcher    # DELPHI32 names the Delphi 6 SDK
wine dist/LAUNCHER.EXE
```

`LAUNCHER.EXE` contains `HOLIDAY32HD.EXE`, `HOLIDAY32E.EXE`, `HOLIDAY32.EXE` and `WAVEMIX.DLL`: to move it to another computer, copy only that file into a writable folder. It unpacks them beside itself and into every game it lists, replacing earlier builds; a later build stays. It compares the build times inside the programs, not the file dates. It removes `HOLIDAY32MP.EXE`, the separate LAN program of earlier releases. `LAUNCHER.INI` beside it keeps the settings. If the launcher's folder is read-only, the settings are in `%APPDATA%\Holiday Island` and the programs, games and downloads in `%LOCALAPPDATA%\Holiday Island`. Beside a 16-bit game, which needs its own `WAVEMIX.DLL`, it uses the subfolder `Launcher`.

The launcher lists games in its own folder, in `play` inside and beside it, and in folders you add, with their subfolders. For each it shows the data (German CD, English CD, both CDs, free assets, a mix, or incomplete) and the languages. It tells original from free data by the size of one file of each type. For an incomplete game, the **Play** page names a missing file. `make clean` deletes `dist/` with everything installed there: in this repository, install to `play/`.

## Versions

**32-bit HD** is the game with every addition, for one or two players. The **Settings** page switches them: window size, interface and map scale, frame limit, VSync, smooth terrain edges and the intro. **32-bit Classic** is the original game compiled for Win32, without any of them: `HOLIDAY32.EXE` for the German CD, `HOLIDAY32E.EXE` for the English one. A game gets the one that fits its graphics and rules, and none if those are free.

## Install

Until a game is installed, the launcher asks for an ISO image, a CD or folder, or offers to download the free assets. **Mix original and free assets** opens the full page described here.

The **Install** page has a line for each source: the German original, the English original and the free assets. The launcher fills them with the sources of the last session, images beside itself, in `play` and in `Downloads`, CD drives and installed games. For a missing source, the line's button opens the CD's page on archive.org or downloads the free assets. To add a source, select it or drop it on the window:

- an original German or English CD, as a drive, a copied folder or an ISO image (`.iso`, or `.bin`, `.img` and `.mdf` with raw sectors)
- a folder prepared by the [free asset pack](https://github.com/maci0/holiday-free-data)
- an installed game with only original or only free data

The search replaces an incomplete source, such as a half-copied game, when it finds a complete one. The launcher refuses an image that is cut off.

Then choose **Original** or **Free** for each type.

| Type | Contents |
| --- | --- |
| Graphics | Bitmaps and the position tables that belong to them. Free graphics include the 2× map. |
| Movies | `FILMHI` and `FILMLO` |
| Sound effects | `SOUND` and `SOUNDLO` |
| Music | `MUSIK` |
| News speech | `SPRA*` |
| Rules and texts | Prices, scenarios, tutorial and every text. They refer to each other and stay together. |

Rules and texts decide the languages:

| Source | Languages |
| --- | --- |
| Free | English and German |
| Both original CDs | English and German |
| Original English CD | English |
| Original German CD | German, only with the 32-bit versions |

A game without the launcher's language starts in the one it has.

Where the chosen CD lacks a file, such as the later ending movies on the German CD, the installer takes it from the other sources. The target must be a new folder; without a choice it is `play\holiday-german`, `-english`, `-original` (both CDs), `-free` or `-mixed`. A cancelled or failed installation is removed.

On Linux, `install.sh` does the same from a terminal. It also accepts an unprepared free asset checkout, which needs Python, Pillow, FFmpeg and `DELPHI32`:

```sh
launcher/install.sh play/holiday german.iso
launcher/install.sh play/mixed german.iso ../holiday-free-data --rules=free --music=free
```

The download is `dist/holiday-free.iso`, which `launcher/free-iso.sh` builds from a sibling free asset checkout. Its address is the constant `FreeUrl` in `MAINWIN.PAS` and names one release. Set `HOLIDAY_FREE_URL` to test another.

On Windows, use `INSTALL.EXE play\holiday /from=D:\ /from=C:\free /rules=free`. Without arguments it lists its options.

## LAN lobby

1. One player selects **Open a lobby** on the **Multiplayer** page. The other selects it in the list, or enters the host's IPv4 address.
2. The guest selects **I am ready**, then the host selects **Start the game**.
3. The host chooses **2 players** or **Load LAN game** in the game. When the island opens, the guest's game starts and connects by itself. The host selects **Allow Guest**.

The **Multiplayer** page has its own list of installed games, those with `HOLIDAY32HD.EXE`. Its last entry opens the **Install** page. Each game shows the names from the lobby.

The lobby reads the LAN protocol's name from each player's `HOLIDAY32HD.EXE` and only lets a game start if they are the same; the builds may differ. See [when the protocol changes](../docs/build.md#play-on-a-lan). The players' data may differ too: the host sends its prices and rules, and each game draws the island from its own files. Allow TCP 17492 and 17493 and UDP 17493 through the host's firewall. The guest's needs no change. Names, chat and game data are unencrypted: use a trusted network. See [LAN rules and limits](../docs/build.md#play-on-a-lan).

While the **Multiplayer** page is open and **Play over the internet** is off, the launcher listens on UDP 17493 and asks every network of the computer for lobbies: by broadcast and, in private networks (`10.x`, `172.16.x` to `172.31.x`, `192.168.x`), address by address. An address-by-address round takes about 3 seconds for each network and starts every 10 seconds. It covers the up to 254 addresses that share the first three numbers with the computer's own. Networks the computer made itself, such as Docker's, take turns, one in each round. A VPN that gives each computer a network of its own (mask `255.255.255.255`), such as Tailscale, cannot be searched: enter the host's address.

### Over the internet

With **Play over the internet**, the launcher runs [tailcat](https://github.com/tailscale/tailcat) 0.8.0 on both computers. `TUNNEL.PAS` starts it:

- The host's `tailcat serve` offers TCP 17492 and 17493 under a new address each time: the invite code. The lobby then listens on 127.0.0.1 only and does not announce itself on the LAN. The game, started with `/host=127.0.0.1`, listens there only as well, so Windows does not ask about its firewall.
- The guest's `tailcat forward` opens the same two ports on 127.0.0.1. Lobby and game connect there as on a LAN, with the same protocol.

The launcher downloads tailcat from its GitHub release into `tailcat` in its data folder and checks the SHA-256 stored in `TUNNEL.PAS`. To change the version, update `Version` and both checksums.

| System | Program |
| --- | --- |
| Windows 10 version 1803 or later, 64-bit | `tailcat.exe`, unpacked with Windows' own `tar.exe`. A job object ends it with the launcher. |
| Wine on 64-bit x86 Linux | The Linux `tailcat`, because `tailcat.exe` crashes under Wine. Wine gives Linux programs no pipes and no process handle, so `tunnel.sh` runs it and ends it when the launcher closes or crashes. |

Wine 10.17 to 11.13, including the stable 11.0 in the Flatpak, keeps copied text to itself until another program copies something ([fixed in 11.14](https://github.com/wine-mirror/wine/commit/a33000a6a0)). After **Copy the invite code**, the launcher therefore runs `clipboard.py` with the system's `python3` and libX11. It gets the code in a file, which it deletes. If other programs can already read the code, it changes nothing.

The tunnel ends when the lobby closes or the launcher does. During a game, the launcher asks before it closes. An invite code is as good as a password while its lobby is open, and tailcat accepts the host's code only as an argument, which other users of the guest's computer can see.

`LAUNCHER.INI` keeps the choice as `Internet`.

## Flatpak

`flatpak/build.sh` packs `dist/LAUNCHER.EXE` with the Wine base from Flathub, FluidSynth and the FluidR3 Mono soundfont into `dist/HolidayIsland.flatpak`. It needs `flatpak-builder` and the Flathub remote for the user.

## Python launcher

![Python launcher with version, assets, language and display settings](launcher.png)

`holiday.py` starts the 16-bit builds, on Linux optionally in a Wine 8 container, and keeps one folder for each version and asset pack. From the repository root, run `python launcher/holiday.py` with Python 3.10 or later and Tk. On Linux, use a compatible `wine` on `PATH` and set `WINEPREFIX` as needed. Wine 8.0 with 32-bit support has run the original 16-bit editions. On Windows, the launcher starts the EXE directly. The 16-bit builds require Windows with Win16 support.

Choose a game version, asset pack and **Language**. For the **Classic** versions, switching between **Deutsch** and **English** selects the matching executable and installation folder. The HD versions use one executable for both languages.

The launcher checks `play/<version>-<pack>/` for the executable, preferring 16-bit HD with Free HD assets when installed. **Browse…** selects an existing installation until the launcher closes. **Reset** restores the default folder.

| Game version | Folder prefix | Executable |
| --- | --- | --- |
| 16-bit Classic | `german` (DE) or `english` (EN) | `HOLIDAY.EXE` (DE) or `HOLIDAYE.EXE` (EN) |
| 16-bit HD | `hd` | `HOLIDAYHD.EXE` |
| 32-bit Classic | `german32` (DE) or `english32` (EN) | `HOLIDAY32.EXE` (DE) or `HOLIDAY32E.EXE` (EN) |
| 32-bit HD | `hd32` | `HOLIDAY32HD.EXE` |

- **Free · Classic** (`free`) uses the indexed replacement assets. 32-bit Classic needs **Original**.
- **Free · HD** (`rgb`) uses the 24-bit replacement assets with either HD version.
- **Original** (`original`) uses your own prepared retail media. Match the language of a Classic build. For bilingual builds, prepare the 12-scenario English set and the `Deutsch` files together with the appropriate runtime. See the [build and launch guide](../docs/build.md) and [retail installation instructions](../docs/install.md).

**Original text** selects a separate `play/<version>-<pack>-text/` installation with free media and compatible retail text. Run the free pack's `install.sh` into that folder with `HOLIDAY_TEXT_DE` and/or `HOLIDAY_TEXT_EN` set to your extracted German and English installation roots. Both roots need `TEXTE`. The English root also needs `UPGRADE`.

Each version and pack uses its own game folder for settings, scores and saves. The launcher starts the installed EXE from that folder and leaves installation to the game's setup process or the pack installer. For example, `play/hd32-rgb/` needs `HOLIDAY32HD.EXE` alongside the prepared HD files.

Both HD versions support English, German, saved language, a startup language prompt and **Skip intro**, and have a terrain fixes toggle and independent **Interface scale** and **Map scale** settings. Both default to 1×.

Choose **Free · HD** and **Map scale → 2×** for larger terrain, buildings, palms and vehicles. A current RGB installation supplies double-size artwork in `GRAFIK2`. Older packs and other profiles enlarge the installed 1× graphics. **Interface scale** controls menus and buttons.

**Window size** offers presets including 1920×1080, ultrawide 3440×1440 and 4K 3840×2160. You can type any width × height from 640×480 up to 8192 pixels per axis and 35,389,440 pixels total. **Game default** fits the primary desktop within those limits. The game clips explicit sizes to the desktop. The 2× interface requires at least 1280×960 after clipping and rounds odd dimensions down to the nearest even pixel.

### LAN multiplayer

Select **32-bit HD** to choose between **Solo**, **Host LAN** and **Join LAN**. All three use the same installation.

1. Select **Host LAN**, choose the language and HD settings, then click **Host LAN game**. Choose **2 players** for a new island or **Load LAN game** to resume a `.lan` save. When the map opens, share the host's IPv4 address.
2. On the guest computer, select **Join LAN** and enter that IPv4 address. Choose the local language, graphics and display settings. Click **Join LAN game** to connect over TCP port 17492.
3. On the host, verify the guest’s address and select **Allow Guest**. Use **Pass turn** to give the guest control of company 2. The guest uses the same button to return control.

The host can press Ctrl+S during either turn. Only the host needs the save file.
Both computers need a full installation. Each draws the shared island from
its own assets. Use a trusted network. See [LAN rules and limits](../docs/build.md#play-on-a-lan)
for victory conditions, reconnection and unsupported modes.

### Wine 8 on Linux

Wine 11.23 reached the Win16 HD menu and stalled at **Prepare game** in testing. Select **Wine 8 compatibility (Docker)** for a 16-bit build to use Wine 8.0 from the project's `rebrew/delphi:1.0-win16` image. This requires a local Docker daemon, `xauth`, and an X11 or XWayland display. If the image is missing, run `uv run --frozen rebrew toolchain pull delphi-1.0` from the repository root.

The container uses your user ID, a temporary Wine prefix and the selected installation for settings and saves. Prepare the game with local media paths. This mode uses the active X11 cookie and socket, host IPC for X11 shared memory, and unconfined seccomp for Wine's 32-bit memory operations. It runs with networking disabled and connects to desktop sound through the local PulseAudio or PipeWire socket when present.

Run the launcher tests with `python -m unittest discover -s launcher`.

## Artwork

Both launchers use the colors and banner of the [state machine atlas](../docs/statemachines/README.md). `banner.jpg` and `banner.png` come from `banner.webp` in `tools/fsm-atlas/src/site/`. `icon.png` and `launcher.ico` are pixel art after the island in `assets/logo.png`.

`SANS.TTF` and `SANSBOLD.TTF` are the 400 and 700 weights of the atlas's Latin IBM Plex Sans, without layout tables. IBM reserves the name Plex for its own release, so these modified copies, under the same [Open Font License](SANS-LICENSE.txt), are named Holiday Sans. `LAUNCHER.EXE` contains them. The Python launcher uses IBM Plex Sans if it is installed.
