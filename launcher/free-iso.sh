#!/bin/sh
# Build dist/holiday-free.iso, the free assets as the launcher downloads them. Needs dist/HOLIDAYPLUS.EXE, xorriso, and
# what the sibling holiday-free-data checkout's install.sh needs.
set -eu
cd "$(dirname "$0")/.."
free=${FREE_DATA:-../holiday-free-data}
mkdir -p build dist
work=$(mktemp -d "$PWD/build/free-iso.XXXXXX")
trap 'rm -rf -- "$work"' EXIT
"$free/install.sh" plus dist/HOLIDAYPLUS.EXE "$work/free" >/dev/null
rm "$work/free/HOLIDAYPLUS.EXE" "$work/free/WAVEMIX.DLL" "$work/free/setup.dat"
cp "$free/LICENSE" "$work/free/LICENSE.TXT"
xorrisofs -quiet -iso-level 2 -V HOLIDAY_FREE -o "$work/free.iso" "$work/free"
mv "$work/free.iso" dist/holiday-free.iso
ls -l dist/holiday-free.iso
