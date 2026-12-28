#!/bin/sh
# Install a playable game from Linux with dist/INSTALL.EXE. It accepts any mix of original CDs, their ISO images and the
# free assets.
set -eu

usage() {
    cat >&2 <<'TEXT'
Usage: launcher/install.sh TARGET SOURCE [SOURCE...] [--edition=NAME] [--TYPE=original|free ...]

TARGET   a new folder for the game
SOURCE   an ISO image, a CD's folder, an installed copy, or the free assets
         (a holiday-free-data checkout or a folder prepared from it)
--edition
         the CD to use of several: german (1996), expanded (German, 1997),
         english, or all for both languages (default)
--TYPE   graphics, movies, sound, music, speech, rules or all
         Original files are the default when a SOURCE has them.
TEXT
    exit 2
}

for tool in wine winepath realpath mktemp; do
    command -v "$tool" >/dev/null 2>&1 || { echo "Missing required command: $tool" >&2; exit 1; }
done
programs=$(CDPATH='' cd -- "$(dirname -- "$0")/../dist" && pwd) || { echo 'Run make win32 and make launcher first.' >&2; exit 1; }
for name in INSTALL.EXE HOLIDAYPLUS.EXE HOLIDAY32E.EXE HOLIDAY32X.EXE HOLIDAY32.EXE WAVEMIX.DLL; do
    [ -f "$programs/$name" ] || { echo "dist/$name is missing. Run make win32 and make launcher first." >&2; exit 1; }
done
export WINEDEBUG="${WINEDEBUG:--all}"
stage=
cleanup() { [ -z "$stage" ] || rm -rf -- "$stage"; }
trap cleanup EXIT
trap 'cleanup; exit 130' INT
trap 'cleanup; exit 143' TERM
target=
sources=0
count=$#
while [ "$count" -gt 0 ]; do
    argument=$1
    shift
    count=$((count - 1))
    case "$argument" in
        --edition=*|--graphics=*|--movies=*|--sound=*|--music=*|--speech=*|--rules=*|--all=*)
            set -- "$@" "/${argument#--}"
            ;;
        -*) usage ;;
        *)
            [ -n "$argument" ] || usage
            if [ -z "$target" ]; then
                abs=$(realpath -m -- "$argument")
                target=$(winepath -w "$abs")
                [ -n "$target" ] || { echo "Invalid target path: $argument" >&2; exit 1; }
                continue
            fi
            [ -e "$argument" ] || { echo "Not found: $argument" >&2; exit 1; }
            path=$(realpath -- "$argument")
            if [ -d "$path/pack" ] && [ -x "$path/install.sh" ]; then
                echo "Preparing the free assets from $path"
                if [ -z "$stage" ]; then
                    stage=$(mktemp -d "${TMPDIR:-/var/tmp}/holiday-free.XXXXXX")
                fi
                "$path/install.sh" plus "$programs/HOLIDAYPLUS.EXE" "$stage/free-$sources" >/dev/null
                path=$stage/free-$sources
            fi
            win_path=$(winepath -w "$path")
            [ -n "$win_path" ] || { echo "Cannot convert path for Wine: $path" >&2; exit 1; }
            set -- "$@" "/from=$win_path"
            sources=$((sources + 1))
            ;;
    esac
done
[ "$sources" -gt 0 ] || usage
win_programs=$(winepath -w "$programs")
[ -n "$win_programs" ] || { echo "Cannot convert programs path for Wine: $programs" >&2; exit 1; }
wine "$programs/INSTALL.EXE" "$target" "/programs=$win_programs" "$@"
