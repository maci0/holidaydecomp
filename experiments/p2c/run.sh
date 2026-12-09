#!/bin/bash
# Translate every committed unit with p2c and try to compile the C it emits.
# Output: build/experiments/p2c/{src,out}/ and report.txt. Never touches src/.
set -euo pipefail

P2C_REPO=https://github.com/FranklinChen/p2c.git
P2C_REV=e310946   # 2.02.1, the fork's final release
UNIT_TIMEOUT=60   # seconds; p2c loops forever on some units

root=$PWD
until [ -f "$root/rebrew-project.toml" ]; do
  [ "$root" = / ] && { echo "run.sh: no rebrew-project.toml above $PWD" >&2; exit 1; }
  root=$(dirname "$root")
done
work=$root/build/experiments/p2c
p2c_src=$work/src
out=$work/out

if [ ! -x "$p2c_src/p2c" ]; then
  rm -rf "$p2c_src"
  git clone -q "$P2C_REPO" "$p2c_src"
  git -C "$p2c_src" checkout -q "$P2C_REV"
  make -C "$p2c_src" -s test >"$work/p2c-build.log" 2>&1
fi

rm -rf "$out" && mkdir -p "$out"
printf 'Language Turbo\nMainType int\nUseGets 0\n' >"$out/p2crc"
cd "$out"

printf '%-10s %-8s %8s %8s %8s  %s\n' unit p2c routines c_defs warnings first_compile_error >"$work/report.txt"
for rel in $(git -C "$root" ls-files "src/main/*.PAS") src/runtime/GRAPHICS.PAS; do
  pas=$root/$rel
  unit=$(basename "$pas" .PAS)
  cp "$pas" "$unit.PAS"
  status=ok
  timeout "$UNIT_TIMEOUT" "$p2c_src/p2c" -a "$unit.PAS" -o "$unit.c" >"$unit.log" 2>&1 || case $? in
    124) status=timeout ;;
    139) status=segv ;;
    *) status=error ;;
  esac
  routines=$(grep -ciE '^\s*(procedure|function|constructor|destructor)\s' "$unit.PAS" || true)
  # column-0 lines ending in ')': p2c's function definition headers
  defs=$(grep -cE '^[A-Za-z_].*\)$' "$unit.c" 2>/dev/null || true)
  warnings=$(grep -c 'Warning' "$unit.c" 2>/dev/null || true)
  if [ -s "$unit.c" ]; then
    cerr=$(gcc -std=gnu17 -fsyntax-only -I"$p2c_src/home" -I. "$unit.c" 2>&1 | grep -m1 'error' | sed 's/^[^:]*:[0-9]*:[0-9]*: //' || true)
  else
    cerr="no C output"
  fi
  printf '%-10s %-8s %8s %8s %8s  %s\n' "$unit" "$status" "$routines" "${defs:-0}" "${warnings:-0}" "${cerr:-none}" >>"$work/report.txt"
done
cat "$work/report.txt"
