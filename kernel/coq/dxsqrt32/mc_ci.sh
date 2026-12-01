#!/bin/sh
# mc_ci.sh, version 3: the DX-5 (a) CI step of dxsqrt32, for a Linux job (2026-11-29,
# the assistant). It is planned as a listed entry of FROZEN4.txt, beside modelcheck.c. Version 1 (3077129750f7a9a0...)
# said its pin row hashed modelcheck.c and did not; version 2 does: three lines of FROZEN4.txt, three copies hashed.
# Version 2 (2efc0f8f27b8cd15...) compiled as C11; version 3 compiles as C99, with -std=c99 -pedantic-errors.
# Usage: sh mc_ci.sh [DIR]. DIR (default: this script's folder) holds FROZEN4.txt, dxsqrt32_core.h,
# DXSQRT32_Kernel.v, modelcheck.c and DXSQRT32_ModelCheck.v. FROZEN4.txt names files from the tree's root, so the three
# lines this step reads are "<sha256>  dxsqrt32/dxsqrt32_core.h", "<sha256>  dxsqrt32/DXSQRT32_Kernel.v" and
# "<sha256>  dxsqrt32/modelcheck.c", and it takes them to name the files of those names in DIR. Needs awk, cmp, cp,
# cut, head, mktemp, sha256sum, tr, wc and a C compiler compatible with GCC or Clang (CC, default cc).
# Writes only in a fresh folder from mktemp -d,
# which it removes.
# Rows, in order, one line each; the last line is the verdict, one of "DX MC CI HELD" or "DX MC CI REFUSED".
#   pin      reads the three sha256 from FROZEN4.txt (exactly one line each), copies the header, the kernel and
#            modelcheck.c into the work folder, hashes the copies, and stops on any difference. A row of its own:
#            nothing is compiled before it holds.
#   compile  the copied modelcheck.c over the copied header: -std=c99 -pedantic-errors -O2 -Wall -Wextra -Werror
#            and the two sha256 the pin row computed (-DDX_HEADER_SHA256, -DDX_KERNEL_SHA256), which modelcheck.c
#            prints into the comment of the file it writes.
#   print    runs it; it writes the case file.
#   compare  that file against DIR/DXSQRT32_ModelCheck.v, byte for byte.
# Exit 0 held; 2 usage, a missing tool or file; 3 the pin row; 4 the compile row; 5 the print row; 6 the compare row.
# What it shows: the header bytes FROZEN4.txt names, compiled as C by this job's compiler, print the stored case file
# byte for byte, and that file names the header and the kernel by the sha256 FROZEN4.txt gives. Not: Coq's check of
# the cases (the gate compiles DXSQRT32_ModelCheck.v against the kernel); anything about HLSL, DXC or a device.
set -u
say() { printf '%s\n' "$*"; }
stop() { rc=$1; shift; say "$*"; exit "$rc"; }
[ $# -le 1 ] || stop 2 "DX MC CI REFUSED (usage): sh mc_ci.sh [DIR]"
DIR=${1:-$(dirname "$0")}
CC=${CC:-cc}
for t in awk cmp cp cut head mktemp sha256sum tr wc "$CC"; do
  command -v "$t" > /dev/null 2>&1 || stop 2 "DX MC CI REFUSED (setup): no $t"
done
for f in FROZEN4.txt dxsqrt32_core.h DXSQRT32_Kernel.v modelcheck.c DXSQRT32_ModelCheck.v; do
  [ -f "$DIR/$f" ] || stop 2 "DX MC CI REFUSED (setup): no $DIR/$f"
done
T=$(mktemp -d) || stop 2 "DX MC CI REFUSED (setup): mktemp -d failed"
trap 'rm -rf "$T"' EXIT
trap 'exit 1' INT TERM

# pin
pinned() {  # pinned PATH: the sha256 on FROZEN4.txt's one line "<sha256>  PATH"; nothing unless exactly one line
  awk -v p="$1" 'length($0) == 66 + length(p) && substr($0, 65) == "  " p { n++; s = substr($0, 1, 64) }
                 END { if (n == 1) print s }' "$DIR/FROZEN4.txt"
}
ishex() { case "$1" in ''|*[!0-9a-f]*) return 1;; esac; [ ${#1} -eq 64 ]; }
WH=$(pinned dxsqrt32/dxsqrt32_core.h); WK=$(pinned dxsqrt32/DXSQRT32_Kernel.v); WM=$(pinned dxsqrt32/modelcheck.c)
cp "$DIR/dxsqrt32_core.h" "$DIR/DXSQRT32_Kernel.v" "$DIR/modelcheck.c" \
  "$T/" || stop 2 "DX MC CI REFUSED (setup): the copy failed"
H=$(sha256sum < "$T/dxsqrt32_core.h" | cut -c1-64); K=$(sha256sum < "$T/DXSQRT32_Kernel.v" | cut -c1-64)
M=$(sha256sum < "$T/modelcheck.c" | cut -c1-64)
ph=same; { [ "$H" = "$WH" ] && ishex "$WH"; } || ph=DIFFERENT
pk=same; { [ "$K" = "$WK" ] && ishex "$WK"; } || pk=DIFFERENT
pm=same; { [ "$M" = "$WM" ] && ishex "$WM"; } || pm=DIFFERENT
say "pin: dxsqrt32/dxsqrt32_core.h bytes $H, FROZEN4.txt ${WH:-(no single line)}: $ph; dxsqrt32/DXSQRT32_Kernel.v \
bytes $K, FROZEN4.txt ${WK:-(no single line)}: $pk; dxsqrt32/modelcheck.c bytes $M, FROZEN4.txt \
${WM:-(no single line)}: $pm"
[ "$ph" = same ] && [ "$pk" = same ] && [ "$pm" = same ] || stop 3 "DX MC CI REFUSED by the pin row: the bytes to \
compile are not the bytes FROZEN4.txt names; nothing was compiled"

# compile
V=$("$CC" --version 2> /dev/null | head -n 1)
(cd "$T" && "$CC" -std=c99 -pedantic-errors -O2 -Wall -Wextra -Werror \
  -DDX_HEADER_SHA256="\"$H\"" -DDX_KERNEL_SHA256="\"$K\"" -o modelcheck modelcheck.c) > "$T/cc.txt" 2>&1; r=$?
say "compile: $CC ($V), -std=c99 -pedantic-errors -O2 -Wall -Wextra -Werror and the two sha256: exit $r"
[ "$r" -eq 0 ] || { head -n 5 "$T/cc.txt"; stop 4 "DX MC CI REFUSED by the compile row"; }

# print
(cd "$T" && ./modelcheck out.v) > "$T/run.txt" 2>&1; r=$?
O=$(sha256sum < "$T/out.v" 2> /dev/null | cut -c1-64); N=$(wc -c < "$T/out.v" 2> /dev/null | tr -d ' ')
say "print: modelcheck exit $r; the case file ${O:-(none)}, ${N:-0} bytes"
[ "$r" -eq 0 ] && [ -n "$O" ] || { head -n 5 "$T/run.txt"; stop 5 "DX MC CI REFUSED by the print row"; }

# compare
S=$(sha256sum < "$DIR/DXSQRT32_ModelCheck.v" | cut -c1-64)
if cmp -s "$T/out.v" "$DIR/DXSQRT32_ModelCheck.v"; then
  say "compare: the stored DXSQRT32_ModelCheck.v $S: the same bytes"
else
  say "compare: the stored DXSQRT32_ModelCheck.v $S: DIFFERENT"
  stop 6 "DX MC CI REFUSED by the compare row: the printed case file is not the stored one"
fi
say "DX MC CI HELD: the header, the kernel and modelcheck.c are FROZEN4.txt's, and $CC printed the stored \
DXSQRT32_ModelCheck.v byte for byte"
exit 0
