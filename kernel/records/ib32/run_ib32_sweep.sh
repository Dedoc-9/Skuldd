#!/bin/sh
# SPDX-License-Identifier: AGPL-3.0-only
# run_ib32_sweep.sh: builds and runs ib32_sweep.c, the all-bits sweep of the integer-bit caller ib32_caller.c of
# floor32 and ceil32 (ruling IB-1 (a), Skuldd's Push B). Written 2026-11-28 by an agent of the assistant, in the form
# of kernel/records/bits32/run_bits32_sweep.sh. Frozen by sha256 in IB32-SWEEP-FROZEN.txt beside it. Tools: sh,
# sha256sum, sed, awk, cmp, grep, wc, cut, sort, tr, date, clang.
#
#   run_ib32_sweep.sh RUN OUT_DIR TREE_ROOT
#     RUN        a new run name (letters, digits, '-' and '_'): refused, with nothing written, if
#                OUT_DIR/ib32-sweep-RUN-console.txt or OUT_DIR/bin-RUN exists
#     OUT_DIR    the folder the console and the build folder bin-RUN are written to
#     TREE_ROOT  the tree's top folder, holding kernel/coq/fclink/sweep_fc2.c (the frozen file holding the C text
#                under test), kernel/records/bits32/bits32_sweep.c (the A4 record, source of the copied blocks) and
#                kernel/coq/bits32/BITS32_Statement.v (the frozen statement whose SPEC32 the copied spec32 transcribes)
#   IB32_JOBS=k in the environment (1 to 6, default 6): the most builds run at once
#   IB32_SWEEP_DRY=1 in the environment: stop after the file and text checks, nothing built; IB32_SWEEP_DRY=2: stop
#                after the builds and the assembly rows, nothing run (to test those steps)
#   run_ib32_sweep.sh --scan-asm FILE: print the caller's assembly rows for FILE (to test the scan on a planted file)
#
# Order: the files against IB32-SWEEP-FROZEN.txt (four names beside this script, three under TREE_ROOT, each set
# exactly as listed); the copied blocks of ib32_sweep.c against bits32_sweep.c by text; the four COQ TEXT lines of
# sweep_fc2.c copied into fc_text.h, checked to be its lines 40-43 and the A4 record's copy of them (bits32_sweep.c
# lines 72-75), and the two record files checked to type no callee of their own; the compiler's version; seven
# builds k = 0 to 6, each of ib32_caller.c (IB32_PLANT k, 0 for k = 6) and of ib32_sweep.c (PLANT k), each compiled
# with clang -std=c99 -O2 -ffp-contract=off to assembly, the assembly assembled, the two objects linked; every
# file's sha256; the caller's assembly rows on build 0 (no conversion instruction, no single-precision instruction,
# no x87 load or store, no FMA; no xmm register named in the bodies of ib32_widen32 and ib32_narrow64), build 6's
# caller assembly equal to build 0's, and the scan's canary (a copy of build 0's caller assembly with one cvtss2sd
# line put into ib32_widen32 must fail the rows); the sweep's assembly row on build 0 (no x87, no FMA); the seven
# builds run, at most IB32_JOBS at once. Every row must be as fixed; nothing stops at a failing build, so every
# build's rows are in the console. Last line: IB32 SWEEP HELD (ib32_sweep.c <sha16>, ib32_caller.c <sha16>) or
# IB32 SWEEP FAILED: <the first reason>. Standard output is that line alone; the console holds every row.
# Compiles run inside bin-RUN on copies with plain names; the console names no absolute path.

FL='-std=c99 -O2 -ffp-contract=off'

