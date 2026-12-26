#!/bin/sh
# Build and check the launcher and the command-line installer in dist/ with the Delphi 6 compiler of the Win32 game.
# WAVEMIX.DLL, which every installation needs, comes from a sibling holiday-free-data checkout.
set -eu
cd "$(dirname "$0")/.."
root=$(pwd)
export WINEDEBUG="${WINEDEBUG:--all}"
if [ -n "${DELPHI32:-}" ]; then
    compiler=$(realpath "$DELPHI32/BIN/DCC32.EXE")
    units=$(winepath -w "$DELPHI32/LIB/Obj")
    run_dcc32() { wine "$compiler" "$@"; }
    run_win32() { wine "$@"; }
else
    borland_image=${BORLAND_IMAGE:-rebrew/borland:5.6-win32}
    units='Z:\opt\bcc56\LIB\Obj'
    run_dcc32() {
        docker run --rm -u "$(id -u):$(id -g)" -v "$(pwd):/work" -w /work \
            --entrypoint wine "$borland_image" /opt/bcc56/BIN/DCC32.EXE "$@"
    }
    run_win32() {
        docker run --rm -u "$(id -u):$(id -g)" -v "$(pwd):/work" -w /work \
            --entrypoint wine "$borland_image" "$@"
    }
fi
mkdir -p "$root/build" "$root/dist"
work=$(mktemp -d "$root/build/launcher.XXXXXX")
cleanup() { rm -rf -- "$work"; }
trap cleanup EXIT
trap 'cleanup; exit 130' INT
trap 'cleanup; exit 143' TERM
wavemix_dir=${FREE_DATA:-../holiday-free-data}/runtime
if [ ! -f "$root/dist/WAVEMIX.DLL" ]; then
    if [ -n "${DELPHI32:-}" ] && [ -f "$wavemix_dir/build32.sh" ]; then
        "$wavemix_dir/build32.sh" "$root/dist"
    elif [ -f "$wavemix_dir/WAVEMIX.DPR" ]; then
        wavemix_stage=$(mktemp -d "$work/wavemix.XXXXXX")
        cp "$wavemix_dir/WAVEMIX.DPR" "$wavemix_stage/"
        (
            cd "$wavemix_stage"
            run_dcc32 -Q -B "-U$units" "-\$H-" "-\$A-" WAVEMIX.DPR
        )
        mv "$wavemix_stage/WAVEMIX.dll" "$root/dist/WAVEMIX.DLL"
    fi
fi
for program in HOLIDAYPLUS.EXE HOLIDAY32E.EXE HOLIDAY32.EXE WAVEMIX.DLL; do
    [ -f "$root/dist/$program" ] || { echo "dist/$program is missing. Run make win32 first." >&2; exit 1; }
    cp "$root/dist/$program" "$work/"
done
cp launcher/*.PAS launcher/*.DPR launcher/LAUNCHER.rc launcher/LAUNCHER.manifest launcher/tunnel.sh launcher/clipboard.py launcher/launcher.ico \
    launcher/scene.jpg launcher/mark.txt launcher/wordmark.txt launcher/*.TTF "$work/"
i686-w64-mingw32-windres -J rc -O res -i "$work/LAUNCHER.rc" -o "$work/LAUNCHER.RES" -I "$work"
cd "$work"
for program in *.DPR; do
    run_dcc32 -Q -B "-U$units" "-\$H+" "-\$J-" "$program"
done
run_win32 LAUNCHCHECK.exe
for program in INSTALL LAUNCHER; do mv "$program.exe" "$root/dist/$program.EXE"; done
