# Install and play

The launcher installs Holiday Island on Windows or Linux and connects two players over LAN or internet.

## Get the launcher

Downloads are on the [releases page](https://github.com/maci0/holidaydecomp/releases/latest).

### Windows

Place `HolidayIslandLauncher.exe` in a new writable folder (e.g. `C:\Games\Holiday Island`) and launch it; games, saves and settings stay there. Because it is unsigned, on SmartScreen click **More info** then **Run anyway**. Tested on Windows 10 and 11.

### Linux

The Flatpak bundles Wine, FluidSynth and a MIDI soundfont (requires 64-bit x86):

```sh
curl -fLO https://github.com/maci0/holidaydecomp/releases/latest/download/HolidayIsland.flatpak
flatpak remote-add --user --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
flatpak install --user ./HolidayIsland.flatpak
flatpak run io.github.maci0.HolidayIsland
```

Adds **Holiday Island** to the application menu. First launch takes a few seconds for Wine setup. Games and solo saves live in `~/.var/app/io.github.maci0.HolidayIsland/data/game/play`, LAN saves in [a folder of their own](build.md#lan-saves). The Flatpak has read-only access to home and mounted CDs. Wine ignores the in-game music volume slider; adjust FluidSynth volume in desktop sound settings.

Update by rerunning `curl` and `flatpak install`. Remove game and saves:

```sh
flatpak uninstall --user --delete-data io.github.maci0.HolidayIsland
```

## Install the game

![First start: choose an ISO image or download the free assets](play/first-start.png)

First start offers two options, returning to **Play** afterward:

- **Download the free assets**: fetches 540 MB of replacement graphics, movies, sounds, speech and texts (English and German).
- **Choose the ISO image** / **CD drive or folder**: installs from a German or English retail CD/ISO in that CD's language.

Without a CD, **Find an ISO on archive.org** opens the corresponding page:

| CD | Page | Size |
| --- | --- | --- |
| English | [Holiday Island ISO](https://archive.org/details/holiday_island_iso_eng) | 347 MB |
| German | [Holiday Island (1996, Bomico)](https://archive.org/details/Holiday_Island_1996_Bomico_DE) | 210 MB |

Download the `.iso` and select it in the launcher. These third-party uploads are copyrighted; verify local legality.

**Mix original and free assets** picks sources per asset type (e.g. original graphics with free speech); see [launcher sources](../launcher/README.md#install).

To add games later, open **Install**: it lists detected CDs, images and free assets, with archive.org or download buttons beside missing ones.

![The Install page with the free assets installed and both CDs missing](play/install.png)

![The game is ready to play](play/ready.png)

**Play** shows the chosen game's data and languages; click **Play** (click skips opening movies). Configure window size, interface scale and map scale on **Settings**.

## Play on a LAN

Requires two computers on the same network with the launcher (ideally the same release). Each player may use any data (German CD, English CD, free assets or a mix) on Windows or Linux and sees their own graphics and language; host prices apply to both.

1. **Both:** open **Multiplayer**, enter a name and select an installed game.
2. **Host:** select **Open a lobby**.
3. **Guest:** pick the lobby and select **Join the selected lobby** (searches all host networks for a few seconds). If empty, enter the host's displayed address and select **Join**.

   ![The guest selects Anna's lobby](play/find-lobby.png)

4. **Guest:** select **I am ready** (chat works while waiting).
5. **Host:** select **Start the game**.

   ![Both players are ready in the lobby](play/lobby.png)

6. **Host:** choose the island, the number of computer **Rivals**, and **Two companies** (you compete) or **One company** (you share buildings and money). Then select **2 players**. **One island** starts with land in view. **Load LAN game** resumes a save.

   ![The host chooses the island](play/new-island.jpg)

7. Once the island opens, the guest's game auto-starts and joins. The host's game asks only about somebody who was not in the lobby: **Allow Guest** lets them in.

Both players build simultaneously and see each other's pointer. Bottom-left status shows **Connected** and the time a message takes there and back in milliseconds. The key after the icons shows a tick when connected, dots while waiting, a cross when the connection is gone; click it for graphs (Ctrl+F8).

![The guest sees Anna's pointer](play/both-players.jpg)

| Key | What it does |
| --- | --- |
| **Enter** | Write to the other player; Enter again sends |
| **J** | Go to the other player's pointer |
| **+** and **-** | Game speed, only for the host |
| **K** | List all keys |

Only the host saves (**Save LAN game** or Ctrl+S); the game also saves by itself every five minutes as **Autosave**. **Load LAN game** opens with the newest save filled in, whichever installed game you play with. The saves are in [one folder](build.md#lan-saves). Richer company in January 2056 wins; players who share a company win if no rival is richer. See [LAN rules and limits](build.md#play-on-a-lan).

## Play over the internet

Connects two remote computers with no account or open port by downloading Tailscale's [tailcat](https://github.com/tailscale/tailcat) (7 MB) from GitHub on first use.

1. **Both:** open **Multiplayer**, enter a name and enable **Play over the internet**.

   ![The Multiplayer page with Play over the internet selected](play/internet.png)

2. **Host:** select **Open a lobby**, then **Copy the invite code** and send it privately to the guest.
3. **Guest:** paste the code and select **Join**.
4. **Both:** continue from step 4 [above](#play-on-a-lan). Keep both launchers open during play; closing either disconnects.

Keep invite codes private: anyone with the code can join until the host leaves (each lobby gets a new code). Traffic is encrypted and brokered (and relayed if needed) via Tailscale's servers. Requires Linux or 64-bit Windows 10 (version 1803) or later. You may **Cancel** Windows Firewall prompts for internet play.

## If the players do not find each other

On a LAN:

- **Host:** allow Windows Firewall prompts for both launcher and game (**Allow access**, keeping default checkboxes). To edit later, open **Allow an app through Windows Firewall** in Start and check `launcher` and `holiday32hd`.
- Other firewalls (host only; guest needs no open port): allow TCP 17492, TCP 17493 and UDP 17493. firewalld: `sudo firewall-cmd --add-port=17492-17493/tcp --add-port=17493/udp`; ufw: `sudo ufw allow 17492:17493/tcp` and `sudo ufw allow 17493/udp`.
- Avoid guest Wi-Fi with client isolation.
- With multiple host addresses, pick the one matching the guest's prefix (often `192.168.`).
- On LAN version mismatch, install the same release on both machines.

LAN names, chat and game data are unencrypted; use a trusted network.

Over the internet:

- "Lobby closed: no answer": host left or code is stale; request a new code.
- Copy the entire single-line code starting with `tc`.
- Empty paste after **Copy the invite code** on non-Flatpak Linux: install `python3` (needed by Wine 10.17 to 11.13).
- Use the same release on both computers.