scan_caller() {
  printf 'caller asm counts (%s):' "$(basename "$1")"
  for i in addsd subsd mulsd ucomisd cmpltsd andpd andnpd orpd movq; do
    printf ' %s=%s' "$i" "$(grep -c -i -E "^[[:space:]]+v?$i[[:space:]]" "$1")"
  done
  printf '\n'
  ncvt=$(grep -c -i -E '^[[:space:]]+v?cvt' "$1")
  nss=$(grep -c -i -E '^[[:space:]]+v?[a-z]*ss[[:space:]]' "$1")
  nx87=$(grep -c -i -E '^[[:space:]]+(fld|fst|fild|fist)' "$1")
  nfma=$(grep -c -i -E '^[[:space:]]+(vfmadd|vfmsub|vfnmadd|vfnmsub)' "$1")
  rc=0
  for fn in ib32_widen32 ib32_narrow64; do
    body=$(awk -v l="$fn:" '$1 == l { f = 1; next } f && $1 == ".def" { exit } f' "$1" | grep -c .)
    xmm=$(awk -v l="$fn:" '$1 == l { f = 1; next } f && $1 == ".def" { exit } f' "$1" | grep -c -i 'xmm')
    printf 'caller asm: %s body %s lines, naming an xmm register %s\n' "$fn" "$body" "$xmm"
    [ "$body" -gt 0 ] && [ "$xmm" = 0 ] || rc=1
  done
  printf 'caller asm: conversion instructions %s, single-precision instructions %s, x87 %s, FMA %s\n' \
    "$ncvt" "$nss" "$nx87" "$nfma"
  [ "$ncvt" = 0 ] && [ "$nss" = 0 ] && [ "$nx87" = 0 ] && [ "$nfma" = 0 ] || rc=1
  if [ $rc = 0 ]; then echo "caller asm rows: hold"; else echo "caller asm rows: FAIL"; fi
  return $rc
}

scan_sweep() {
  printf 'sweep asm counts (%s):' "$(basename "$1")"
  for i in cvtss2sd cvtsd2ss cvtsi2ss addsd subsd mulsd; do
    printf ' %s=%s' "$i" "$(grep -c -i -E "^[[:space:]]+v?$i[[:space:]]" "$1")"
  done
  printf '\n'
  bad=$(grep -c -i -E '^[[:space:]]+(fld|fst|fild|fist|vfmadd|vfmsub|vfnmadd|vfnmsub)' "$1")
  if [ "$bad" = 0 ]; then echo "sweep asm row, x87 and FMA lines 0: holds"; return 0; fi
  echo "sweep asm row, x87 and FMA lines 0: FAILS ($bad lines)"; return 1
}

if [ "${1:-}" = "--scan-asm" ]; then
  [ -f "${2:-}" ] || { echo "usage: run_ib32_sweep.sh --scan-asm FILE"; exit 2; }
  scan_caller "$2"; exit $?
fi

RUN="${1:-}"; OUT="${2:-}"; TREE="${3:-}"; JOBS="${IB32_JOBS:-6}"
case "$RUN" in
  ''|*[!A-Za-z0-9_-]*) echo "usage: run_ib32_sweep.sh RUN OUT_DIR TREE_ROOT"; exit 2;;
esac
case "$JOBS" in
  1|2|3|4|5|6) ;;
  *) echo "run_ib32_sweep.sh: IB32_JOBS is 1 to 6"; exit 2;;
esac
[ -d "$OUT" ] && [ -d "$TREE" ] || { echo "run_ib32_sweep.sh: OUT_DIR or TREE_ROOT is not a folder"; exit 2; }
D=$(cd "$(dirname "$0")" && pwd); TREE=$(cd "$TREE" && pwd); OUT=$(cd "$OUT" && pwd)
C="$OUT/ib32-sweep-$RUN-console.txt"; B="$OUT/bin-$RUN"
if [ -e "$C" ] || [ -e "$B" ]; then
  echo "run_ib32_sweep.sh: refused: run $RUN has a console or a bin folder"; exit 2
fi
mkdir "$B" || exit 2
END='/* ---- end verbatim ---- */'
A4="$TREE/kernel/records/bits32/bits32_sweep.c"; FC="$TREE/kernel/coq/fclink/sweep_fc2.c"

cpy() { awk -v s="$2" -v e="$END" '$0 == s { f = 1; next } f && $0 == e { exit } f' "$1"; }

