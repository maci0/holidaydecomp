#!/bin/sh
set -eu
cd "$(dirname "$0")"
target=${1:-main}
case "$target" in
    main|english) ;;
    *) echo 'Usage: ./build.sh [main|english] [--free-data]' >&2; exit 2 ;;
esac
if [ "$#" -gt 2 ] || { [ "$#" -eq 2 ] && [ "$2" != --free-data ]; }; then
    echo 'Usage: ./build.sh [main|english] [--free-data]' >&2
    exit 2
fi

uv run --frozen python tools/prepare_build_inputs.py "$target"
if [ "${2:-}" = --free-data ]; then
    output="dist/free-data/$target/HOLIDAY"
    exec uv run --frozen rebrew build delphi src/main/HOLIDAY.DPR --target "$target" \
        --dcc-args=-DFREE_DATA --output "$output.EXE" --map "$output.MAP" --work-dir "build/$target"
fi

uv run --frozen rebrew build delphi src/main/HOLIDAY.DPR --target "$target" \
    --output "bin/$target/HOLIDAY.EXE" --map "bin/$target/HOLIDAY.MAP" --work-dir "build/$target"
exec uv run --frozen python tools/optimize_executable.py "$target"
