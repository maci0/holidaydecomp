#!/bin/sh
set -eu
cd "$(dirname "$0")"
./build.sh
uv run --frozen pytest
uv run --frozen rebrew binary ne-compare dist/HOLIDAY.EXE --window 16