check_frozen() {
  F="$D/IB32-SWEEP-FROZEN.txt"
  [ -f "$F" ] || { echo "no IB32-SWEEP-FROZEN.txt"; return 1; }
  grep -v '^#' "$F" | grep -v '^$' | grep -v '/' > "$B/frozen-local.txt"
  grep -v '^#' "$F" | grep -v '^$' | grep '/' > "$B/frozen-tree.txt"
  nl=$(awk '{ print $2 }' "$B/frozen-local.txt" | sort | tr '\n' ' ')
  nt=$(awk '{ print $2 }' "$B/frozen-tree.txt" | sort | tr '\n' ' ')
  [ "$nl" = "PREDICTIONS-ib32-sweep-run1.txt ib32_caller.c ib32_sweep.c run_ib32_sweep.sh " ] || {
    echo "freeze list: local names are: $nl"; return 1; }
  wt='kernel/coq/bits32/BITS32_Statement.v kernel/coq/fclink/sweep_fc2.c'
  [ "$nt" = "$wt kernel/records/bits32/bits32_sweep.c " ] || { echo "freeze list: tree names are: $nt"; return 1; }
  (cd "$D" && sha256sum -c "$B/frozen-local.txt") || return 1
  (cd "$TREE" && sha256sum -c "$B/frozen-tree.txt") || return 1
  return 0
}

check_copies() {
  r=0
  for b in "67 68" "79 92" "96 110" "113 145" "147 153" "164 167"; do
    set -- $b
    cpy "$D/ib32_sweep.c" "/* ---- verbatim: kernel/records/bits32/bits32_sweep.c lines $1-$2 ---- */" > "$B/copy-$1.c"
    sed -n "$1,$2p" "$A4" > "$B/source-$1.c"
    if [ -s "$B/source-$1.c" ] && cmp -s "$B/copy-$1.c" "$B/source-$1.c"; then
      echo "copy of bits32_sweep.c lines $1-$2: identical ($(wc -l < "$B/copy-$1.c") lines)"
    else echo "copy of bits32_sweep.c lines $1-$2: DIFFERS"; r=1; fi
  done
  awk '$0 == "/* BEGIN COQ TEXT */" { f = 1 } f { print } f && $0 == "/* END COQ TEXT */" { exit }' "$FC" \
    > "$B/fc_text.h"
  sed -n '40,43p' "$FC" > "$B/fc-source-40.txt"
  sed -n '72,75p' "$A4" > "$B/fc-a4-72.txt"
  n=$(wc -l < "$B/fc_text.h")
  if [ "$((n))" = 4 ] && cmp -s "$B/fc_text.h" "$B/fc-source-40.txt" && cmp -s "$B/fc_text.h" "$B/fc-a4-72.txt"; then
    echo "fc_text.h: the COQ TEXT block of sweep_fc2.c, $((n)) lines, its lines 40-43;" \
         "equal to bits32_sweep.c lines 72-75"
  else echo "fc_text.h: NOT the COQ TEXT block as fixed ($((n)) lines)"; r=1; fi
  t=$(cat "$D/ib32_caller.c" "$D/ib32_sweep.c" | grep -c -E 'mk_(floor|ceil)32\(double')
  if [ "$((t))" = 0 ]; then echo "ib32_caller.c and ib32_sweep.c define no callee of their own: holds"
  else echo "ib32_caller.c and ib32_sweep.c define no callee of their own: FAILS ($((t)) lines)"; r=1; fi
  return $r
}

run_one() {
  s=$(date +%s); "./ib32_sweep_$1.exe" > "out-$1.txt" 2>&1; x=$?
  echo "PLANT=$1 exit $x ($(( $(date +%s) - s )) s)" >> "out-$1.txt"
}

