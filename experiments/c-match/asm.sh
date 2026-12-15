#!/bin/sh
# Borland C++ 3.1 -S, asmopt.py, Open Watcom wasm, delphify.py, compare with Delphi.
set -eu
here=$(cd "$(dirname "$0")" && pwd)
root=$here
until [ -f "$root/rebrew-project.toml" ]; do root=$(dirname "$root"); done
out=$root/build/experiments/c-match
BORLAND=${BORLAND_IMAGE:-fx8-d2-fixed/borland:3.1-decompme-win16}
WATCOM=${WATCOM_IMAGE:-fx9-v1196/watcom:2.0-win16}
mkdir -p "$out"
for unit in borland batch2 batch3 batch4 batch5; do
    cp "$here/$unit.c" "$out/"
    rm -f "$out/$unit.asm"
    docker run --rm --entrypoint sh -v "$out":/work -v "$root/tools/cbuild/bcc-asm.sh":/bcc-asm.sh -w /work "$BORLAND" \
        /bcc-asm.sh "$unit.c" -ml -2 -O -r- >/dev/null
    [ -f "$out/$unit.asm" ] || { cat "$out/bccout.txt" >&2; exit 1; }
    (cd "$root" && uv run --frozen python tools/cbuild/asmopt.py "$out/$unit.asm" "$out/$unit-opt.asm" "$out/$unit.c")
    docker run --rm --entrypoint wasm -v "$out":/w -w /w "$WATCOM" -q -fo="/w/$unit-opt.obj" "$unit-opt.asm"
    (cd "$root"
     uv run --frozen python tools/cbuild/delphify.py "$out/$unit-opt.obj" "$out/$unit-final.obj"
     printf '%s asm pipeline: ' "$unit"; uv run --frozen python experiments/c-match/compare.py "$out/$unit-final.obj" | tail -1)
done
