#!/bin/sh
# Run inside the Borland C++ 3.1 image: bcc-asm.sh SOURCE.c FLAGS...
# Compiles with -S and copies SRC.ASM and the compiler's output back to /work as <stem>.asm and <stem>.log.
set -eu
. /usr/local/lib/rebrew/wrapper-common.sh
src=$1; shift
sandbox=$(mktemp -d /tmp/bccasm.XXXXXX)
cp -r /opt/bcc3.1dm/. "$sandbox"/
cp "/work/$src" "$sandbox/SRC.C"
rebrew_dosbox_run "$sandbox" "set INCLUDE=C:\\INCLUDE
C:\\BIN\\BCC.EXE -S $* SRC.C > C:\\bccout.txt"
cp "$sandbox/BCCOUT.TXT" "/work/${src%.c}.log" 2>/dev/null || true
cp "$sandbox/SRC.ASM" "/work/${src%.c}.asm"
