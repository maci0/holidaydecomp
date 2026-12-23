#!/bin/sh
# Build dist/HolidayIsland.flatpak from dist/ on the current Wine Flatpak. Needs flatpak-builder and Flathub.
set -eu
cd "$(dirname "$0")/.."
work=$PWD/build/flatpak
mkdir -p "$work"
flatpak-builder --user --force-clean --disable-rofiles-fuse --install-deps-from=flathub --state-dir="$work/state" \
    --repo="$work/repo" "$work/app" flatpak/io.github.maci0.HolidayIsland.yml
flatpak build-bundle --runtime-repo=https://dl.flathub.org/repo/flathub.flatpakrepo "$work/repo" \
    dist/HolidayIsland.flatpak io.github.maci0.HolidayIsland stable
ls -l dist/HolidayIsland.flatpak
