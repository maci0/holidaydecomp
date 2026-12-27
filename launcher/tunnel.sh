#!/bin/sh
# Runs tailcat for the launcher under Wine, which gives Linux programs neither its pipes nor a process handle.
# Usage: tunnel.sh PIPE LOG ARCHIVE PROGRAM ARGUMENT...
# Unpacks PROGRAM from ARCHIVE the first time and makes its folder private. Stops when the launcher closes PIPE, also by
# crashing.
umask 077
pipe=$1 log=$2 archive=$3 program=$4
dir=$(dirname -- "$program")
exec >"$log" 2>&1 </dev/null
chmod 700 "$dir" 2>/dev/null || true
shift 4
rm -f "$pipe" "$pipe.timeout"
mkfifo "$pipe" || { echo '# ended'; exit 1; }
# Abort cleanly if the launcher cancels or dies before opening the writer end.
( sleep 15; : >"$pipe.timeout"; : >"$pipe" ) 2>/dev/null &
guard=$!
command exec 3<"$pipe" || { kill "$guard" 2>/dev/null; rm -f "$pipe" "$pipe.timeout"; echo '# ended'; exit 1; }
kill "$guard" 2>/dev/null || true
wait "$guard" 2>/dev/null || true
rm -f "$pipe"
if [ -f "$pipe.timeout" ]; then
    rm -f "$pipe.timeout"
    echo '# ended'
    exit 1
fi
if [ ! -f "$program" ]; then
    # Renamed last, so PROGRAM is never half a file.
    if ! ( tar -xzf "$archive" -C "$dir" tailcat && (chmod 700 "$dir/tailcat" 2>/dev/null || true) &&
           mv "$dir/tailcat" "$program" && rm -f "$archive" ); then
        rm -f "$dir/tailcat" "$archive"
        echo '# ended'
        exit 1
    fi
fi
"$program" "$@" 3<&- &
tailcat=$!
{ read -r _ <&3; kill "$tailcat" 2>/dev/null; sleep 0.5; if kill -0 "$tailcat" 2>/dev/null; then kill -9 "$tailcat" 2>/dev/null; fi; } 2>/dev/null &
watcher=$!
wait "$tailcat"
kill "$watcher" 2>/dev/null || true
wait "$watcher" 2>/dev/null || true
echo '# ended'
