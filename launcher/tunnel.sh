#!/bin/sh
# Runs tailcat for the launcher under Wine, which gives Linux programs neither its pipes nor a process handle.
# Usage: tunnel.sh PIPE LOG ARCHIVE PROGRAM ARGUMENT...
# Unpacks PROGRAM from ARCHIVE the first time and makes its folder private. Stops when the launcher closes PIPE, also by
# crashing.
umask 077
chmod 700 "${4%/*}"
pipe=$1 archive=$3 program=$4
exec >"$2" 2>&1 </dev/null
shift 4
rm -f "$pipe"
mkfifo "$pipe" && exec 3<"$pipe" || exit
rm -f "$pipe"
if [ ! -f "$program" ]; then
    # Renamed last, so PROGRAM is never half a file.
    tar -xzf "$archive" -C "${program%/*}" tailcat && chmod 700 "${program%/*}/tailcat" &&
        mv "${program%/*}/tailcat" "$program" && rm -f "$archive"
fi
"$program" "$@" 3<&- &
tailcat=$!
{ read -r _ <&3; kill -9 "$tailcat"; } 2>/dev/null &
wait "$tailcat"
echo '# ended'
kill $! 2>/dev/null
