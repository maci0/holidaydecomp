#!/bin/sh
# Compile funcs.c with each flag set in Open Watcom 2.0 (16-bit) and compare.
set -eu
here=$(cd "$(dirname "$0")" && pwd)
root=$here
until [ -f "$root/rebrew-project.toml" ]; do root=$(dirname "$root"); done
out=$root/build/experiments/c-match
mkdir -p "$out"
cp "$here/funcs.c" "$out/"
IMAGE=${WATCOM_IMAGE:-fx9-v1196/watcom:2.0-win16}
i=0
while IFS= read -r flags; do
    [ -n "$flags" ] || continue
    i=$((i + 1))
    docker run --rm --entrypoint wcc -v "$out":/w -w /w "$IMAGE" -q -ml -s $flags -fo=/w/f$i.obj funcs.c >/dev/null
    printf '%-40s ' "$flags"
    (cd "$root" && uv run --frozen python experiments/c-match/compare.py "$out/f$i.obj" | tail -1)
done < "$here/flags.txt"
