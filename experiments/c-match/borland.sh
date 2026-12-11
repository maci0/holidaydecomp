#!/bin/sh
# Compile borland.c with Borland C++ 3.1, apply delphify.py, compare with Delphi.
set -eu
here=$(cd "$(dirname "$0")" && pwd)
root=$here
until [ -f "$root/rebrew-project.toml" ]; do root=$(dirname "$root"); done
out=$root/build/experiments/c-match
IMAGE=${BORLAND_IMAGE:-fx8-d2-fixed/borland:3.1-decompme-win16}
mkdir -p "$out"
cp "$here/borland.c" "$out/"
rm -f "$out/borland.OBJ"
docker run --rm -v "$out":/work -w /work "$IMAGE" borland.c -ml -2 -O -r- >/dev/null
[ -f "$out/borland.OBJ" ] || { cat "$out/bccout.txt" >&2; exit 1; }
cd "$root"
printf 'raw:       '; uv run --frozen python experiments/c-match/compare.py "$out/borland.OBJ" | tail -1
uv run --frozen python experiments/c-match/delphify.py "$out/borland.OBJ" "$out/borland-delphi.obj"
printf 'delphify:  '; uv run --frozen python experiments/c-match/compare.py "$out/borland-delphi.obj" | tail -1
