# Holiday Island launcher

![Play page of the launcher](native.png)

`LAUNCHER.EXE` runs on Windows and Wine (English/German): installs/starts Win32 builds, starts detected 16-bit builds where supported, and hosts a LAN/internet two-player lobby. For end-user setup, see [Install and play](../docs/play.md).

```sh
make win32 launcher    # DELPHI32 names the Delphi 6 SDK
wine dist/LAUNCHER.EXE
```

Single-file bundle embedding `HOLIDAYPLUS.EXE`, `HOLIDAY32E.EXE`, `HOLIDAY32.EXE` and `WAVEMIX.DLL`. Unpacks them into the games it installs and updates every listed game when its embedded build timestamp is newer (ignoring file mtimes), replacing legacy `HOLIDAY32HD.EXE` and `HOLIDAY32MP.EXE`.

Settings and the list of games live in `%APPDATA%\Holiday Island\LAUNCHER.INI`, so every copy of the launcher knows them. A `LAUNCHER.INI` beside the program, as older launchers wrote it, is read too and kept up to date; of two files the newer one decides the settings, and the games of both count. A listed folder that is gone stays in the list: the launcher looks beside it for a new name and otherwise asks.

Games and downloads go into `play` beside the launcher. From a read-only or temporary folder they go to `%LOCALAPPDATA%\Holiday Island`, and beside a 16-bit game into the subfolder `Launcher` to keep its `WAVEMIX.DLL`.

