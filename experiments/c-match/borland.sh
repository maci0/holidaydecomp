#!/bin/sh
# Compile borland.c, batch2.c and batch3.c with Borland C++ 3.1, apply delphify.py, compare with Delphi.
set -eu
here=$(cd "$(dirname "$0")" && pwd)
root=$here
until [ -f "$root/rebrew-project.toml" ]; do root=$(dirname "$root"); done
out=$root/build/experiments/c-match
IMAGE=${BORLAND_IMAGE:-fx8-d2-fixed/borland:3.1-decompme-win16}
mkdir -p "$out"
for unit in borland batch2 batch3; do
    cp "$here/$unit.c" "$out/"
    rm -f "$out/$unit.OBJ"
    docker run --rm -v "$out":/work -w /work "$IMAGE" "$unit.c" -ml -2 -O -r- >/dev/null
    [ -f "$out/$unit.OBJ" ] || { cat "$out/bccout.txt" >&2; exit 1; }
    (cd "$root"
     printf '%s raw:      ' "$unit"; uv run --frozen python experiments/c-match/compare.py "$out/$unit.OBJ" | tail -1
     uv run --frozen python tools/cbuild/delphify.py "$out/$unit.OBJ" "$out/$unit-delphi.obj"
     printf '%s delphify: ' "$unit"; uv run --frozen python experiments/c-match/compare.py "$out/$unit-delphi.obj" | tail -1)
done
