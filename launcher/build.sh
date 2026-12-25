#!/bin/sh
# Build and check the launcher and the command-line installer in dist/ with the Delphi 6 compiler of the Win32 game.
# WAVEMIX.DLL, which every installation needs, comes from a sibling holiday-free-data checkout.
set -eu
cd "$(dirname "$0")/.."
: "${DELPHI32:?Set DELPHI32 to the Delphi 6 SDK with BIN/DCC32.EXE and LIB/Obj}"
export WINEDEBUG="${WINEDEBUG:--all}"
compiler=$(realpath "$DELPHI32/BIN/DCC32.EXE")
units=$(winepath -w "$DELPHI32/LIB/Obj")
mkdir -p build dist
work=$(mktemp -d build/launcher.XXXXXX)
trap 'rm -rf -- "$work"' EXIT
wavemix=${FREE_DATA:-../holiday-free-data}/runtime/build32.sh
if [ ! -f dist/WAVEMIX.DLL ] && [ -f "$wavemix" ]; then "$wavemix" dist; fi
for program in HOLIDAYPLUS.EXE HOLIDAY32E.EXE HOLIDAY32.EXE WAVEMIX.DLL; do
    [ -f "dist/$program" ] || { echo "dist/$program is missing. Run make win32 first." >&2; exit 1; }
    cp "dist/$program" "$work/"
done
cp launcher/*.PAS launcher/*.DPR launcher/LAUNCHER.rc launcher/LAUNCHER.manifest launcher/tunnel.sh launcher/clipboard.py launcher/launcher.ico \
    launcher/scene.jpg launcher/mark.txt launcher/wordmark.txt launcher/*.TTF "$work/"
i686-w64-mingw32-windres -J rc -O res -i "$work/LAUNCHER.rc" -o "$work/LAUNCHER.RES" -I "$work"
cd "$work"
for program in *.DPR; do
    wine "$compiler" -Q -B "-U$units" "-\$H+" "-\$J-" "$program"
done
wine LAUNCHCHECK.exe
for program in INSTALL LAUNCHER; do mv "$program.exe" "../../dist/$program.EXE"; done
