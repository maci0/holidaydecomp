#!/bin/sh
# Install a playable game from Linux with dist/INSTALL.EXE. It accepts any mix of original CDs, their ISO images and the
# free assets.
set -eu

usage() {
    cat >&2 <<'TEXT'
Usage: launcher/install.sh TARGET SOURCE [SOURCE...] [--TYPE=original|free ...]

TARGET   a new folder for the game
SOURCE   an ISO image, a CD's folder, an installed copy, or the free assets
         (a holiday-free-data checkout or a folder prepared from it)
--TYPE   graphics, movies, sound, music, speech, rules or all
         Original files are the default when a SOURCE has them.
TEXT
    exit 2
}

programs=$(CDPATH='' cd -- "$(dirname -- "$0")/../dist" && pwd) || { echo 'Run make win32, make multiplayer and make launcher first.' >&2; exit 1; }
for name in INSTALL.EXE HOLIDAY32HD.EXE HOLIDAY32MP.EXE WAVEMIX.DLL; do
    [ -f "$programs/$name" ] || { echo "dist/$name is missing. Run make win32, make multiplayer and make launcher first." >&2; exit 1; }
done
export WINEDEBUG="${WINEDEBUG:--all}"
stage=
trap '[ -z "$stage" ] || rm -rf -- "$stage"' EXIT
target=
sources=0
count=$#
while [ "$count" -gt 0 ]; do
    argument=$1
    shift
    count=$((count - 1))
    case "$argument" in
        --*=*) set -- "$@" "/${argument#--}" ;;
        -*) usage ;;
        *)
            if [ -z "$target" ]; then
                target=$(winepath -w "$(realpath -m -- "$argument")")
                continue
            fi
            [ -e "$argument" ] || { echo "Not found: $argument" >&2; exit 1; }
            path=$(realpath -- "$argument")
            if [ -d "$path/pack" ] && [ -f "$path/install.sh" ]; then
                echo "Preparing the free assets from $path"
                stage=$(mktemp -d "${TMPDIR:-/var/tmp}/holiday-free.XXXXXX")
                "$path/install.sh" hd32 "$programs/HOLIDAY32HD.EXE" "$stage/free" >/dev/null
                path=$stage/free
            fi
            set -- "$@" "/from=$(winepath -w "$path")"
            sources=$((sources + 1))
            ;;
    esac
done
[ "$sources" -gt 0 ] || usage
wine "$programs/INSTALL.EXE" "$target" "/programs=$(winepath -w "$programs")" "$@"
