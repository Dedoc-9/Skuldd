#!/bin/sh
# lg_part.sh ROOT FAMILY [PAR]: one part of the long gate of sincos32c, run INSIDE the container (rulings HT-1 (a)
# of 2026-12-14 and HL-2 (a) of 2026-12-15). ROOT is a fresh tree made by make_tree.py, mounted read-write.
# FAMILY is a slice family, the part of a slice's name before its "_" (F26, G, K27 ... K39, S40 ... S43, U). In
# order, each step printing to standard output only:
#   1. "part-begin", the family, PAR, processors, coqc's version, the sha256 of lg_in.sh and of this script, and
#      the block "tree-start": the sha256 of every file of the tree before any compile;
#   2. the 19 files of FILES.txt in its order, each compiled once at the tree root: "coqc FILE exit R secs S"; a
#      failure stops the part;
#   3. the family's slices of SLICE-LIST.txt, PAR at a time, each compiled once by lg_in.sh's own slice mode, which
#      prints "slice NAME exit R secs S peak-kB K" (its per-slice cap is TS, default 3600 s here);
#   4. "vo PATH SHA256" for sincos32c_clear/CRQ_NDefs.vo (the one project file a slice imports) and for each of the
#      family's compiled slices, "vo PATH absent" for one that is missing; then "part-end".
# The assembly job loads these compiled slices; Coq refuses a slice compiled against another CRQ_NDefs, and
# check_split.py ties each slice's bytes to this console. Exit 0 always (2 on a bad argument): the verdict is
# check_split.py's. Written by the assistant (Opus 5.5), 2026-12-14 (UTC).
ROOT="$1"; FAM="$2"; PAR="${3:-2}"
case "$FAM" in ''|*[!A-Z0-9]*) echo "part-refused: the family must be letters and digits"; exit 2 ;; esac
case "$PAR" in ''|*[!0-9]*) echo "part-refused: PAR must be a number"; exit 2 ;; esac
cd "$ROOT" 2>/dev/null || { echo "part-refused: no root $ROOT"; exit 2; }
LGT=${LGT:-/tmp/lg}
TS=${TS:-3600}
utc() { date -u +%Y-%m-%dT%H:%M:%SZ; }
rm -rf "$LGT"; mkdir -p "$LGT/sl"
echo "part-begin family $FAM parallel $PAR processors $(nproc) slice-cap $TS at $(utc)"
echo "coqc-version $(coqc --version 2>&1 | tr '\n' ' ' | cut -c1-200)"
echo "lg-runner sha256 $(sha256sum lg_in.sh | cut -c1-64)"
echo "part-runner sha256 $(sha256sum "$0" | cut -c1-64)"
echo "tree-start begin"
find . -type f | LC_ALL=C sort | xargs sha256sum
echo "tree-start end"
rc=0
for f in $(cat FILES.txt); do
  t0=$(date +%s)
  coqc -R . MKF "$f" > "$LGT/file.txt" 2>&1
  r=$?
  echo "coqc $f exit $r secs $(( $(date +%s) - t0 ))"
  if [ "$r" -ne 0 ]; then cut -c1-300 "$LGT/file.txt" | head -n 20 | sed "s/^/coqc-out $f | /"; rc=1; break; fi
done
echo "files-end exit $rc at $(utc)"
if [ "$rc" -eq 0 ]; then
  grep "^${FAM}_" SLICE-LIST.txt > "$LGT/part-list.txt"
  echo "part-slices $(grep -c . "$LGT/part-list.txt") listed at $(utc)"
  LG_ROOT="$ROOT" LG_TS="$TS" POLL=1 LGT="$LGT" xargs -n 1 -P "$PAR" sh "$ROOT/lg_in.sh" --slice < "$LGT/part-list.txt"
  echo "part-slices-end at $(utc)"
  echo "vo sincos32c_clear/CRQ_NDefs.vo $(sha256sum sincos32c_clear/CRQ_NDefs.vo | cut -c1-64)"
  for n in $(cat "$LGT/part-list.txt"); do
    if [ -f "sincos32c_clear/$n.vo" ]; then
      echo "vo sincos32c_clear/$n.vo $(sha256sum "sincos32c_clear/$n.vo" | cut -c1-64)"
    else
      echo "vo sincos32c_clear/$n.vo absent"
    fi
  done
else
  echo "part-skip: a file of FILES.txt failed; no slice was compiled"
fi
echo "part-end at $(utc)"
exit 0
