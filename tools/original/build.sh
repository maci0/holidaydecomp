#!/bin/sh
set -eu
cd "$(dirname "$0")"

target=${1:-main}
case "$target" in
    main|english|erweitert|japan) ;;
    *) echo 'Usage: ./build.sh [main|english|erweitert|japan]' >&2; exit 2 ;;
esac

if [ "$target" = japan ]; then
    # Its Delphi units and resource must not stay in src/main, where every other compile would use them.
    trap 'uv run --frozen python tools/prepare_build_inputs.py english' EXIT
fi
uv run --frozen python tools/prepare_build_inputs.py "$target"
uv run --frozen rebrew build delphi src/main/HOLIDAY.DPR --target "$target" \
    --output "bin/$target/HOLIDAY.EXE" --map "bin/$target/HOLIDAY.MAP" --work-dir "build/$target"
uv run --frozen python tools/optimize_executable.py "$target"
