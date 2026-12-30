#!/bin/sh
set -eu
cd "$(dirname "$0")"

if [ "$#" -eq 1 ] && [ "$1" = retail ]; then
    ./build.sh main
    cmp original/holiday.exe dist/HOLIDAY.EXE
    ./build.sh english
    cmp original/holiday_en.exe dist/HOLIDAYE.EXE
    ./build.sh erweitert
    cmp original/holiday_erw.exe dist/HOLIDAYX.EXE
    ./build.sh japan
    cmp original/holiday_jp.exe dist/HOLIDAYJ.EXE
    echo 'All four retail executables match.'
    exit 0
fi

if [ "$#" -eq 1 ] && [ "$1" = win32 ]; then
    ./build.sh retail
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
    mkdir -p build dist
    work=$(mktemp -d "build/$1.XXXXXX")
    trap 'rm -rf -- "$work"' EXIT
    # HOLIDAY32, HOLIDAY32E and HOLIDAY32X are the original German, English and German expanded game; HOLIDAYPLUS has every addition.
    build_win32() {
        uv run --frozen python tools/prepare_feature_inputs.py "$2" "$work/$1" "$3"
        (
            cd "$work/$1"
            i686-w64-mingw32-windres -J rc -O res -i "$4.rc" -o "$4.RES"
            run_dcc32 -Q -B -CG -GD "-U$units" '-AWinTypes=Windows;WinProcs=Windows' \
                "-D$5" "-\$H-" "-\$J+" "-\$A-" "-\$Z1" HOLIDAY.DPR
            mv HOLIDAY.exe "../$1.EXE"
            mv HOLIDAY.map "../$1.MAP"
        )
    }
    build_win32 HOLIDAY32 win32 main HOLIDAY 'WIN32'
    build_win32 HOLIDAY32X win32 erweitert HOLIDAYX 'EXPANDED;ERWEITERT;WIN32'
    build_win32 HOLIDAY32E win32 english HOLIDAYE 'EXPANDED;ENGLISH;WIN32'
    build_win32 HOLIDAYPLUS plus english HOLIDAYE 'EXPANDED;ENGLISH;WIN32;PLUS'
    cp tools/lan/LANREAD.DPR src/probes/lan/LANSTATECHECK.DPR src/probes/lan/LANDTS.DPR src/probes/ACHIEVECHECK.DPR "$work/HOLIDAYPLUS/"
    (
        cd "$work/HOLIDAYPLUS"
        for name in LANREAD LANSTATECHECK LANDTS ACHIEVECHECK; do
            run_dcc32 -Q -B "-U$units" "-\$H-" "-\$J+" "-\$A-" "-\$Z1" "$name.DPR"
        done
        run_win32 LANSTATECHECK.exe
        run_win32 LANDTS.exe --seeds 2 --steps 200
        run_win32 ACHIEVECHECK.exe
    )
    mv "$work/HOLIDAYPLUS/LANREAD.exe" dist/LANREAD.EXE
    mv "$work"/HOLIDAY*.EXE "$work"/HOLIDAY*.MAP dist/
    exit 0
fi

target=${1:-main}
case "$target" in
    main|english|erweitert|japan) ;;
    *) echo 'Usage: ./build.sh [main|english|erweitert|japan|retail|win32]' >&2; exit 2 ;;
esac
if [ "$#" -gt 1 ]; then
    echo 'Usage: ./build.sh [main|english|erweitert|japan|retail|win32]' >&2
    exit 2
fi

if [ "$target" = japan ]; then
    # Its Delphi units and resource must not stay in src/main, where every other compile would use them.
    trap 'uv run --frozen python tools/prepare_build_inputs.py english' EXIT
fi
uv run --frozen python tools/prepare_build_inputs.py "$target"
uv run --frozen rebrew build delphi src/main/HOLIDAY.DPR --target "$target" \
    --output "bin/$target/HOLIDAY.EXE" --map "bin/$target/HOLIDAY.MAP" --work-dir "build/$target"
uv run --frozen python tools/optimize_executable.py "$target"
