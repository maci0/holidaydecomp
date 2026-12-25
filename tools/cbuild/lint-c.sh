#!/bin/sh
# Style and lint gate for src/c; exit 1 on any finding.
#   clang-format: src/c/.clang-format
#   cppcheck: findings the byte match needs are listed with reasons in src/c/cppcheck.supp
#   gcc: compiles every unit as plain C (platform.h's non-Borland branch) in the German, SPLICE,
#        ENGLISH and HD configurations; integer/pointer size casts are the 16-bit far-pointer model, not findings
set -eu
root=$(pwd)
while [ ! -f "$root/rebrew-project.toml" ]; do
    [ "$root" = / ] && { echo "rebrew-project.toml not found above $(pwd)" >&2; exit 1; }
    root=$(dirname "$root")
done
c="$root/src/c"
units=$(find "$c/game" "$c/render" "$c/ui" -name '*.c' | sort)
headers=$(find "$c" -name '*.h' | sort)
status=0
# shellcheck disable=SC2086 # word splitting of the file lists is intended; paths have no spaces
clang-format --dry-run -Werror --style="file:$c/.clang-format" $units $headers || status=1
# shellcheck disable=SC2086
cppcheck -q -j 4 --std=c89 --language=c -I "$c" -I "$c/include" --enable=warning,style,portability \
    --suppressions-list="$c/cppcheck.supp" --error-exitcode=1 $units || status=1
for define in "" SPLICE ENGLISH "ENGLISH -DSPLICE" "ENGLISH -DHD -DSPLICE"; do
    # shellcheck disable=SC2086
    printf '%s\n' $units | xargs -n 1 -P 4 gcc -fsyntax-only -std=c99 -Wall -Wextra -Wdeclaration-after-statement -Werror \
        -Wno-unused-parameter -Wno-unknown-pragmas -Wno-int-to-pointer-cast -Wno-pointer-to-int-cast \
        ${define:+-D$define} -I "$c" -I "$c/include" || status=1
done
exit $status
