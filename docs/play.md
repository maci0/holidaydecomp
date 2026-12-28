# Install and play

The launcher installs Holiday Island on Windows or Linux and connects two players over LAN or internet.

## Get the launcher

Downloads are on the [releases page](https://github.com/maci0/holidaydecomp/releases/latest).

### Windows

Place `HolidayIslandLauncher.exe` in a new writable folder (e.g. `C:\Games\Holiday Island`) and launch it; games and saves stay there. The launcher remembers your games and settings, also when you start a newer download from another folder. Because it is unsigned, on SmartScreen click **More info** then **Run anyway**. Tested on Windows 10 and 11.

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

![First start: the original game or the free version](play/first-start.png)

First start offers two games. One click installs the chosen one and starts it:

- **The original game**: from a German or English retail CD or its image, in that CD's language. The German *Erweiterte Version* of 1997 works, too. The launcher finds an inserted CD and an image in `Downloads` by itself; **ISO image...** and **CD or folder...** show it another place.
- **The free version**: replacement graphics, movies, sounds, speech and texts (English and German). **Download and play** fetches 540 MB first.

Without a CD, **archive.org...** opens the page of the English or German one in your browser:

| CD | Page | Size |
| --- | --- | --- |
| English | [Holiday Island ISO](https://archive.org/details/holiday_island_iso_eng) | 347 MB |
| German | [Holiday Island (1996, Bomico)](https://archive.org/details/Holiday_Island_1996_Bomico_DE) | 210 MB |

The expanded German CD has no such page. Download the `.iso`. The launcher looks in `Downloads` when you return to it; otherwise select the file there. These third-party uploads are copyrighted; verify local legality.

![A mix of original and free files, ready to play](play/ready.png)

From then on the launcher opens ready to play: click **Play** or press Enter (a click skips the opening movies).

**Original**, **Free** and **Mix** choose the files to play with; **Mix** has a choice for every type, such as original movies with free graphics. If you have that game already, the launcher switches to it. If not, **Play** installs it first, in a folder of its own, and then starts it. **Cancel** stops the installation. Your other games and their saves stay as they are. If a CD or the free files are missing, the page says so and asks for them.

**Settings** has the window size, the size of menus and map, the frame limit, and the [local achievements](achievements.md) toggle (press **E** in game to view progress).

You need **Install** only to choose the sources, the edition or the target folder yourself; see [launcher sources](../launcher/README.md#install). With the CDs of several editions, a list there offers **German, 1996** (six scenarios), **German expanded, 1997** (twelve), **English, 1997** (twelve) and **Both languages**. Install as many as you like and switch between them on **Play**.

![The Install page with a German, an expanded German and an English CD, and the list of editions](play/install.png)

## Play on a LAN

Requires two computers on the same network with the launcher (ideally the same release). Each player may use any data (either German CD, English CD, free assets or a mix) on Windows or Linux and sees their own graphics and language; host prices apply to both.

1. **Both:** open **Multiplayer**, enter a name and select an installed game.
2. **Host:** select **Open a lobby**.
3. **Guest:** select **Join** beside the lobby (the search takes a few seconds). If the list stays empty, enter the host's displayed address and select **Join**.

   ![The guest joins Anna's lobby](play/find-lobby.png)

4. **Guest:** select **I am ready** (**Not ready** takes it back; chat works while waiting).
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

1. **Both:** open **Multiplayer**, enter a name and choose **Internet** instead of **This network**.

   ![The Multiplayer page with Internet selected](play/internet.png)

2. **Host:** select **Open a lobby**, then **Copy the invite code** and send it privately to the guest.
3. **Guest:** paste the code and select **Join**.
4. **Both:** continue from step 4 [above](#play-on-a-lan). Keep both launchers open during play; closing either disconnects.

Keep invite codes private: anyone with the code can join until the host leaves (each lobby gets a new code). Traffic is encrypted and brokered (and relayed if needed) via Tailscale's servers. Requires Linux or 64-bit Windows 10 (version 1803) or later. You may **Cancel** Windows Firewall prompts for internet play.

## If the players do not find each other

On a LAN:

- **Host:** allow Windows Firewall prompts for both launcher and game (**Allow access**, keeping default checkboxes). To edit later, open **Allow an app through Windows Firewall** in Start and check the entries of the launcher and of `HOLIDAYPLUS`.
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