Scans its own folder, `play` inside/beside it, the listed games and user-added folders/subfolders. Writable folders with complete game data (without a 16-bit retail program) get the embedded Win32 executables and `setup.dat` unpacked in place so they are playable immediately without re-installing. Reports data type (German CD, English CD, both CDs, free assets, mix, or incomplete; distinguished by one reference file's size per type, naming a missing file on **Play**) and languages. Lists call a game by its files and language, such as **Mix, German** (no language if it speaks both), with its folder beside the name. Because `make clean` deletes `dist/`, install into `play/` inside this repo.

## Versions

- **Plus**: full additions + multiplayer; **Settings** controls window size, interface/map scale, frame limit, VSync, smooth terrain edges and intro.
- **32-bit Classic**: Win32 retail ports (`HOLIDAY32.EXE` German, `HOLIDAY32E.EXE` English); assigned automatically to matching-language original or free assets.

## Install

First launch offers the original game (ISO, CD or folder) and the free version; one click installs and starts it. Nothing is downloaded or installed without a click.

**Play** has the choice between **Original**, **Free** and **Mix** (by type, see below):

| Situation | **Play** |
| --- | --- |
| A complete game has exactly these files, the language and the version | Switches to it at once |
| None has, the sources are there | Installs it into a new folder, then starts it |
| The CD would bring only the other language | Says so, and offers to add the other CD |
| A source is missing | Names it and offers the file picker, archive.org or the download |

**Install** is for choosing sources and target yourself. When the selected files already exist in an installed game and no custom target folder is typed, the action button offers **Play existing** instead of duplicating the install. It lists three sources (German original, English original, free assets), auto-populating from last session, images beside the launcher / in `play` / in `Downloads`, CD drives and installed games (with archive.org or download buttons for missing ones). Add via picker or drag-and-drop:
- German/English CD (drive, folder, or `.iso`/`.bin`/`.img`/`.mdf` raw-sector image)
- prepared [free asset pack](https://github.com/maci0/holiday-free-data) folder
- pure-original or pure-free installed game

Complete sources replace incomplete ones; truncated images are rejected. Choose **Original** or **Free** per type:

| Type | Contents |
| --- | --- |
| Graphics | Bitmaps and position tables (free includes 2× map) |
| Movies | `FILMHI` and `FILMLO` |
| Sound effects | `SOUND` and `SOUNDLO` |
| Music | `MUSIK` |
| News speech | `SPRA*` |
| Rules and texts | Prices, scenarios, tutorial and all texts (kept together) |

Rules and texts determine languages:

| Source | Languages |
| --- | --- |
| Free | English and German |
| Both original CDs | English and German |
| Original English CD | English |
| Original German CD | German (32-bit versions only) |

Games lacking the launcher's language launch in their available language. Missing files on the chosen CD (e.g. extra ending movies on German CD) fall back to other sources. Target must be a new folder (defaults: `play\holiday-german`, `-english`, `-original`, `-free`, `-mixed`, with a number if it exists). An installation runs in `<target>.part` and gets its name when it is complete, so a cancelled, failed or killed one never counts as a game; `<target>.lock` keeps a second launcher away meanwhile.

Linux CLI (`install.sh`, also accepts raw free-asset checkouts using Python, Pillow, FFmpeg and `DELPHI32`):

```sh
launcher/install.sh play/holiday german.iso
launcher/install.sh play/mixed german.iso ../holiday-free-data --rules=free --music=free
```

`launcher/free-iso.sh` builds `dist/holiday-free.iso` from a sibling free-asset checkout; `FreeUrl` in `MAINWIN.PAS` pins the release URL (override via `HOLIDAY_FREE_URL`). Windows CLI: `INSTALL.EXE play\holiday /from=D:\ /from=C:\free /rules=free` (no args prints usage).

## LAN lobby

1. Host clicks **Open a lobby** on **Multiplayer**; guest selects it or enters host IPv4.
2. Guest clicks **I am ready** (**Not ready** takes it back), host clicks **Start the game**.
3. Host picks **2 players** or **Load LAN game**; when the island opens, guest auto-connects. The launcher gives the guest's address to the host's game (`/guest`), which lets it in without asking.

**Multiplayer** lists games with `HOLIDAYPLUS.EXE` (last entry opens **Install**) and passes lobby player names to the game.

Lobby compares the LAN protocol tag inside each player's `HOLIDAYPLUS.EXE` (builds and data may differ; see [protocol rules](../docs/build.md#play-on-a-lan)). Host firewall must allow TCP 17492, TCP 17493 and UDP 17493 (guest needs none). Traffic is unencrypted; use a trusted network.

With **Multiplayer** open on **This network**, launcher listens on UDP 17493 and probes every interface via broadcast plus unicast sweep on private `/24` subnets (`10.x`, `172.16.x`–`172.31.x`, `192.168.x`; ≤254 addresses, ~3 s per network, every 10 s; virtual/Docker networks rotate one per round; `/32` VPNs like Tailscale with mask `255.255.255.255` require manual IP entry).

### Over the internet

With **Internet**, `TUNNEL.PAS` runs [tailcat](https://github.com/tailscale/tailcat) 0.8.0 (downloaded from GitHub into `tailcat/` and SHA-256 verified against `TUNNEL.PAS`; update `Version` and both checksums together):
- Host: `tailcat serve` exposes TCP 17492 and 17493 under a fresh invite code; lobby and game (`/host=127.0.0.1`) bind only 127.0.0.1 (no LAN broadcast, no Windows Firewall prompt).
- Guest: `tailcat forward` maps both ports on 127.0.0.1 using the same LAN protocol.

| System | Program |
| --- | --- |
| Windows 10 1803+, 64-bit | `tailcat.exe` (unpacked via Windows `tar.exe`; job object ties lifetime to launcher) |
| Wine on 64-bit x86 Linux | Linux `tailcat` (`tailcat.exe` crashes under Wine); `tunnel.sh` supervises it and terminates on launcher exit/crash (Wine lacks pipes/handles for Linux children) |

Workaround for Wine 10.17–11.13 (including Flatpak Wine 11.0; [fixed in 11.14](https://github.com/wine-mirror/wine/commit/a33000a6a0)): **Copy the invite code** invokes `clipboard.py` via system `python3` + libX11 using a temp file it deletes (no-op if clipboard already works).

Tunnel closes when the lobby/launcher exits (prompts before closing mid-game). Invite codes act as bearer passwords while open and appear in guest tailcat CLI args (visible to local users). Saved as `Internet` in `LAUNCHER.INI`.

## Flatpak

`flatpak/build.sh` packages `dist/LAUNCHER.EXE`, Flathub Wine base, FluidSynth and FluidR3 Mono soundfont into `dist/HolidayIsland.flatpak` (requires `flatpak-builder` and user Flathub remote).

## Python launcher

![Python launcher with version, assets, language and display settings](launcher.png)

`holiday.py` launches 16-bit and 32-bit builds (optionally 16-bit via Docker Wine 8 on Linux) from per-variant folders under `play/<version>-<pack>/`. Requires Python 3.10+ with Tk (`python launcher/holiday.py` from repo root); on Linux needs compatible `wine` on `PATH` (`WINEPREFIX` optional; 32-bit Wine 8.0 runs Win16); Windows runs EXEs directly (Win16 requires Win16 support). Prefers Plus + Free HD when installed; **Browse…** overrides until exit, **Reset** restores default.

| Game version | Folder prefix | Executable |
| --- | --- | --- |
| 16-bit Classic | `german` (DE) or `english` (EN) | `HOLIDAY.EXE` (DE) or `HOLIDAYE.EXE` (EN) |
| 32-bit Classic | `german32` (DE) or `english32` (EN) | `HOLIDAY32.EXE` (DE) or `HOLIDAY32E.EXE` (EN) |
| Plus | `plus` | `HOLIDAYPLUS.EXE` |

- **Free · Classic** (`free`): indexed replacement assets for 16-bit Classic, 32-bit Classic and Plus.
- **Free · HD** (`rgb`): 24-bit replacement assets for Plus; with **Map scale → 2×**, current RGB packs supply `GRAFIK2` 2× sheets (older packs/profiles upscale 1× graphics).
- **Original** (`original`): prepared retail media (matching language for Classic; 12-scenario English + `Deutsch` + runtime for bilingual; see [build guide](../docs/build.md) and [install guide](../docs/install.md)).
- **Original text**: `play/<version>-<pack>-text/` combining free media with retail text via free-pack `install.sh` using `HOLIDAY_TEXT_DE` / `HOLIDAY_TEXT_EN` (both need `TEXTE`; English needs `UPGRADE`).

Each folder holds its own EXE (e.g. `play/plus-rgb/HOLIDAYPLUS.EXE`), settings, scores and saves. Plus supports language selection/prompt, **Skip intro**, terrain fixes, **Interface scale** and **Map scale** (default 2×), and **Window size** presets (1920×1080, 3440×1440, 3840×2160) or custom sizes from 640×480 up to 8192 px/axis and 35,389,440 px total (**Game default** fits primary desktop; clipped to desktop; 2× interface needs ≥1280×960 after clipping and rounds odd dimensions down to even).

### LAN multiplayer

Under **Plus**, choose **Solo**, **Host LAN** or **Join LAN** (same install):
1. Host selects **Host LAN** → **Host LAN game** → **2 players** or **Load LAN game** (`.lan`), and shares IPv4.
2. Guest selects **Join LAN**, enters IPv4, clicks **Join LAN game** (TCP 17492).
3. Host verifies address and clicks **Allow Guest**. Only the host saves (Ctrl+S) and needs the save file. Both sides need full installs on a trusted network; see [LAN rules](../docs/build.md#play-on-a-lan).

### Wine 8 on Linux

Because Wine 11.23 stalled at **Prepare game** on the since-removed 16-bit HD game, **Wine 8 compatibility (Docker)** runs 16-bit builds in `rebrew/delphi:1.0-win16` (pull via `uv run --frozen rebrew toolchain pull delphi-1.0`; needs Docker, `xauth`, X11/XWayland). Uses host UID, temp Wine prefix, selected game folder, active X11 cookie/socket, host IPC (X11 SHM), unconfined seccomp (32-bit Wine), no network, and local PulseAudio/PipeWire socket if present.

Tests: `python -m unittest discover -s launcher`.

## Window

| Unit | Job |
| --- | --- |
| `MAINWIN.PAS` | The window: pages, texts and what the buttons do |
| `FLAT.PAS` | Colors, letters, the boarding pass and its items: tabs, buttons, lists and text fields |
| `PAINT.PAS` | Shapes, letters and pictures with smooth edges |
| `WORK.PAS` | Threads for whatever reads disks or settings, copies, downloads or starts programs |

The window has 1200 x 648 units and scales with the monitor's DPI, down to a 1024 x 768 screen. Without Windows' **Animation effects** the ticket does not tear.

It draws itself. Items are no windows; the only native control is the edit box over the text field in use, so screen readers find just that box and the title. Shapes are drawn into memory, letters are kept as masks for each size, and a thread prepares the poster with an empty pass at the start.

- A message draws at most once, and only pixels that differ reach the screen.
- No click, key, hover or drawing may use a file, the registry, the network or another program. A thread of `WORK.PAS` does that and posts its result; the window drops one that is out of date. The lobby's sockets are the exception: they never block, and the search opens them after the page is on the screen.
- Timers run only while something is being saved, searched, installed or connected.

`LAUNCHCHECK.DPR` opens the real window with test games and settings of its own, clicks through it, counts the drawings and watches the system calls of its thread.

## Artwork

`banner.png` comes from `tools/fsm-atlas/src/site/banner.webp`, `icon.png`/`launcher.ico` are pixel art from `assets/logo.png`. `scene.jpg` is the poster behind the boarding pass, `mark.txt` and `wordmark.txt` the outlines of the mark and title.

`POSTER.TTF` and `LABEL.TTF` are Barlow Condensed ExtraBold and SemiBold under the [Open Font License](BARLOW-LICENSE.txt). `SANS.TTF` and `SANSBOLD.TTF` are IBM Plex Sans Latin 400/700 without layout tables, renamed Holiday Sans under [Open Font License](SANS-LICENSE.txt) to respect IBM's reserved Plex name (embedded in `LAUNCHER.EXE`; Python launcher uses installed IBM Plex Sans).
