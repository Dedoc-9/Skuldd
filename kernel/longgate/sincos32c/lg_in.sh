#!/bin/sh
# lg_in.sh [ROOT [PAR]]: the long gate of version 2 (A2), run INSIDE the container. ROOT (default /work) is a
# dedicated tree made fresh by mk_lg_tree.py (package A1, PROTOCOL.md N1): the 19 sources of FILES.txt, the
# generator's 161 outputs and its three lists, this runner, and recheck_in.sh (N3). The tree is mounted
# READ-WRITE: its compiled files are the product that the coqchk re-checks read later (N7). In order, each step
# printing to standard output only:
#   1. a header: the root, PAR, processors, the caps, coqc's version, this runner's sha256, the counts of
#      compiled files (.vo .vos .vok .glob .aux; 0 in a fresh tree) and of sources, and the block "tree-start":
#      the sha256 of every file of the tree as the container reads it before any compile;
#   2. the 19 files of FILES.txt in its order, each compiled once (N4), their output (Print Assumptions blocks)
#      printed, then one line "coqc FILE exit R secs S peak-kB K" (N5); a failure stops steps 3 to 5;
#   3. every slice of SLICE-LIST.txt, PAR at a time (xargs -P), each once: "slice NAME exit R secs S peak-kB K"
#      (version 1's form, N5); "slice NAME absent" when its source is missing, "slice NAME kept" when its
#      compiled file exists already (never in a fresh tree); a failing slice's first lines as
#      "slice-out NAME | ..."; coqc's output of every slice is kept in /tmp/lg/sl (the container's, not the tree);
#   4. the assembly sincos32c_clear/CRQ_Slices.v, once; its whole output (Print Assumptions SINCOS32_CR_proved)
#      between two marker lines, then its "coqc ... exit" line;
#   5. outside the tree (in /tmp/lg, nothing written under ROOT): the probe, constr_eq: the type of
#      CRQ_CLEAR_proved is, as a term, the constant CRQ_CLEAR of CRQ_Clear.v, and the type of SINCOS32_CR_proved
#      is the constant SINCOS32_CR of SINCOS32_CR_Statement.v; and its negative twin (the second constr_eq
#      against True, which must fail); the canary: the statement of slice U_00's lemma sl0 (one numerator)
#      closed by vm_cast_no_check, once as "= true" (must compile) and once as "= false" (must fail at Qed,
#      where the kernel runs the virtual machine on it);
#   6. the block "tree-final": the sha256 of every file of the tree, the last action after the last compile
#      (N2); then "lg-end".
# Logical paths come from "-R . MKF" at the tree root (N8). A time cap per call is kept by the polling loop,
# which kills the coqc it watches: T1 (default 600 s) for each of the 19 files, TS (default 1800 s) for each
# slice, TA (default 900 s) for the assembly; when one fires, "coqc FILE timeout yes" or "slice NAME timeout
# yes" is printed. peak-kB is coqc's VmHWM read every POLL seconds (default 1; a peak in the last interval
# before its exit is missed). Exit 0 always (2 when ROOT is missing): the verdict is check_lg.py's.
# LGT (default /tmp/lg, the container's own) is the scratch folder; it is emptied at the start.
# Written by the assistant (a subagent of the lead), 2026-11-29 (UTC); the probe's second half 2026-12-29 (UTC).
POLL=${POLL:-1}
LGT=${LGT:-/tmp/lg}
run1() {  # run1 FILE CAP OUT: one coqc at the tree root; sets R (exit), S (seconds), K (peak kB), TO (yes|no)
  t0=$(date +%s)
  coqc -R . MKF "$1" > "$3" 2>&1 &
  p=$!
  K=0; TO=no
  while kill -0 "$p" 2>/dev/null; do
    v=$(awk '/^VmHWM:/ {print $2}' "/proc/$p/status" 2>/dev/null)
    if [ -n "$v" ] && [ "$v" -gt "$K" ]; then K=$v; fi
    if [ "$TO" = no ] && [ $(( $(date +%s) - t0 )) -ge "$2" ]; then kill "$p" 2>/dev/null; TO=yes; fi
    sleep "$POLL"
  done
  wait "$p"; R=$?
  S=$(( $(date +%s) - t0 ))
}
utc() { date -u +%Y-%m-%dT%H:%M:%SZ; }

if [ "$1" = "--slice" ]; then  # one slice, called by xargs from the main mode below
  cd "$LG_ROOT" || exit 0
  n="$2"
  if [ ! -f "sincos32c_clear/$n.v" ]; then echo "slice $n absent"; exit 0; fi
  if [ -e "sincos32c_clear/$n.vo" ]; then echo "slice $n kept"; exit 0; fi
  run1 "sincos32c_clear/$n.v" "$LG_TS" "$LGT/sl/$n.txt"
  if [ "$TO" = yes ]; then echo "slice $n timeout yes"; fi
  echo "slice $n exit $R secs $S peak-kB $K"
  if [ "$R" -ne 0 ]; then cut -c1-300 "$LGT/sl/$n.txt" | head -n 12 | sed "s/^/slice-out $n | /"; fi
  exit 0
fi

