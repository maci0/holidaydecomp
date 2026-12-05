#!/bin/sh
set -eu
cd "$(dirname "$0")"
./build.sh
uv run --frozen python -m unittest discover -s tools -p 'test_*.py'
# Report differing bytes. Comparison errors fail.
uv run --frozen rebrew binary ne-compare dist/HOLIDAY.EXE --window 16 || [ "$?" -eq 1 ]
