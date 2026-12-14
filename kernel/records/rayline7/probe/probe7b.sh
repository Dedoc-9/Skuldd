#!/bin/sh
# probe7b.sh: probe7.sh with the plant of probe run 3 (ins puts x last: the same lists, in another order),
# and the compiled files of the first pass removed before the plant, so a planted file that fails to compile cannot
# leave the earlier .vo in place. probe7.sh is kept as it ran in runs 1 and 2.
# Formerly: the equality probe of the coq2 rewrite, inside the pinned Coq image, ext-work/rl mounted read-only at
# /work. Builds /tmp/q with rayline7/RAYLINE7_Statement.v and rayline7/Rayline7.v from /work/coq2 (version 2),
# old7/Rayline7.v from /work/inputs/pioneer1/coq/rayline7/Rayline7.v (version 1, pioneer1's bytes) and
# probe/Probe7.v, compiles them with coqc -R . MKF and prints Probe7's Print Assumptions (must be exactly the closed
# line). Then the plant: version 2 with one step of all_rows changed (probe7/plants/), recompiled; Probe7.v must be
# refused at all_rows_same. Last line: PROBE7 HELD (probe closed, plant refused) or PROBE7 RED (exit 1).
# Scratch. Written by the builder (the assistant, Opus 5.5), 2026-12-14.
Q=/tmp/q
rm -rf $Q && mkdir -p $Q/rayline7 $Q/old7 $Q/probe || { echo "PROBE7 RED: no tree"; exit 1; }
cp /work/coq2/rayline7/RAYLINE7_Statement.v /work/coq2/rayline7/Rayline7.v $Q/rayline7/ &&
cp /work/inputs/pioneer1/coq/rayline7/Rayline7.v $Q/old7/Rayline7.v &&
cp /work/probe7/Probe7.v $Q/probe/Probe7.v || { echo "PROBE7 RED: copy"; exit 1; }
cd $Q || exit 1
sha256sum rayline7/RAYLINE7_Statement.v rayline7/Rayline7.v old7/Rayline7.v probe/Probe7.v /work/probe7/plants/Rayline7_ins_last.v
ok=1
for f in rayline7/RAYLINE7_Statement.v old7/Rayline7.v rayline7/Rayline7.v probe/Probe7.v; do
  t1=$(date +%s); coqc -R . MKF "$f" > /tmp/o.txt 2>&1; r=$?
  echo "COMPILE $f exit $r seconds $(( $(date +%s) - t1 ))"; head -c 2000 /tmp/o.txt
  [ $r -eq 0 ] || { ok=0; break; }
done
if [ $ok -eq 1 ] && [ "$(cat /tmp/o.txt)" = "Closed under the global context" ]; then echo "PROBE closed: the five definitions equal on every argument"; else echo "PROBE not closed"; ok=0; fi
echo "--- plant: ins with x put last (the same lists, in another order)"
rm -f rayline7/Rayline7.vo rayline7/Rayline7.vos rayline7/Rayline7.vok rayline7/Rayline7.glob probe/Probe7.vo probe/Probe7.vos probe/Probe7.vok probe/Probe7.glob
cp /work/probe7/plants/Rayline7_ins_last.v rayline7/Rayline7.v
t1=$(date +%s); coqc -R . MKF rayline7/Rayline7.v > /tmp/p1.txt 2>&1; r1=$?
echo "COMPILE planted rayline7/Rayline7.v exit $r1 seconds $(( $(date +%s) - t1 ))"; head -c 1500 /tmp/p1.txt
coqc -R . MKF probe/Probe7.v > /tmp/p2.txt 2>&1; r2=$?
echo "COMPILE probe/Probe7.v against the plant exit $r2"; head -c 1500 /tmp/p2.txt; echo
if [ $r1 -eq 0 ] && [ $r2 -ne 0 ] && grep -q "line 5[2-8], characters" /tmp/p2.txt; then echo "PLANT refused by the probe (in ins_same)"; else echo "PLANT not refused as predicted"; ok=0; fi
if [ $ok -eq 1 ]; then echo "PROBE7 HELD: five equalities closed, the plant refused"; else echo "PROBE7 RED"; exit 1; fi
