# Install and play

The launcher installs Holiday Island on Windows or Linux and finds a second player on your network.

## Get the launcher

Both downloads are on the [releases page](https://github.com/maci0/holidaydecomp/releases/latest).

### Windows

Put `HolidayIslandLauncher.exe` in a new folder where you can write, such as `C:\Games\Holiday Island`, and start it. Games, saves and settings stay in that folder. The program is unsigned: if Windows shows a SmartScreen warning, select **More info**, then **Run anyway**.

The launcher has been tested under Wine, not yet on Windows itself.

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

1. **Both:** open the **LAN game** page and enter a name.
2. **Host:** select **Open a lobby**.
3. **Guest:** select the lobby in the list, then **Join the selected lobby**. The launcher searches every network of your computer, usually for a few seconds. If the list stays empty, enter the address shown on the host's screen and select **Join**.

   ![The guest selects Anna's lobby](play/find-lobby.png)

4. **Guest:** select **I am ready**. You can chat while you wait.
5. **Host:** select **Start the game**.

   ![Both players are ready in the lobby](play/lobby.png)

6. **Host:** choose the island and select **2 players**. **One island** starts with land in view. Use **Load LAN game** to continue a saved match.

   ![The host chooses the island](play/new-island.jpg)

7. **Host:** when the island opens, the guest's game starts by itself. Select **Allow Guest**.

   ![The host lets the guest in](play/allow-guest.jpg)

The players take turns. The button at the top left shows whose turn it is, and **Pass turn** hands over. The status at the bottom left should say **Connected**.

![It is the guest's turn](play/guest-turn.jpg)

Only the host saves, with **Save LAN game** or Ctrl+S. The richer company in January 2056 wins. [LAN rules and limits](build.md#play-on-a-lan) has the details.

### If the players do not find each other

- Allow the launcher and the game when Windows asks about network access, for private networks.
- Otherwise open TCP 17492 and 17493 and UDP 17493 on the host. The guest needs no open port. With firewalld, run on the host: `sudo firewall-cmd --add-port=17492-17493/tcp --add-port=17493/udp`. With ufw: `sudo ufw allow 17492:17493/tcp` and `sudo ufw allow 17493/udp`.
- Guest Wi-Fi networks often keep devices apart. Use the normal network.
- If the host shows several addresses, use the one that starts like the guest's own, often `192.168.`.
- If the lobby says that the LAN versions differ, install the same release on both computers.

Names, chat and game data are not encrypted: play on a network you trust.
