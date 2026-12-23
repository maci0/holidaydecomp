#!/bin/sh
set -eu
cd "$(dirname "$0")"

build_free_win16() {
    target=$1
    output=$2
    work=$3
    defines=$4
    mkdir -p "$work"
    stage=$(mktemp -d "$work/source.XXXXXX")
    uv run --frozen python tools/prepare_build_inputs.py "$target" --free-data --win16-dir "$stage"
    exec uv run --frozen rebrew build delphi "$stage/HOLIDAY.DPR" --target "$target" \
        "--dcc-args=$defines" --output "$output.EXE" --map "$output.MAP" --work-dir "$work"
}

if [ "$#" -eq 1 ] && { [ "$1" = hd ] || [ "$1" = win32 ] || [ "$1" = multiplayer ]; }; then
    ./build.sh main
    cmp original/holiday.exe dist/HOLIDAY.EXE
    ./build.sh english
    cmp original/holiday_en.exe dist/HOLIDAYE.EXE
    echo 'Both retail executables match.'
    if [ "$1" != hd ]; then
        : "${DELPHI32:?Set DELPHI32 to the Delphi 6 SDK with BIN/DCC32.EXE and LIB/Obj}"
        compiler=$(realpath "$DELPHI32/BIN/DCC32.EXE")
        units=$(winepath -w "$DELPHI32/LIB/Obj")
        mkdir -p build dist
        work=$(mktemp -d "build/$1.XXXXXX")
        if [ "$1" = multiplayer ]; then
            names=HOLIDAY32MP
        else
            names='HOLIDAY32 HOLIDAY32HD'
        fi
        uv run --frozen python tools/prepare_build_inputs.py english --free-data --win32-dir "$work"
        (
            cd "$work"
            i686-w64-mingw32-windres -J rc -O res -i HOLIDAYE.rc -o HOLIDAYE.RES
            for name in $names; do
                defines='ENGLISH;FREE_DATA;BILINGUAL;HD_WIN32'
                case "$name" in
                    HOLIDAY32HD) defines="$defines;HD" ;;
                    HOLIDAY32MP) defines="$defines;HD;MULTIPLAYER" ;;
                esac
                wine "$compiler" -Q -B -CG -GD "-U$units" '-AWinTypes=Windows;WinProcs=Windows' \
                    "-D$defines" "-\$H-" "-\$J+" "-\$A-" "-\$Z1" HOLIDAY.DPR
                mv HOLIDAY.exe "$name.EXE"
                mv HOLIDAY.map "$name.MAP"
            done
            if [ "$1" = multiplayer ]; then
                cp ../../tools/lan/LANREAD.DPR ../../src/probes/lan/LANSTATECHECK.DPR .
                for name in LANREAD LANSTATECHECK; do
                    wine "$compiler" -Q -B "-U$units" "-\$H-" "-\$J+" "-\$A-" "-\$Z1" "$name.DPR"
                done
                wine LANSTATECHECK.exe
                mv LANREAD.exe ../../dist/LANREAD.EXE
            fi
        )
        mv "$work"/HOLIDAY32*.EXE "$work"/HOLIDAY32*.MAP dist/
        exit 0
    fi
    build_free_win16 english dist/HOLIDAYHD build/hd '-DENGLISH;FREE_DATA;BILINGUAL;HD'
fi

target=${1:-main}
case "$target" in
    main|english) ;;
    *) echo 'Usage: ./build.sh hd | win32 | multiplayer | ./build.sh [main|english] [--free-data]' >&2; exit 2 ;;
esac
if [ "$#" -gt 2 ] || { [ "$#" -eq 2 ] && [ "$2" != --free-data ]; }; then
    echo 'Usage: ./build.sh hd | win32 | multiplayer | ./build.sh [main|english] [--free-data]' >&2
    exit 2
fi

if [ "${2:-}" = --free-data ]; then
    executable=HOLIDAY
    if [ "$target" = english ]; then
        executable=HOLIDAYE
    fi
    build_free_win16 "$target" "dist/free-data/$target/$executable" "build/$target" -DFREE_DATA
fi

uv run --frozen python tools/prepare_build_inputs.py "$target"
uv run --frozen rebrew build delphi src/main/HOLIDAY.DPR --target "$target" \
    --output "bin/$target/HOLIDAY.EXE" --map "bin/$target/HOLIDAY.MAP" --work-dir "build/$target"
exec uv run --frozen python tools/optimize_executable.py "$target"
