#!/bin/sh
set -eu
cd "$(dirname "$0")"
if [ "${1:-}" = hd ] && [ "$#" -eq 1 ]; then
    ./build.sh main
    cmp original/holiday.exe dist/HOLIDAY.EXE
    ./build.sh english
    cmp original/holiday_en.exe dist/HOLIDAYE.EXE
    echo 'Both retail executables match. Building Holiday HD.'
    uv run --frozen python tools/prepare_build_inputs.py english --free-data
    exec uv run --frozen rebrew build delphi src/main/HOLIDAY.DPR --target english \
        --dcc-args='-DENGLISH;FREE_DATA;HD' --output dist/HOLIDAYHD.EXE \
        --map dist/HOLIDAYHD.MAP --work-dir build/hd
fi

target=${1:-main}
case "$target" in
    main|english) ;;
    *) echo 'Usage: ./build.sh hd | ./build.sh [main|english] [--free-data]' >&2; exit 2 ;;
esac
if [ "$#" -gt 2 ] || { [ "$#" -eq 2 ] && [ "$2" != --free-data ]; }; then
    echo 'Usage: ./build.sh hd | ./build.sh [main|english] [--free-data]' >&2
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
