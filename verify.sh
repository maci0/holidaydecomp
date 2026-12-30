#!/bin/sh
set -eu
cd "$(dirname "$0")"
./build.sh retail
make holiuvbe
cmp original/game/holiuvbe.exe bin/holiuvbe/HOLIUVBE.EXE
make check