ROOT="${1:-/work}"; PAR="${2:-3}"
T1=${T1:-600}; TS=${TS:-1800}; TA=${TA:-900}
cd "$ROOT" || { echo "lg-begin: no root $ROOT"; exit 2; }
rm -rf "$LGT"; mkdir -p "$LGT/sl" "$LGT/probe" "$LGT/canary"
echo "lg-begin root $ROOT parallel $PAR processors $(nproc) caps $T1 $TS $TA poll $POLL at $(utc)"
echo "coqc-version $(coqc --version 2>&1 | tr '\n' ' ' | cut -c1-200)"
echo "lg-runner sha256 $(sha256sum "$0" | cut -c1-64)"
nc=$(find . -type f \( -name '*.vo' -o -name '*.vos' -o -name '*.vok' -o -name '*.glob' -o -name '*.aux' \) | wc -l)
echo "fresh tree: $nc compiled files, $(find . -type f -name '*.v' | wc -l) sources, $(find . -type f | wc -l) files"
echo "tree-start begin"
find . -type f | LC_ALL=C sort | xargs sha256sum
echo "tree-start end"

rc=0
for f in $(cat FILES.txt); do
  run1 "$f" "$T1" "$LGT/file.txt"
  cut -c1-400 "$LGT/file.txt" | head -n 300
  if [ "$TO" = yes ]; then echo "coqc $f timeout yes"; fi
  echo "coqc $f exit $R secs $S peak-kB $K"
  if [ "$R" -ne 0 ]; then rc=1; break; fi
done
echo "files-end exit $rc at $(utc)"

if [ "$rc" -eq 0 ]; then
  echo "slices-begin $(grep -c . SLICE-LIST.txt) listed at $(utc)"
  LG_ROOT="$ROOT" LG_TS="$TS" POLL="$POLL" LGT="$LGT" xargs -n 1 -P "$PAR" sh "$0" --slice < SLICE-LIST.txt
  echo "slices-end at $(utc); container memory peak so far: $(cat /sys/fs/cgroup/memory.peak 2>/dev/null) bytes"

  run1 sincos32c_clear/CRQ_Slices.v "$TA" "$LGT/asm.txt"
  echo "==== CRQ_Slices.v output begins"
  cut -c1-400 "$LGT/asm.txt" | head -n 3000
  echo "==== CRQ_Slices.v output ends"
  if [ "$TO" = yes ]; then echo "coqc sincos32c_clear/CRQ_Slices.v timeout yes"; fi
  echo "coqc sincos32c_clear/CRQ_Slices.v exit $R secs $S peak-kB $K"

  printf '%s\n' \
    'From MKF.sincos32c Require CRQ_Clear SINCOS32_CR_Statement.' \
    'From MKF.sincos32c_clear Require CRQ_Slices.' \
    'Goal True.' \
    '  let T := type of MKF.sincos32c_clear.CRQ_Slices.CRQ_CLEAR_proved in' \
    '  constr_eq T MKF.sincos32c.CRQ_Clear.CRQ_CLEAR.' \
    '  exact I.' \
    'Qed.' \
    'Goal True.' \
    '  let T := type of MKF.sincos32c_clear.CRQ_Slices.SINCOS32_CR_proved in' \
    '  constr_eq T MKF.sincos32c.SINCOS32_CR_Statement.SINCOS32_CR.' \
    '  exact I.' \
    'Qed.' > "$LGT/probe/LG2_Probe.v"
  sed 's/constr_eq T MKF.sincos32c.SINCOS32_CR_Statement.SINCOS32_CR./constr_eq T True./' "$LGT/probe/LG2_Probe.v" \
    > "$LGT/probe/LG2_ProbeNeg.v"
  for x in LG2_Probe LG2_ProbeNeg; do
    ( cd "$LGT/probe" && timeout 300 coqc -R "$ROOT" MKF -R . LGP "$x.v" ) > "$LGT/probe.txt" 2>&1; r=$?
    cut -c1-300 "$LGT/probe.txt" | head -n 12 | sed "s/^/probe-out $x | /"
    echo "probe $x exit $r"
  done

  for k in true false; do
    printf '%s\n' \
      'From Coq Require Import ZArith Bool.' \
      'From MKF.sincos32c_clear Require Import CRQ_NDefs.' \
      'Local Open Scope Z_scope.' \
      "Lemma c0 : all_range (sin_ok 1%nat 30 149) 0%nat 1 = $k." \
      'Proof. vm_cast_no_check (eq_refl true). Qed.' > "$LGT/canary/LG2_Can_$k.v"
    ( cd "$LGT/canary" && timeout 120 coqc -R "$ROOT" MKF -R . LGC "LG2_Can_$k.v" ) > "$LGT/can.txt" 2>&1; r=$?
    cut -c1-300 "$LGT/can.txt" | head -n 12 | sed "s/^/canary-out $k | /"
    echo "canary $k exit $r"
  done
else
  echo "lg-skip: a file of FILES.txt failed; no slice, assembly, probe or canary was run"
fi

echo "container memory peak before the final list: $(cat /sys/fs/cgroup/memory.peak 2>/dev/null) bytes"
echo "tree-final begin"
find . -type f | LC_ALL=C sort | xargs sha256sum
echo "tree-final end"
echo "lg-end at $(utc)"
exit 0
