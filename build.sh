#!/bin/sh
set -eu
cd "$(dirname "$0")"

build_free_win16() {
    target=$1
    output=$2
    work=$3
    defines=$4
    system=${5:-win16}
    mkdir -p "$work"
    stage=$(mktemp -d "$work/source.XXXXXX")
    uv run --frozen python tools/prepare_feature_inputs.py "$system" "$stage" "$target"
    exec uv run --frozen rebrew build delphi "$stage/HOLIDAY.DPR" --target "$target" \
        "--dcc-args=$defines" --output "$output.EXE" --map "$output.MAP" --work-dir "$work"
}

if [ "$#" -eq 1 ] && { [ "$1" = hd ] || [ "$1" = win32 ]; }; then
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
        # HOLIDAY32 and HOLIDAY32E are the original German and English game, HOLIDAYPLUS has every addition.
        build_win32() {
            uv run --frozen python tools/prepare_feature_inputs.py "$2" "$work/$1" "$3"
            (
                cd "$work/$1"
                i686-w64-mingw32-windres -J rc -O res -i "$4.rc" -o "$4.RES"
                wine "$compiler" -Q -B -CG -GD "-U$units" '-AWinTypes=Windows;WinProcs=Windows' \
                    "-D$5" "-\$H-" "-\$J+" "-\$A-" "-\$Z1" HOLIDAY.DPR
                mv HOLIDAY.exe "../$1.EXE"
                mv HOLIDAY.map "../$1.MAP"
            )
        }
        build_win32 HOLIDAY32 win32 main HOLIDAY 'HD_WIN32'
        build_win32 HOLIDAY32E win32 english HOLIDAYE 'ENGLISH;HD_WIN32'
        build_win32 HOLIDAYPLUS win32-hd english HOLIDAYE 'ENGLISH;HD_WIN32;FREE_DATA;BILINGUAL;HD;MULTIPLAYER'
        cp tools/lan/LANREAD.DPR src/probes/lan/LANSTATECHECK.DPR "$work/HOLIDAYPLUS/"
        (
            cd "$work/HOLIDAYPLUS"
            for name in LANREAD LANSTATECHECK; do
                wine "$compiler" -Q -B "-U$units" "-\$H-" "-\$J+" "-\$A-" "-\$Z1" "$name.DPR"
            done
            wine LANSTATECHECK.exe
        )
        mv "$work/HOLIDAYPLUS/LANREAD.exe" dist/LANREAD.EXE
        mv "$work"/HOLIDAY*.EXE "$work"/HOLIDAY*.MAP dist/
        exit 0
    fi
    # The reference of `c_build.py --check --edition hd`, not a released edition.
    build_free_win16 english dist/HOLIDAYHD build/hd '-DENGLISH;FREE_DATA;BILINGUAL;HD' win16-hd
fi

target=${1:-main}
case "$target" in
    main|english) ;;
    *) echo 'Usage: ./build.sh hd | win32 | ./build.sh [main|english] [--free-data]' >&2; exit 2 ;;
esac
if [ "$#" -gt 2 ] || { [ "$#" -eq 2 ] && [ "$2" != --free-data ]; }; then
    echo 'Usage: ./build.sh hd | win32 | ./build.sh [main|english] [--free-data]' >&2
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
