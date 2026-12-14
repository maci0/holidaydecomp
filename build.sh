#!/bin/sh
set -eu
cd "$(dirname "$0")"
if [ "$#" -eq 1 ] && { [ "$1" = hd ] || [ "$1" = win32 ]; }; then
    ./build.sh main
    cmp original/holiday.exe dist/HOLIDAY.EXE
    ./build.sh english
    cmp original/holiday_en.exe dist/HOLIDAYE.EXE
    echo 'Both retail executables match.'
    if [ "$1" = win32 ]; then
        : "${DELPHI32:?Set DELPHI32 to the Delphi 6 SDK with BIN/DCC32.EXE and LIB/Obj}"
        compiler=$(realpath "$DELPHI32/BIN/DCC32.EXE")
        units=$(winepath -w "$DELPHI32/LIB/Obj")
        mkdir -p build dist
        work=$(mktemp -d build/win32.XXXXXX)
        uv run --frozen python tools/prepare_build_inputs.py english --free-data --win32-dir "$work"
        for unit in src/main/*.PAS src/data/*.INC src/main/HOLIDAY.DPR; do
            # Use the Win32 VCL Graphics unit.
            if [ "$unit" != src/main/GRAPHICS.PAS ]; then cp "$unit" "$work/"; fi
        done
        (
            cd "$work"
            i686-w64-mingw32-windres -J rc -O res -i HOLIDAYE.rc -o HOLIDAYE.RES
            for name in HOLIDAY32 HOLIDAY32HD; do
                defines='ENGLISH;FREE_DATA;BILINGUAL;HD_WIN32'
                if [ "$name" = HOLIDAY32HD ]; then defines="$defines;HD"; fi
                wine "$compiler" -Q -B -CG -GD "-U$units" '-AWinTypes=Windows;WinProcs=Windows' \
                    "-D$defines" '-$H-' '-$J+' '-$A-' '-$Z1' HOLIDAY.DPR
                mv HOLIDAY.exe "$name.EXE"
                mv HOLIDAY.map "$name.MAP"
            done
        )
        mv "$work"/HOLIDAY32*.EXE "$work"/HOLIDAY32*.MAP dist/
        exit 0
    fi
    uv run --frozen python tools/prepare_build_inputs.py english --free-data
    exec uv run --frozen rebrew build delphi src/main/HOLIDAY.DPR --target english \
        --dcc-args='-DENGLISH;FREE_DATA;BILINGUAL;HD' --output dist/HOLIDAYHD.EXE \
        --map dist/HOLIDAYHD.MAP --work-dir build/hd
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
    uv run --frozen python tools/prepare_build_inputs.py "$target" --free-data
    executable=HOLIDAY
    if [ "$target" = english ]; then
        executable=HOLIDAYE
    fi
    output="dist/free-data/$target/$executable"
    exec uv run --frozen rebrew build delphi src/main/HOLIDAY.DPR --target "$target" \
        --dcc-args=-DFREE_DATA --output "$output.EXE" --map "$output.MAP" --work-dir "build/$target"
fi

uv run --frozen python tools/prepare_build_inputs.py "$target"
uv run --frozen rebrew build delphi src/main/HOLIDAY.DPR --target "$target" \
    --output "bin/$target/HOLIDAY.EXE" --map "bin/$target/HOLIDAY.MAP" --work-dir "build/$target"
exec uv run --frozen python tools/optimize_executable.py "$target"
