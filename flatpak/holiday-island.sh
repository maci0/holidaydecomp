#!/bin/sh
# Runs the launcher from a writable folder: ~/.var/app/io.github.maci0.HolidayIsland/data/game
set -eu
export WINEPREFIX="$XDG_DATA_HOME/wine"
# The game needs neither .NET nor HTML; without this, Wine offers to download them.
export WINEDLLOVERRIDES="mscoree,mshtml="
export WINEDEBUG="${WINEDEBUG:--all}"
# Wine's PulseAudio driver has no MIDI and keeps a processor core busy looking for it. ALSA reaches PulseAudio too.
# Wine plays MIDI on the first ALSA port, often one of PipeWire's, unless MIDIMap names another ("client - port").
if ! grep -qs '"szPname"="Holiday Island - Holiday Island"' "$WINEPREFIX/user.reg"; then
    wine reg add 'HKCU\Software\Wine\Drivers' /v Audio /d alsa /f >/dev/null
    wine reg add 'HKCU\Software\Microsoft\Windows\CurrentVersion\Multimedia\MIDIMap' \
        /v szPname /d 'Holiday Island - Holiday Island' /f >/dev/null
    wineserver -w
fi
# FluidSynth reads commands from its input and spins at the end of it, so the input is a pipe that stays open.
pipe=$(mktemp -u)
mkfifo "$pipe"
exec 3<>"$pipe"
rm "$pipe"
fluidsynth -q -a pulseaudio -m alsa_seq -g 1 -o midi.portname='Holiday Island' \
    /app/share/soundfonts/FluidR3Mono_GM.sf3 <&3 >/dev/null 2>&1 &
trap 'kill $! 2>/dev/null || :' EXIT
game=$XDG_DATA_HOME/game
mkdir -p "$game/play"
cp -f /app/share/holiday-island/LAUNCHER.EXE "$game/"
cd "$game"
status=0
wine LAUNCHER.EXE "$@" || status=$?
# A game can outlast the launcher.
wineserver -w
exit "$status"
