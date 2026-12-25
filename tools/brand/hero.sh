#!/bin/sh
# Render and print the poster island: tools/brand/hero.sh OUT [WIDTH]. Needs Blender 5 and uv.
# Masks are three times WIDTH (3200), so the full size takes about 4 GB of memory and two minutes on four threads.
set -eu
here=$(dirname "$(realpath "$0")")
out=$1
width=${2:-3200}
mkdir -p "$out/masks"
env -u PYTHONHOME -u PYTHONPATH PATH=/usr/bin:/bin blender -b --factory-startup --python-exit-code 1 -P "$here/scene.py" -- "$out/masks" $((width * 3))
uv run --no-project --python 3.13 --with numpy==2.5.5 --with pillow==13.0.0 --with scipy "$here/press.py" "$out/masks" "$out" "$width"