main_run() {
  echo "ib32 sweep $RUN, $(date -u +%Y-%m-%dT%H:%M:%SZ)"
  check_frozen || { echo "IB32 SWEEP FAILED: the files are not the frozen ones"; return 1; }
  echo "PREDICTIONS-ib32-sweep-run1.txt sha256 $(sha256sum < "$D/PREDICTIONS-ib32-sweep-run1.txt" | cut -c1-64)"
  check_copies || { echo "IB32 SWEEP FAILED: a copied block or the callee text is not as fixed"; return 1; }
  if [ "${IB32_SWEEP_DRY:-}" = 1 ]; then echo "IB32 SWEEP CHECKS PASSED (dry run: nothing built)"; return 0; fi
  cp "$D/ib32_caller.c" "$D/ib32_sweep.c" "$B/" || return 1
  cmp -s "$D/ib32_caller.c" "$B/ib32_caller.c" && cmp -s "$D/ib32_sweep.c" "$B/ib32_sweep.c" || {
    echo "IB32 SWEEP FAILED: the build copies differ"; return 1; }
  clang --version | head -n 2
  cd "$B" || return 1
  for k in 0 1 2 3 4 5 6; do
    kc=$k; [ $k = 6 ] && kc=0
    clang $FL -DIB32_PLANT=$kc -S ib32_caller.c -o "caller_$k.s" && clang -c "caller_$k.s" -o "caller_$k.o" &&
    clang $FL -DPLANT=$k -S ib32_sweep.c -o "sweep_$k.s" && clang -c "sweep_$k.s" -o "sweep_$k.o" &&
    clang "sweep_$k.o" "caller_$k.o" -o "ib32_sweep_$k.exe" || { echo "IB32 SWEEP FAILED: build $k"; return 1; }
  done
  echo "build k, k = 0 to 6: clang $FL -DIB32_PLANT=k -S ib32_caller.c (k = 6: IB32_PLANT=0);"
  echo "  clang $FL -DPLANT=k -S ib32_sweep.c;"
  echo "  each assembly assembled with clang -c, the two objects linked with clang"
  sha256sum fc_text.h ib32_caller.c ib32_sweep.c caller_?.s caller_?.o sweep_?.s sweep_?.o ib32_sweep_?.exe
  scan_caller caller_0.s || { echo "IB32 SWEEP FAILED: the caller's assembly rows"; return 1; }
  if cmp -s caller_0.s caller_6.s; then echo "caller_6.s equals caller_0.s: holds"
  else echo "IB32 SWEEP FAILED: caller_6.s differs from caller_0.s"; return 1; fi
  awk '{ print } $1 == "ib32_widen32:" { print "\tcvtss2sd\t%xmm0, %xmm0" }' caller_0.s > caller_canary.s
  if [ "$(grep -c -F 'cvtss2sd' caller_canary.s)" = 1 ] && ! scan_caller caller_canary.s > canary-scan.txt; then
    echo "asm canary: one cvtss2sd line put into ib32_widen32 of a copy: the rows fail: as fixed"
  else echo "IB32 SWEEP FAILED: the asm canary was not caught"; cat canary-scan.txt; return 1; fi
  scan_sweep sweep_0.s || { echo "IB32 SWEEP FAILED: x87 or FMA in the sweep's assembly"; return 1; }
  if [ "${IB32_SWEEP_DRY:-}" = 2 ]; then echo "IB32 SWEEP BUILDS PASSED (dry run 2: nothing run)"; return 0; fi
  echo "runs: seven builds, at most $JOBS at once, $(date -u +%Y-%m-%dT%H:%M:%SZ)"
  n=0; pids=''
  for k in 0 1 2 3 4 5 6; do
    run_one $k & pids="$pids $!"; n=$((n + 1))
    if [ $n = "$JOBS" ]; then for p in $pids; do wait $p; done; n=0; pids=''; fi
  done
  for p in $pids; do wait $p; done
  fail=''
  for k in 0 1 2 3 4 5 6; do
    cat "out-$k.txt"
    grep -q -x "IB32 BUILD AS FIXED (PLANT=$k)" "out-$k.txt" && grep -q "^PLANT=$k exit 0 " "out-$k.txt" ||
      fail="$fail $k"
  done
  echo "end $(date -u +%Y-%m-%dT%H:%M:%SZ)"
  [ -z "$fail" ] || { echo "IB32 SWEEP FAILED: builds not as fixed:$fail"; return 1; }
  echo "IB32 SWEEP HELD (ib32_sweep.c $(sha256sum < ib32_sweep.c | cut -c1-16), ib32_caller.c" \
       "$(sha256sum < ib32_caller.c | cut -c1-16))"
  return 0
}

main_run > "$C" 2>&1; rc=$?
tail -n 1 "$C"
exit $rc
