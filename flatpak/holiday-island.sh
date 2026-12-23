#!/bin/sh
# Runs the launcher from a writable folder: ~/.var/app/io.github.maci0.HolidayIsland/data/game
set -eu
export WINEPREFIX="$XDG_DATA_HOME/wine"
# The game needs neither .NET nor HTML; without this, Wine offers to download them.
export WINEDLLOVERRIDES="mscoree,mshtml="
export WINEDEBUG="${WINEDEBUG:--all}"
# Wine's PulseAudio driver has no MIDI and keeps a processor core busy looking for it. ALSA reaches PulseAudio too.
if ! grep -qs '"Audio"="alsa"' "$WINEPREFIX/user.reg"; then
    wine reg add 'HKCU\Software\Wine\Drivers' /v Audio /d alsa /f >/dev/null
    wineserver -w
fi
game=$XDG_DATA_HOME/game
mkdir -p "$game/play"
cp -f /app/share/holiday-island/LAUNCHER.EXE "$game/"
cd "$game"
exec wine LAUNCHER.EXE "$@"
