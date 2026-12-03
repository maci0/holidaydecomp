#!/bin/sh
set -eu
cd "$(dirname "$0")"
uv run --frozen python tools/prepare_build_inputs.py
uv run --frozen rebrew build delphi src/main/HOLIDAY.DPR \
    --output bin/main/HOLIDAY.EXE --dcc-args='-$S-'
exec uv run --frozen python tools/optimize_executable.py
