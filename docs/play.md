# Install and play

The launcher installs Holiday Island on Windows or Linux and connects you with a second player on your network or over the internet.

## Get the launcher

Both downloads are on the [releases page](https://github.com/maci0/holidaydecomp/releases/latest).

### Windows

Put `HolidayIslandLauncher.exe` in a new folder where you can write, such as `C:\Games\Holiday Island`, and start it. Games, saves and settings stay in that folder. The program is unsigned: if Windows shows a SmartScreen warning, select **More info**, then **Run anyway**.

The launcher has been tested on Windows 10 and 11.

### Linux

The Flatpak includes Wine. These commands download the latest release, install it and start it:

```sh
curl -fLO https://github.com/maci0/holidaydecomp/releases/latest/download/HolidayIsland.flatpak
flatpak remote-add --user --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
flatpak install --user ./HolidayIsland.flatpak
flatpak run io.github.maci0.HolidayIsland
```

Afterwards **Holiday Island** is also in the application menu. The first start takes a few seconds longer while Wine sets itself up. Games and saves are in `~/.var/app/io.github.maci0.HolidayIsland/data/game/play`.

The Flatpak needs a 64-bit x86 computer. It can read, but not change, your home folder and mounted CDs. It includes FluidSynth and a soundfont for the MIDI music. Wine ignores the game's music volume slider: set the volume of FluidSynth in your desktop's sound settings instead.

To update, run the `curl` and `flatpak install` commands again. To remove the game with all saves:

```sh
flatpak uninstall --user --delete-data io.github.maci0.HolidayIsland
```

## Install the game

![First start: choose an ISO image or download the free assets](play/first-start.png)

The first start offers two ways. Either one installs the game and returns to the **Play** page.

- **Download the free assets** fetches 540 MB of new graphics, movies, sounds, speech and texts, in English and German.
- **Choose the ISO image** installs from an original CD. The launcher recognizes German and English CDs, and the game speaks the language of its CD. **CD drive or folder** does the same with a real CD.

Without a CD, **Find an ISO on archive.org** opens the matching page in your browser:

| CD | Page | Size |
| --- | --- | --- |
| English | [Holiday Island ISO](https://archive.org/details/holiday_island_iso_eng) | 347 MB |
| German | [Holiday Island (1996, Bomico)](https://archive.org/details/Holiday_Island_1996_Bomico_DE) | 210 MB |

Download the `.iso` file there, then select it in the launcher. These uploads are not part of this project, and the original game is still under copyright. Check that you may use them where you live.

**Mix original and free assets** chooses a source for each type, for example original graphics with free speech. See [launcher sources](../launcher/README.md#install).

To add a game later, open the **Install** page. It lists the CDs, images and free assets the launcher found. Beside each one that is missing is a button for its archive.org page or the download, whatever is already installed.

![The Install page with the free assets installed and both CDs missing](play/install.png)

![The game is ready to play](play/ready.png)

The **Play** page shows which data and languages the chosen game has. Select **Play**. A click skips the opening movies. Window size, interface scale and map scale are on the **Settings** page.

## Play on a LAN

You need two computers on the same network, both with the launcher, best from the same release. Any installed data will do: the German CD, the English CD, the free assets or a mix. The players' data can differ: each sees their own graphics and language, on Windows or Linux, and the host's prices apply to both.

1. **Both:** open the **Multiplayer** page, enter a name and choose which installed game to play with.
2. **Host:** select **Open a lobby**.
3. **Guest:** select the lobby in the list, then **Join the selected lobby**. The launcher searches every network of your computer, usually for a few seconds. If the list stays empty, enter the address shown on the host's screen and select **Join**.

   ![The guest selects Anna's lobby](play/find-lobby.png)

4. **Guest:** select **I am ready**. You can chat while you wait.
5. **Host:** select **Start the game**.

   ![Both players are ready in the lobby](play/lobby.png)

6. **Host:** choose the island and the number of computer **Rivals**, then select **2 players**. **One island** starts with land in view. Use **Load LAN game** to continue a saved match.

   ![The host chooses the island](play/new-island.jpg)

7. **Host:** when the island opens, the guest's game starts by itself. Select **Allow Guest**.

   ![The host lets the guest in](play/allow-guest.jpg)

Both players build at the same time and see each other's pointer. The status at the bottom left should say **Connected**.

![The guest sees Anna's pointer](play/both-players.jpg)

Only the host saves, with **Save LAN game** or Ctrl+S. The richer company in January 2056 wins. [LAN rules and limits](build.md#play-on-a-lan) has the details.

## Play over the internet

The launcher can connect two computers in different places, without an account or an open port. It downloads the program for this, Tailscale's [tailcat](https://github.com/tailscale/tailcat) (7 MB), from GitHub the first time.

1. **Both:** open the **Multiplayer** page, enter a name and select **Play over the internet**.

   ![The Multiplayer page with Play over the internet selected](play/internet.png)

2. **Host:** select **Open a lobby**, then **Copy the invite code**. Send the code to the other player, for example in a private message.
3. **Guest:** paste the code and select **Join**.
4. **Both:** go on with step 4 [above](#play-on-a-lan). Keep both launchers open during the game: closing one disconnects the players.

Whoever has the code can enter your lobby, so do not publish it. It works only until the host leaves; the next lobby has a new one. Everything between the two computers is encrypted. They find each other through Tailscale's servers, which also pass the data on if no direct connection is possible.

This needs Linux or a 64-bit Windows 10 (version 1803) or later. If Windows asks about its firewall, you can select **Cancel**: a game over the internet does not need the permission.

## If the players do not find each other

On a LAN:

- **Host:** when Windows asks about its firewall, first for the launcher and later for the game, select **Allow access** and leave the boxes as they are. Windows asks only once. To change the answer, search for **Allow an app through Windows Firewall** in the Start menu and check `launcher` and `holiday32hd`.
- With another firewall, open TCP 17492 and 17493 and UDP 17493 on the host. The guest needs no open port. With firewalld, run on the host: `sudo firewall-cmd --add-port=17492-17493/tcp --add-port=17493/udp`. With ufw: `sudo ufw allow 17492:17493/tcp` and `sudo ufw allow 17493/udp`.
- Guest Wi-Fi networks often keep devices apart. Use the normal network.
- If the host shows several addresses, use the one that starts like the guest's own, often `192.168.`.
- If the lobby says that the LAN versions differ, install the same release on both computers.

On a LAN, names, chat and game data are not encrypted: play on a network you trust.

Over the internet:

- "Lobby closed: no answer" means that the host left or the code is from an earlier lobby. Ask for a new code.
- Copy the whole code. It is one long line that starts with `tc`.
- Nothing to paste after **Copy the invite code**? On Linux without the Flatpak, install `python3`. Wine 10.17 to 11.13 needs it to share the code with other programs.
- Use the same release on both computers.
