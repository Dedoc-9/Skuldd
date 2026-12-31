<!-- SPDX-License-Identifier: AGPL-3.0-only -->
# MathKernel on Linux: what the workflows run, how they are anchored, and what a green run shows

This file describes `.github/workflows/integrity.yml`, which checks the tree without Coq, and
`.github/workflows/mathkernel-linux.yml`, which runs the gate of every folder. For `drift.yml` see
`docs/engineering/BRANCH-PROTECTION.md`; for the long gate, `longgate-sincos32c.yml`, see that file's head and
`kernel/longgate/sincos32c/README.md`. A run is cited by its id and commit, not by this file.

<details>
<summary>Dated notes from 2026-11-17 to 2026-12-28, records of their day</summary>

They stand as they were written. Some speak of sections or numbers that this file no longer has. Where a note differs
from the sections below, the sections hold.

Status when this file was written (2026-11-17): the workflows were in the tree and **had not run on GitHub**; their
grade was NOT MEASURED (`docs/GUARANTEES-LEDGER.md` §4). A run is cited by its id and commit, not by this file; the
first runs are below, under "The first runs".

Note of 2026-11-18: the workflows are now the hardened ones that the next section describes. The sections after it
describe the workflows as first proposed and their first runs; where the two differ, the next section holds. The
hardened workflows had not run on GitHub when it was written: NOT MEASURED.

Note of 2026-11-22: four gated folders were added, `sincos32n`, `exp32a`, `floor32` and `ceil32`. Neither workflow
holds a list of folders, so the gate job has one more leg for each, and the owner sets four more variables,
`MK_ANCHOR_SINCOS32N`, `MK_ANCHOR_EXP32A`, `MK_ANCHOR_FLOOR32` and `MK_ANCHOR_CEIL32` (`kernel/coq/ANCHORS.md`);
`MK_ANCHOR_CI` moves with them, since the inventory's digest is part of it. The counts under "Rehearsed locally", and
those of the sections on the first proposal and its runs, are of the tree before the four were added. No CI run has
judged the four folders: NOT MEASURED.

Note of 2026-11-22 on the sweep job (ruling S280-13 (a)): `mathkernel-linux.yml` gains a job, **sweep**, on the
fpenv job's two runners (x86-64 and arm64), and the verdict needs it. Its check, `tools/ci/check_sweep.py`, reads
`tools/ci/SWEEP-SOURCE.txt`, which names two candidate floor32/ceil32 sweeps and chooses one by its `use` line:
`kernel/coq/fclink/sweep_fc2.c` (`use fclink`, as written), held also to the sha256 that
`kernel/coq/fclink/FROZEN.txt` records, or `sweep_fc.c`, the first exhaustive sweep, at
`kernel/records/floor32/sweep_fc.c`, where the records of ruling S280-12 (a) put it, held also to the sha256 that
its freeze list `kernel/records/floor32/SWEEP-FROZEN.txt` records. The check refuses a source whose
sha256 is not the declared one; builds it with GCC and clang at `-O0` and `-O2`, `-std=c99 -ffp-contract=off`; refuses
an object in which `objdump` lists an x87 or FMA instruction
(canaries built to hold such instructions, an FMA one per compiler and, on x86-64, an x87 one too, show that the scan
finds them in that compiler's objects); and runs each build over all 2^32 binary32 inputs of floor32 and of ceil32,
requiring every comparison the program makes to agree and each plant (the program without its zero step) to differ
on exactly its predicted inputs, 1 for floor32 and 1,065,353,216 for ceil32. Each leg keeps its HELD line as evidence;
the verdict requires both, each naming gcc and clang and the leg's own machine, both legs one source.
`tools/ci/tests/test_check_sweep.py` holds the check to its plants with stand-ins for the compilers, `objdump` and the
programs; `test_workflow_guards.py` and
`test_safepath.py` hold the new steps (the steps with an inline check that the first cuts from the workflows are now
eighteen, where "The hardened workflows" below says sixteen). What a pass would show: on each runner, with those two
compilers and that C
library, the frozen sweep gives its results at both levels with no contraction and no x87 code in its objects. What
it does not show: that the C is the Coq program (for `sweep_fc2.c` that is FCLINK's statement; for `sweep_fc.c` a
transcription by hand); the C library's `floorf` and `ceilf`, which are linked, not scanned; NaN payloads; another
compiler, flag or processor. The job has not run on GitHub: NOT MEASURED. Its check ran on one Windows host with
clang alone, on both candidates, and held (MEASURED there; GCC, Linux and arm64 NOT MEASURED). Until the source the
`use` line names is in the tree, the job fails at its source row.

Note of 2026-11-22 on the boundary map (ruling BM-2 (a)): `integrity.yml` gains a step after the inventory that runs
`tools/ci/check_boundaries.py` on the tree. It holds `BOUNDARIES.md`, the boundary map, to the proved table of
`THEOREMS.md`: every statement of that table has a row; every row has its seven fields (Claim, Claimed in, Stop, Kind,
Covers beyond, Grade, Proof again); every grade is GATED, MEASURED, ARGUED, DECLARED or NOT_MEASURED. Beyond those
three refusals, which the ruling names, it also refuses a Kind that is not one of the four stops the ruling names,
graded evidence that names no file (a path of the tree, or the sha256 of a record kept outside it), a path that is not
in the tree, a PENDING or STATED row that names a statement of the proved table, and a Proof again that names no
stage. `tools/ci/tests/test_check_boundaries.py` holds the check to its plants on maps it writes in a temporary
folder, and holds the workflow to the step. `BOUNDARIES.md` is the judged file, and no test reads it; the check and
its test are judge files, and since ruling S282-3 (b) (the note after the next) so is the map, so a change to any of
them moves `MK_ANCHOR_CI`. What a pass would show: the map has a well-formed row for every proved statement. What it
does not show: that a row is true, that the map lists every stop, or that no sentence of the tree claims past its row
(the review before each push, under the ruling). The step has not run on GitHub: NOT MEASURED. The check held on this
tree on one Windows host (MEASURED there).

Note of 2026-11-22 on four more gated folders: `rti32`, `order32`, `bits32` and `fclink` were added. The gate job has
one more leg for each, and the owner sets four more variables, `MK_ANCHOR_RTI32`, `MK_ANCHOR_ORDER32`,
`MK_ANCHOR_BITS32` and `MK_ANCHOR_FCLINK` (`kernel/coq/ANCHORS.md`); `MK_ANCHOR_CI` moves with them. The gate logs of
`bits32` and `fclink` hold libraries that `kernel/coq/EXPECTED-CI-LIBRARIES.txt` does not list (`bits32`: Flocq's
`IEEE754.Binary` and `IEEE754.Bits`; `fclink`: Coq's `Strings.Ascii`, `Strings.Byte` and `Strings.String`; MEASURED
on the gate consoles of one host), so until their lines are added from a CI run of the pinned workflow, the gate-log
check's row "every library logged is expected, with the expected hash" refuses those two legs (ARGUED from
`tools/ci/check_gate_log.py`, not run). With `kernel/coq/fclink` in the tree, the source the sweep job's `use` line
names is present; the sweep check's source row held on this tree on one Windows host (MEASURED there). No CI run has
judged the four folders: NOT MEASURED.

Note of 2026-11-23: Push A's branch run 45096485600 ran the gate jobs of `bits32` and `fclink` (MEASURED, their saved
job logs). Rulings A2 (a) and A3 (a) added to `kernel/coq/EXPECTED-CI-LIBRARIES.txt` the five libraries those jobs
logged (314 libraries), so the row above no longer refuses those two legs (ARGUED from `tools/ci/check_gate_log.py`;
no CI run has judged them since: NOT MEASURED).

Note of 2026-12-05 on `sqrt32cr`: GD-2's branch run 47557916976 and its pull request's run 47557933976, both of commit
da5976f, ran the folder's gate job (MEASURED, their saved job logs): each printed `SQRT32CR GATE4 HELD: 50 of 50`,
and its gate-log check failed one row of 15, "every library logged is expected, with the expected hash", for exactly
`Flocq.Core.FTZ` and `Flocq.Prop.Double_rounding`, which the list did not hold, as the pull request said it would.
Ruling LS-3 (a) added the two hashes those jobs logged, equal in both runs and from one image, to
`kernel/coq/EXPECTED-CI-LIBRARIES.txt` (316 libraries; `BOUNDARIES.md`, row B118), so that row no longer refuses the
leg (ARGUED from `tools/ci/check_gate_log.py` and a run of it on one Windows host on the two saved logs; no CI run has
judged the leg since: NOT MEASURED).

Note of 2026-11-22 on the judge group `boundaries-frozen` (ruling S282-3 (b)): the CI judge gains a required group,
`BOUNDARIES.md` and the `FROZEN.txt` directly inside each folder under `kernel/coq/` (eight folders hold one: the
record of each folder's statement files' sha256, frozen before their proof as each file says). Before it, no judge
group, freeze list or import manifest bound their bytes, so a row of the map or a `FROZEN.txt` could change without
moving `MK_ANCHOR_CI`; now a change to either, or a new folder holding a `FROZEN.txt`, moves the digest. The group's
row fails when `BOUNDARIES.md` is missing or no `FROZEN.txt` is found, and a link directly under `kernel/coq/` (where
a `FROZEN.txt` is looked for) fails the row "judge files are plain files". The read audit binds them through the same
groups, so a test may now read them. `kernel/records/` is not in the group: its records are listed by name and sha256
in `kernel/records/INDEX.md`, and no check compares a record with its line there (the sweep check holds one,
`sweep_fc.c`, to the sha256 `tools/ci/SWEEP-SOURCE.txt` declares and to its line in its freeze list
`kernel/records/floor32/SWEEP-FROZEN.txt`, when the `use` line of `SWEEP-SOURCE.txt` names it); a records check is
left to a later push.
`.github/CODEOWNERS` names the two new patterns. What a pass would show: those files are, byte for byte, the ones whose
digest the owner set. What it does not show: that a row of the map is true, or that a `FROZEN.txt`'s hashes are the
owner's or were recorded before a proof. On one Windows host (MEASURED there): the judge held on this tree as it then
stood, 21 of 21 rows over 276 judge files; `tools/ci/tests/test_judge_digest.py` held 92 of 92 cases, its thirteen
new ones (the map and a `FROZEN.txt` changed, added, removed, made a folder or reached through a link, three decoys,
three `--json` refusals) each as frozen before their first run; the same test given a judge without the group's
line failed exactly its fourteen predicted cases. Not run on GitHub: NOT MEASURED.

Note of 2026-11-22 on a third workflow (rulings SY-1 and SY-2) and on three scripts added to `tools/ci`:
`.github/workflows/drift.yml` runs on every push and pull request, once a week and by hand, one job per copy
(`orlog/` and `verdandi/`): `tools/ci/tests/test_drift.py`, then `tools/ci/drift.py` on the copy against the
original's main as fetched at the run. It is a report, not a check to require: its job is not the MathKernel verdict,
it reads no artifact of the other two workflows, and it turns red also when an original's main has moved since its
pin, until a re-pin (`docs/engineering/BRANCH-PROTECTION.md`). Its workflow, script and test are judge files, so a
change to them moves `MK_ANCHOR_CI`. Where this file says "both workflows" or "the two workflows", it means
`integrity.yml` and `mathkernel-linux.yml`. `test_usage.py` holds the scripts of `tools/ci` that existed when it
was written (2026-11-20); the two usage refusals of the three added since, `check_boundaries.py`, `check_sweep.py`
and `drift.py`, are held by their own tests (`test_check_boundaries.py` U03 and U04, `test_check_sweep.py` and
`test_drift.py` U01 and U02). `tools/ci/tests/test_safepath.py` holds `drift.yml` to its `PYTHONSAFEPATH` line too,
and `test_workflow_guards.py` holds the verdict job's `needs:` list to the list its first step compares the jobs
with (both since this note, each with a plant). The drift workflow has not run on GitHub: NOT MEASURED.

Note of 2026-12-16 on the fifth gate form and on what has run on GitHub since: the ray line's pull request (#12,
merged on 2026-12-15 UTC) taught the gate job the fifth form of the folder gate, `gate/gate5.py`, for a folder whose
`gate.json` names the tier `noaxiom`: the inventory writes `"form":"5"` in that folder's matrix entry, the gate's
Print Assumptions row accepts only "Closed under the global context", and the job keeps `out5` (the workflow's top
comment says how). Five folders use it, `rayline7`, `rayline7s`, `rayline7w`, `cubicsign` and `cubesum7`, each with
its own `MK_ANCHOR_<FOLDER>` (`kernel/coq/ANCHORS.md`). `integrity.yml`, `mathkernel-linux.yml` and `drift.yml` run on
every push and pull request; `longgate-sincos32c.yml` runs only when started by hand. On main, at `a9916e63` all 28
gate jobs held (run 49680266584), and at `adb87cec`, after `cubesum7` landed, every check run of the commit
succeeded, 41 of 41 (run 49726435529 of `mathkernel-linux.yml`, with run 49726435589 of `integrity.yml` and run
49726435683 of `drift.yml`): the 29 gate jobs, the five of the fifth form and `sqrt32cr`'s among them, the
floating-point guard, the sweep and the dxsqrt32 model check's C step on both machines, the two drift reports and the
MathKernel verdict (MEASURED: the commit's check runs, read through GitHub's API on 2026-12-16 UTC). So the note of
2026-12-05 on `sqrt32cr`'s leg, the note above on the drift workflow, and the lines of this file that say a folder's
gate has not run on GitHub describe the time they were written; this note supersedes them, and they stay as written.

Note of 2026-12-18 on the fifth form's two newer folders and on main at `cc98e14c`: the pull request that added
`cubicclass` and `cubicacf` (#19, whose merge is `cc98e14c`) gave the fifth form two more folders, so seven use it,
each with its own `MK_ANCHOR_<FOLDER>` (`kernel/coq/ANCHORS.md`). On main, at `cc98e14c`, every check run of the
commit succeeded, 43 of 43 (run 49961931942 of `mathkernel-linux.yml`, with run 49961931762 of `integrity.yml`
and run 49961931903 of `drift.yml`), the 31 gate jobs among them (MEASURED: the commit's check runs, read
through GitHub's API on 2026-12-17 UTC). The note of 2026-12-16 above stays as written.

Note of 2026-12-28 on the first runs of `mulhi128`: on commit 89b32556 the job Gate mulhi128 and the job that compiles
the examples, both in the branch run 52388541321 and in the pull request's run 52388547548, stopped at `PC_File_orl.v`
with Coq's "Stack overflow" (MEASURED, read in the jobs' logs). The file held the printed law, 175,985 bytes, as one
string. The CI image's Coq 8.20.1 is built with OCaml 4.14.2, the authors' with OCaml 5.3, whose stack is larger, and
no gate had been run there with a small one. Under ruling SV-9 (a) the law now stands as 45 strings that are joined,
and the proof compares it with the printer's text byte by byte. The folder's gate held 110 of 110 rows on the authors'
host with OCaml's stack capped at 8 MB; without the repair two of the folder's files overflow there (MEASURED). No CI
run has judged the repaired folder yet (NOT_MEASURED).

Note of 2026-12-28 on the second runs of `mulhi128`: on commit 380d6489 the folder's gate held 110 of 110 rows in the
branch run 52401997149 and in the pull request's run 52402006093, and the job that compiles the examples was green in
both (MEASURED, read in the jobs' logs and states). The check of the gate's log then failed two rows of 16. One was
expected: `Coq.Vectors.Fin` is not in `kernel/coq/EXPECTED-CI-LIBRARIES.txt` on that commit. The other was not:
`PC_Mulhi_Kernel.v` was loaded by no file of the folder, so the closure of `Identity.v` did not hold it. Under ruling
SV-10 (a) `MULHI128_Proof.v` loads it and takes from it the theorem `program_high_half`: on the limbs of two numbers
below 2^128 the program gives the limbs of the upper half of their product. The folder's gate held 110 of 110 rows on
the authors' host with OCaml's stack capped at 8 MB, and `tools/ci/check_gate_log.py`, run there on the gate's own
output with that host's library hashes, held 16 of 16 rows (MEASURED). No CI run has judged this form yet
(NOT_MEASURED).

Note of 2026-12-28 on `sf64c` and `mulhi128`: in the runs 52388541321 and 52388547548 of commit 89b32556, the first
push of pull request #25, the gates of `sf64` (105 of 105 rows), `sf64f` (381 of 381) and `sf64c` (153 of 153) held;
in the runs 52401997149 and 52402006093 of commit 380d6489, the second push, that of `mulhi128` (110 of 110) held
(MEASURED, read in the jobs' logs). There the gate-log check of `sf64c` and of `mulhi128` failed the row "every
library logged is expected, with the expected hash", each for its one library, `Coq.Numbers.DecimalString` and
`Coq.Vectors.Fin`, which the list did not hold, as the pull request said it would. In `mulhi128` it failed a second
row, which the note before this one explains. Rulings SV-6 (a) and SV-7 (a) added the two hashes that those jobs
logged, each equal in two runs, all four runs with one image, to `kernel/coq/EXPECTED-CI-LIBRARIES.txt` (318
libraries; `BOUNDARIES.md`, row B170), so that row no longer refuses the two jobs (ARGUED from
`tools/ci/check_gate_log.py` and a run of it on one Windows host on the saved logs; no CI run has judged them since:
NOT MEASURED).

Note of 2026-12-31 on `every32`: in the branch run 52852670877 of pull request #28 and in the pull request's own run
52852681743, both of commit 633e6a7c, the gates of `every32` (611 of 611 rows), `side32` (651 of 651) and
`sincos32c_fast` (138 of 138) held (MEASURED, read in the jobs' logs). The gate-log check of `every32` failed one row
of 16, "every library logged is expected, with the expected hash", for three libraries that the list did not hold,
`Coq.Lists.ListDec`, `Coq.Logic.FinFun` and `Coq.Sorting.Permutation`, as the first text of the pull request said it
would. In each run 53 of 55 jobs succeeded; the two others were Gate every32, for that row, and the verdict over all
jobs, which asks that every other job succeeded. The commit's four runs of `integrity.yml` and `drift.yml` succeeded
(52852670838, 52852681670, 52852670858 and 52852681711). Ruling SV-28 (a) added the three hashes that those jobs
logged, equal in both runs, to `kernel/coq/EXPECTED-CI-LIBRARIES.txt` (321 libraries; `BOUNDARIES.md`, row B186), so
that row no longer refuses the job (ARGUED from `tools/ci/check_gate_log.py` and a run of it on one Windows host on
the saved logs; no CI run has judged them since: NOT MEASURED).

</details>

## What has run on GitHub

The table names, for each folder, a cited run in which every gate held, where there is one; it does not name every run
that was read (MEASURED: read in the jobs' logs or through GitHub's API). The last column names the folders that no row
above names.

| Run of `mathkernel-linux.yml` | Commit | Date (UTC) | Gates that held | Folders not in a row above |
|---|---|---|---|---|
| 44211905832 and 44211854754 | 01c174bd, head of pull request #1 | 2026-11-18 | 13 of 13, at the second attempt | `f32`, `p32`, `p32r`, `exp32`, `exp32r`, `ieee64`, `sin32`, `cos32`, `log32`, `sincos32`, `compose`, `sincos32i`, `sincos32z` |
| 49680266584 | a9916e63, on main | 2026-12-16 | 28 of 28 | `sincos32n`, `exp32a`, `floor32`, `ceil32`, `rti32`, `order32`, `bits32`, `fclink`, `dxsqrt32`, `sqrt32cr`, `sincos32c`, `rayline7`, `rayline7s`, `rayline7w`, `cubicsign` |
| 49726435529 | adb87cec, on main | 2026-12-16 | 29 of 29 | `cubesum7` |
| 49961931942 | cc98e14c, on main | 2026-12-17 | 31 of 31 | `cubicclass`, `cubicacf` |
| 50431905892 | 961b730b, on main | 2026-12-19 | 32 of 32 | `sincos32j` |
| 51656678172 | 1cc0f831, on main | 2026-12-24 | 33 of 33 | `hypot32c` |
| 51771190366 | 6733816c, head of pull request #23 | 2026-12-25 | 33 of 33 | none |
| 52200631990 | 7329ddcb, on main | 2026-12-28 | 35 of 35 | `rsqrt32cr`, `raise32` |
| 52680722575 | 64ece824, head of pull request #27 | 2026-12-30 | 42 of 42 | `sf64`, `sf64f`, `sf64c`, `mulhi128`, `walk64`, `sightline`, `onewall` |
| 52877933358 | 68dcad8a, head of pull request #28 | 2026-12-31 | 45 of 45 | `every32`, `side32`, `sincos32c_fast` |
| 52939706383 | fbade95f, head of pull request #29 | 2026-12-31 | 46 of 46 | `xmul64` |
| none cited | | | | no folder |

At adb87cec and at cc98e14c every check of the commit succeeded: 41 of 41, with run 49726435589 of `integrity.yml` and
run 49726435683 of `drift.yml`, and 43 of 43, with runs 49961931762 and 49961931903. So every step of `integrity.yml`
held there, the tests of `tools/ci` and the read audit among them, and so did three more jobs, each with GCC and clang
on x86-64 and arm64: the floating-point state guard, the sweep of `floor32` and `ceil32` over every input, and the C
step of `dxsqrt32`'s model check.

At 6733816c some things ran on GitHub for the first time, and held: the job `examples`, 39 of 39 rows, over the files of
`kernel/hardening/` and the plain examples of 36 statement files; the check of `docs/USING-CRQL.md` in the job `dxmc`,
12 of 12 rows on x86-64 and on arm64, each with GCC 13.3.0 and clang 18.1.3; the floating-point guard in its version of
that day, 41 of 41 rows on x86-64 and 31 of 31 on arm64 with the same compilers, beside rows that it skips where a
processor has no such state; the inventory's 337 rows and the judge's 24; and the drift check on `verdandi/` at the pin
5dead7f, 6 of 6. The pull request's own run of the same commit, 51771195292, held too.

At 7329ddcb the gates of `rsqrt32cr` (78 of 78 rows) and `raise32` (241 of 241) held, and the job `examples` held with
the plain examples of these two folders, 39 of 39 rows. So did the pull request's own run of that landing, 52183530267,
at 6cccf6ca, where all three ran on GitHub for the first time.

At 64ece824 all 52 jobs of the branch run 52680722575 succeeded, and all 52 of the pull request's own run,
52680730163. In both, the gate-log check held 16 of 16 rows for each of the 42 folders, `sf64c` and `mulhi128` among
them, so the repaired folder and the two added libraries of the dated notes above have been judged there. The job
`examples` held, 39 of 39 rows, over the files of `kernel/hardening/` and the plain examples of 40 statement files, as
it had at 380d6489 in run 52401997149. The check of the printed texts in the job `dxmc` held 18 of 18 rows on x86-64
and on arm64: the C texts of `sf64c` and `mulhi128`, each built with GCC 13.3.0 and clang 18.1.3 at two settings, and
`mulhi128`'s Python text. The inventory held 419 rows and the judge 24, and the drift check held 6 of 6 rows for
`orlog/` at the pin 88755ce and 6 of 6 for `verdandi/` at 5dead7f (runs 52680722572 and 52680732192).

At 68dcad8a all 55 jobs of the branch run 52877933358 succeeded, and all 55 of the pull request's own run, 52877937217.
In both, the gate-log check held 16 of 16 rows for each of the 45 folders, `every32` with its three added libraries
among them, so the lines of the dated note above have been judged there. The job `examples` held 39 of 39 rows, the
check of the printed texts 18 of 18 on x86-64 and on arm64, the inventory 446 rows and the judge 24, and the drift
check held 6 of 6 rows for `orlog/` at the pin 34edddc and 6 of 6 for `verdandi/` at 5dead7f (runs 52877933316 and
52877937237). On main, at the merge 4b4b58a2, all 55 jobs of run 52891184623 succeeded.

At fbade95f all 56 jobs of the branch run 52939706383 succeeded, and all 56 of the pull request's own run, 52939712245.
In both, the gate-log check held 16 of 16 rows for each of the 46 folders, `xmul64` among them. The job `examples` held
39 of 39 rows, the check of the printed texts 18 of 18 on x86-64 and on arm64, the inventory 455 rows and the judge 24,
and the drift check held 6 of 6 rows for `orlog/` at the pin 34edddc and 6 of 6 for `verdandi/` at 5dead7f (runs
52939706217 and 52939712281).
On main, at the merge e9bd9e96, all 56 jobs of run 53011263426 succeeded.

A run speaks only for its own commit. When the long gate ran: `kernel/longgate/sincos32c/README.md`.

## The hardened workflows (2026-11-18)

`integrity.yml` and `mathkernel-linux.yml` run on every push and every pull request, whatever it touches, and by hand
(`docs/engineering/BRANCH-PROTECTION.md` says when GitHub starts no run). They hold no list of folders:
`tools/ci/inventory.py` finds the gated folders from the tree, and the gate jobs are made from what it finds. Every
action is pinned by a full commit sha, with its release tag beside it (`actions/checkout` v4.4.0, `actions/cache` and
`actions/cache/restore` v4.3.0, `actions/upload-artifact` v4.6.2, `actions/download-artifact` v4.3.0; each sha is
that release tag's commit in GitHub's own repository of the action, READ through GitHub's API on 2026-11-18). Every
value reaches a script through `env`, never written into it, and each workflow asks for `contents: read` only. Python
runs with `PYTHONSAFEPATH=1`, on the runner and in each container that runs it: neither a script's own folder nor the
current folder is put on its import path, so a file named like a standard module (`json.py`, `re.py`) beside a
script, or at the top of the checkout for a step that reads its script from stdin, is never imported in place of the
standard one.

### What runs

`.github/workflows/integrity.yml`, one job, **Integrity (no Coq)**. Every step after the checkout runs even when an
earlier one failed, so one run shows every failure:

1. no compiled Python is tracked;
2. `tools/check_manifests.py`: each file's sha256 is the one an import manifest (`MANIFEST*.txt`) gives, or
   `CHANGES-AFTER-IMPORT.md` lists it (that file and `PROVENANCE.md` are not compared); and the last table row there
   that names a path gives the file's present sha256, or says that it was removed. It reads every file outside `.git`,
   `__pycache__`, what the gates write under `kernel/coq` and the build folders of `orlog/` and `verdandi/`;
3. `tools/ci/inventory.py`, then the check of the boundary map, `tools/ci/check_boundaries.py`;
4. `tools/ci/judge_digest.py`, given `MK_ANCHOR_CI`;
5. `feature_row3.py` and `feature_row4.py` on every freeze list the inventory finds: each gated folder's and each of
   Verðandi's copies under `verdandi/mathkernel/F32/`;
6. `tools/ci/tests/run_all.py`: every test of `tools/ci`, each checker held on honest inputs and seen to fail on each of
   its plants, every case of each test run. `test_check_gate_log.py` and `test_check_toolchain.py` build their inputs
   from the tree's own records, since the saved CI logs are not in the tree. That does not show that a real gate prints
   such lines; the check of every gate job's own log does. `test_feature_row4.py` holds feature row 4 to predictions
   written before the first run of its plants. `test_safepath.py` shows `PYTHONSAFEPATH` stopping a module planted
   beside a checker or in a step's current folder, with a control in which the planted module takes effect.
   `test_workflow_guards.py` takes the guards that are written inline in these workflows and runs each under bash, with
   stand-ins for `docker`, `git`, the compilers and some `python3` calls, on honest inputs and on plants. It tests the
   guards' shell and Python, not how GitHub reads the YAML; it leaves out the dxmc job's three steps, and it runs the
   gate job's steps with `gate4.py` only. Some of its cases plant a value that ends in a carriage return. Git Bash drops
   that character, so there `run_all.py` fails on them, or prints NOT RUN when it is given saved CI logs; bash on Linux
   keeps it.
7. `tools/ci/read_audit.py`: the tests of step 6 and the feature rows of step 5 again, every Python process under an
   audit hook. It fails when one of them reads a file of the checkout that nothing binds. A file is bound when it is a
   judge file (below), a freeze list the inventory found or a file on such a list, a file that an import manifest
   (`MANIFEST*.txt`) names, or a file that `CHANGES-AFTER-IMPORT.md` names on a line with the sha256 of its bytes. It
   also fails when one of them links, removes or moves a file of the checkout, or starts a process that the hook
   cannot follow, such as a shell command or a program that is not Python. What happens in a temporary folder that the
   run made is not judged.

`.github/workflows/mathkernel-linux.yml`:

1. **inventory** ("Inventory and CI judge"): no compiled Python is tracked; the inventory, whose gate matrix is the
   job's output; the judge, given `MK_ANCHOR_CI`. Both JSON records are kept as the artifact `inventory-attempt<N>`.
2. **fpenv**: `kernel/runtime/check_fpenv.py`, the gate of the floating-point state guard, with GCC and clang, on
   x86-64 (`ubuntu-24.04`) and arm64 (`ubuntu-24.04-arm`). Each leg also checks that the check's last line is its
   `FPENV CHECK HELD` verdict, and only then keeps its evidence, the artifact `fpenv-<runner>-attempt<N>`: one file
   naming its leg and attempt, and that verdict line.
3. **sweep**, on the same two runners: `tools/ci/check_sweep.py` takes the C program for `floor32` and `ceil32` that
   `tools/ci/SWEEP-SOURCE.txt` names, checks its sha256, builds it with GCC and clang at `-O0` and `-O2`, and runs
   each build on all 2^32 inputs of each function, against the C library's `floorf` and `ceilf` and an integer
   reference. A leg that held keeps its verdict as `sweep-<runner>-attempt<N>`; every leg keeps its console as
   `sweep-console-<runner>-attempt<N>`.
4. **dxmc** ("C steps of dxsqrt32, of crql.h's page and of the printed texts"), on the same two runners:
   `kernel/coq/dxsqrt32/mc_ci.sh`, with GCC and then with clang, compiles the header `dxsqrt32_core.h` as C, prints the
   case file `DXSQRT32_ModelCheck.v` from it and compares that with the tree's, byte for byte. Then
   `demo/sincos32c/check_page.py`, which is no judge file and whose sha256 the step holds, builds the example of
   `docs/USING-CRQL.md` with both compilers and compares what it prints with the page, and three blocks of inputs, in
   which every answer is 0, 1, -1 or a NaN, with the stored list (12 rows). Then `demo/printed/check_printed.py`, in the
   same way: it builds the C texts that Coq printed (`sf64c`, `mulhi128`) with both compilers and compares what they
   give with the runner's own arithmetic (18 rows; the Rust text is not built there). It keeps no artifact.
5. **image**: builds `ci/mathkernel/Dockerfile` (Ubuntu 24.04; OCaml 4.14.2 and Coq 8.20.1 from opam's default
   repository, Flocq 4.2.1 from the Rocq/Coq released repository). The image must load Flocq and Coq's reals before it
   is kept, in GitHub's Actions cache, under the Dockerfile's hash. A cache entry belongs to its branch or pull
   request (a run can also read the default branch's), so the image is built once per Dockerfile and cache scope, and
   again after an eviction. Then the base image the build used must be the digest that the Dockerfile pins in its one
   `FROM` line, and what `tools/ci/toolchain_probe.sh` prints inside the image must agree with
   `ci/mathkernel/EXPECTED-TOOLCHAIN.txt` (`tools/ci/check_toolchain.py`). An image whose toolchain differs fails the
   job; one built in that job is then not kept in the cache. The job's outputs are the image id, the base image and the
   toolchain digest; its record is the artifact `toolchain-attempt<N>`. A build needs outside hosts (the base image's
   registry, Ubuntu's archive, opam's two repositories and the package sources); when one cannot be reached, the image
   job fails and no gate runs. This is not the image behind `THEOREMS.md`'s verdicts, a Debian image whose recipe is not
   in this tree.
6. **gate**: one job per gated folder of the inventory, named `Gate <folder>`; one that fails does not stop the
   others. A folder's gate is `kernel/coq/gate/gate4.py` with the freeze list `FROZEN4.txt`; in the `noaxiom` tier it
   is `gate5.py` with `FROZEN5.txt` (`THEOREMS.md` names each folder's tier). Each job refuses a missing or malformed
   anchor variable; finds that anchor in the folder's row of `kernel/coq/ANCHORS.md`; reruns the inventory and the
   judge on its own checkout; loads the cached image and refuses it unless its id and base are the image job's; runs
   the probe and the toolchain check again, whose digest must be the image job's; runs feature rows 3 and 4 on the
   folder's freeze list; runs the gate with `--recheck` in a container without network, `ANCHOR` set from the
   variable, and fails unless the row `freeze list is the anchored one` passes with that anchor; checks the gate's
   output with `tools/ci/check_gate_log.py`; writes its run record with `tools/ci/run_record.py`. It keeps the record
   as `run-record-<folder>-attempt<N>`, and as `gate-evidence-<folder>-attempt<N>` the gate's log, the JSON it read
   and the gate's own text outputs, `out4/*.out` or `out5/*.out` in the folder: `Closure.out` (the closure of the
   folder's identity), `Locate.out` (the file each library was loaded from), and for each module of the folder and of
   its dependencies what `coqc` printed and what `coqchk` printed (for `Identity`, its printed assumptions). The
   outputs of the plants' runs, in subfolders, are not kept.
7. **examples**: in the image the image job checked, `tools/ci/check_examples.py` compiles again the examples, the
   refutations of planted claims and the probe of `kernel/hardening/` that `THEOREMS.md` counts, and the plain examples
   of `kernel/records/examples/`, and holds each to its line of `tools/ci/EXAMPLES.txt`. It keeps its console as
   `examples-console-attempt<N>`.
8. **MathKernel verdict**: runs after every other job, also when one failed or was skipped. It fails unless every
   other job succeeded, the evidence that each fpenv and each sweep leg kept on this attempt names that leg and holds
   a HELD n of n line, and `tools/ci/verify_records.py` holds over the run records of its attempt; it keeps
   `run-summary-attempt<N>`. It waits for the arm64 legs too: `docs/engineering/BRANCH-PROTECTION.md` says what
   follows where GitHub does not offer that runner.

### Each new check: what it shows and what it does not

Each script's header says in full what it checks and what a pass does not show.

- **No compiled Python is tracked.** Shows: the commit holds no `.pyc`, `.pyo` or `__pycache__` file, so no compiled
  bytecode sits in the checkout beside a reviewed source. Does not show: anything a run writes later (every script
  runs with `-B`); a tracked extension module (`.so`, `.pyd`), which this step does not refuse (`PYTHONSAFEPATH` keeps
  a script's folder and the top folder off the import path; under `tools/ci/` such a file is a judge file).
- **Inventory** (`tools/ci/inventory.py`). Shows: every `gate.json` is a gated folder's (`kernel/coq/<folder>/`) or a
  copy's (`verdandi/mathkernel/F32/<folder>/`); a gated folder's top-level `.v` files are exactly its `gate.json` files,
  its `plants/*.v` exactly the plant files it names, and no other `.v` lies in it; its freeze list holds in the tree and
  lists every file its gate requires, so a list the gate would refuse is refused before any gate job runs;
  `kernel/coq/gate/` holds exactly the files the script expects, so no other module can shadow one the gate imports;
  each `Identity.v` is the plain conjunction of its folder's `THEOREMS.md` row; each value in `kernel/coq/ANCHORS.md` is
  the sha256 of its folder's freeze list; every row of the Successors table names statements of the proved table; no
  name is defined in two statement files, but for two lists: `SHARED_NAMES` (`FMAX32`, nine steps of the wide
  multiply and, in two definition files, `join_by`: the same sentence in both files) and `OWN_NAMES` (one name for two
  things, with the reason); each copy is
  byte for byte what its freeze list names. Every script under `kernel/coq`, `gate/` apart, is named under `generated`
  in a `gate.json`, and so is every file of a gated folder that one of four signs shows as written by one; no string in
  a comment holds a comment mark; what a statement file is read with has its imports first, then its scopes, then its
  definitions; `Identity.v` reaches every proposition of the statement files; no name hides another file's or a
  library's, as far as the script's two lists of names go. The known exceptions to these five stand in the script, each
  with its reason, and an entry that no file needs fails. Every key of a `gate.json` is a known word, and each names a
  planted file; every file that a folder's `FROZEN.txt` lists has the listed sha256 (beside Verdandi's copies: the
  statement files and the definition files they use); each number of gate rows or of plants that `THEOREMS.md` gives for
  a folder, in the forms that the script names, is the one its `gate.json` gives. `THEOREMS.md` and `ANCHORS.md` are
  read in a named subset of Markdown, and anything outside it fails, so that the script reads their tables as GitHub
  shows them. A new folder is gated without editing a list of folders, and fails here until its rows exist, and in the
  gate-log check until its planted copies stand in `kernel/coq/PLANT-REASONS.tsv`; the tests of `tools/ci` fail until
  their predictions files name it. Does not show: a proof (the gate shows that); a file that a script writes and none of
  the four signs shows (the script's header names more that gets past these five rows); that an anchor is the owner's: a
  folder, its freeze list and its `ANCHORS.md` row changed together hold here, and fail only against the folder's
  variable and `MK_ANCHOR_CI`; that a copy is still there: a copy that no other copy's list names can be removed with
  every row holding, and only the inventory's digest, hence `MK_ANCHOR_CI`, moves; names as Coq resolves them (it
  compares names as written); that GitHub renders the subset as read here (ARGUED from the CommonMark and GitHub table
  specifications as remembered, not run on GitHub).
- **Boundary map** (`tools/ci/check_boundaries.py`). Shows: `BOUNDARIES.md` has a row for every statement of
  `THEOREMS.md`'s proved table, and each row has its seven fields, an agreed grade, and the evidence that grade asks
  for: a proved statement for GATED; a file of the tree or a sha256 for MEASURED, ARGUED and DECLARED; none for
  NOT_MEASURED. Does not show: that a row is true, that the map lists every stop, or that no sentence of the tree
  claims past its row.
- **CI judge** (`tools/ci/judge_digest.py` and `MK_ANCHOR_CI`). Shows: the judge's files and the inventory's digest
  are, byte for byte, the ones whose digest is the value of `MK_ANCHOR_CI` (the owner's to set). The judge's files
  are every workflow file (`.github/workflows/*.yml` and `*.yaml`), `.github/CODEOWNERS`, every file under
  `tools/ci/`, `tools/check_manifests.py`, every file under `ci/mathkernel/` and under `kernel/coq/gate/`,
  `kernel/coq/EXPECTED-CI-LIBRARIES.txt`, `kernel/coq/PLANT-REASONS.tsv`, `kernel/coq/ANCHORS.md`, `THEOREMS.md`,
  the two feature rows, feature row 4's predictions
  `kernel/hardening/features/PREDICTIONS-row4-2026-11-18.md` and its plants
  `kernel/hardening/features/plants4/`, the fpenv job's gate `kernel/runtime/check_fpenv.py` and its self-test
  `kernel/runtime/test_fpenv.c`, the boundary map `BOUNDARIES.md` and each `kernel/coq/<folder>/FROZEN.txt` (ruling
  S282-3 (b)), every file under `kernel/longgate/`, and, when there are any, every `*.py` file at the repository's top
  and every file under `.github/actions/`. The tree they judge is bound through the inventory's digest, the import's
  records through the manifests check. Does not show: that the judge is right (that is the owner's review); a change
  to a file outside that list, such as `mk_fpenv.c` and `mk_fpenv.h`, the subject the fpenv job judges; a rewrite of
  an import manifest together with its sha256 in `PROVENANCE.md`; a run whose commit also edits the
  judge's code (a push or a pull request: each runs its own commit's `judge_digest.py` and workflows), which can print
  any digest.
- **Read audit** (`tools/ci/read_audit.py`). Shows: in that run no Python process of a test or a feature row read a
  file of the checkout that nothing binds (step 7 above says what binds a file); a test added later that reads a new
  file fails there until the file is bound. Does not show: what a program that is not Python reads; a read of a file
  opened relative to a folder's descriptor; a process that sets out to evade the hook. No check inside the watched
  processes can be sound against that last one: the barrier is the review of the tests, judge files all, that
  `MK_ANCHOR_CI` forces.
- **The image's Dockerfile** (the image job's step "Say what the image holds; its base is the digest the Dockerfile
  pins"). Shows: the base image the build used is the digest `ci/mathkernel/Dockerfile` pins in its one `FROM` line,
  and the file holds none of the forms that could hide a second `FROM` from the count, such as a byte outside
  printable ASCII or a parser directive (the step's comments list them). `test_workflow_guards.py` runs the step's
  shell on the tree's Dockerfile and on each refused form. Does not show: that Docker and BuildKit read the file as
  the count does (ARGUED from BuildKit's Dockerfile parser as a review remembered it, its source not read; no Docker
  was run to check it); another image or file a build reads without a `FROM` line (`COPY --from=<image>`, a
  `RUN --mount` from an image, `ADD` of a URL), which does not change the base and which the toolchain check binds
  only as far as the probe names what it reads.
- **Toolchain** (`tools/ci/toolchain_probe.sh` and `tools/ci/check_toolchain.py`), in the image job and again in each
  gate job. Shows: the image's opam switch export, `coqc`, `coqchk` and `python3` have the recorded sha256; its Coq
  and Python version lines are the recorded ones; every recorded opam package is installed at its version, and no
  other is, apart from the compiler's three `base-*` packages, allowed by name. The probe also prints, last, values it
  records and the check does not compare (`coqc -where`, `coqchk`'s bytecode default, `COQPATH`, `COQLIB`,
  `OCAMLPATH` and `OCAMLRUNPARAM`); a value holding a line feed, which would print lines the check reads as keys, is
  printed as `failed`. Does not show: what the probe does not
  name (the other apt packages, the C compiler, `libgmp`; the Coq libraries are compared one by one by the gate-log
  check);
  that the recorded values are right: they are what four CI image builds printed and agreed on.
- **Feature row 4** (`kernel/hardening/features/feature_row4.py`). Shows: a scanned file holds no character outside
  printable ASCII (tab, line feed, carriage return and form feed allowed), comments and strings included; outside
  these it holds none of the words and forms that the script's header lists: what feature row 3 refuses and further
  spellings of it, more ways to assume something or to enter Program mode, any `Module` command but a plain one, any
  `From` but `From <name> Require`, and the commands that load a source file or a plugin by name, change the load path
  or the working folder, load or write a saved state, or write files. `Require` stays allowed: it loads compiled
  libraries, which the gate-log check compares one by one, and the plugins they declare, which are the image's. With a
  freeze list, the bytes scanned are the listed ones. Does not show: a construct that a tactic, a notation or a
  library builds without one of these words; that the refused spellings are all that Coq 8.20 accepts (ARGUED from the
  reference manual as remembered, not checked). Both rows allow by design `vm_compute` (reported; `BOUNDARIES.md`, row
  B001, says how `coqchk` treats it), plain inductive, variant, record, structure and class declarations, and the
  names of the library's axioms, whose use Print Assumptions shows in the gate's own row. The words are refused as
  names too, and a letter outside ASCII in a comment too: over-refusals, none in the files the freeze lists name.
- **Gate log** (`tools/ci/check_gate_log.py`), in each gate job, on the console `tee` wrote. Shows: one complete
  `--recheck` run of the anchored folder by the tree's own gate script, every gate row ok, and the verdict
  `<NAME> GATE4 HELD: n of n` (`GATE5` in the `noaxiom` tier). **CI confirms 0**: the closure row says
  `0 from the log, N checked in this run`, and the console holds exactly N library lines, each `exit 0 clean`, so no
  library is believed from an earlier run's log. **Compatibility**: each library's sha256 equals its line in
  `kernel/coq/EXPECTED-CI-LIBRARIES.txt` (321 libraries: 309 recorded from four CI image builds that agreed, each of
  the others from one build; the file's head names the runs), every difference listed. The identity row reports as
  many axioms as the folder's expected list (`kernel/coq/gate/expected-pa-<tier>.txt`) holds. **Completeness**: every
  file of the folder's `gate.json`, `Identity` included, is a module of the gate's `Closure.out`, except the modules a
  list in the check names (now `ieee64`'s `P32_IEEE_Check` and `EXP32_IEEE_Check` and `dxsqrt32`'s
  `DXSQRT32_ModelCheck`, which their identities do not load), each of which the gate log must show compiled (ruling
  RD-2 (a)); and the closure's outside libraries are exactly the libraries checked. **Refusals**: for each planted copy
  of each `gate.json`, `kernel/coq/PLANT-REASONS.tsv` has one line: what the gate prints when it refuses the copy, and
  the reason in plain words. The gate accepts a refusal when a named text stands somewhere in coqc's output, or in the
  answer of the reader of its assumptions; the check compares the 170 characters that the gate prints of it with the
  list. A copy without a line, a line without a copy, another printed end, or a reason that is missing, shorter than
  five words or still open fails the check, which names the copy or the line. Each job reads the whole list, so a
  line that is malformed or out of order, or a reason that is missing, too short or still open, fails the job of every
  folder; a folder's copies and printed ends are held in its own job only. Does not show: that a reason is right (no
  program compares it with the printed end); what the gate leaves out of a refusal; that a folder has
  plants, or that the gate's row count is the one `THEOREMS.md` gives (a person compares them, see "What to keep from
  each run"); that the console is a real run's (in CI it reads the file `tee` wrote in the same job); that the
  expected libraries are right: agreement between builds is not soundness.
- **Run record** (`tools/ci/run_record.py`). Shows: HEAD is `GITHUB_SHA` and no tracked file differs from it; the
  commit's tree, its `kernel/coq` tree and the workflow's blob; the sha256 of the folder's freeze list is the anchor;
  the gate's log names this checkout's gate script (by the sha256 it prints), this folder and this freeze list; the
  job's inventory, judge (given an expected digest equal to its own: in the workflow, the value of `MK_ANCHOR_CI`) and
  toolchain checks held; the gate-log check named this folder, anchor and log. Does not show: that the gate held (the
  verdict job judges the verdict lines the record carries); that the log is a real run's (in CI it reads the file
  `tee` wrote in the same job).
- **Verdict** (`tools/ci/verify_records.py`, job `MathKernel verdict`). Shows: every other job of the run succeeded,
  as `needs.<job>.result` says; each fpenv leg and each sweep leg held, by the evidence it kept (its leg, its attempt
  and its HELD n of n line, each downloaded by its exact name); there is one run record per gated folder of the
  inventory, none missing, extra or twice; all name one commit, tree, workflow, run, attempt, image, toolchain,
  inventory and judge, equal to the run's inventory, judge and toolchain JSON; each record's anchor is the sha256 of
  its folder's freeze list; each gate held n of n and each gate-log check held 16 of 16, the number of rows
  `check_gate_log.py` prints. So no gate, fpenv or sweep leg rests on how GitHub combines a matrix job's legs into the
  one result the verdict reads, which GitHub's documentation does not state (a failed leg makes it `failure`: ARGUED).
  The two dxmc legs do rest on it: they keep no evidence. Does not show: that a variable holds the right value (the
  owner's act); anything the records and the evidence do not hold.

### MK_ANCHOR_CI

`MK_ANCHOR_CI` is a repository Actions variable beside the folder anchors: the CI judge digest of the reviewed tree.
`integrity.yml`, `mathkernel-linux.yml` and the long gate give it to the judge and fail when it is missing or differs.
The failing row prints the
digest the tree has (`... after review the owner sets MK_ANCHOR_CI to <hex>`; when the variable is missing, it says
so first). To set it, review the
judge's files at the commit, compute the digest on a checkout of that commit:

    python3 -B tools/ci/judge_digest.py --root .

and, when its verdict is HELD, set the variable to the `CI JUDGE DIGEST` it prints. The judge reads bytes, so the same
files give the same digest on Linux and on Windows (ARGUED from the code). A change to any judge
file, or to what the inventory finds (a gated folder, its files, plants, freeze list or identity names, a copy,
`kernel/coq/gate/`), moves the digest, and those workflows stay red until the owner sets the new value, while the
judge that runs is the reviewed one: each run takes `tools/ci/judge_digest.py` and the workflows from the commit it
judges, so a change that also edits them can print any digest (the CI judge's "Does not show" above). As with the
folder anchors, a run appears to read the variables when it is created (ARGUED, see "The first runs"): after setting
one, start a new run or re-run all its jobs. For a pull request the run judges GitHub's merge commit, so the digest
the failing row prints is that commit's. One variable serves every branch: setting it for a branch that changes a
judge file turns `main` red until that branch is merged, and the pushes of other branches red until they hold the merged
`main`.

### The checks to require

`MathKernel verdict` and `Integrity (no Coq)`. `docs/engineering/BRANCH-PROTECTION.md` says how to require them, and
what that does not close.

### Re-runs and artifacts

Every artifact's name ends with its run attempt: `inventory-attempt<N>`, `toolchain-attempt<N>`,
`fpenv-<runner>-attempt<N>`, `sweep-<runner>-attempt<N>`, `sweep-console-<runner>-attempt<N>`,
`run-record-<folder>-attempt<N>`, `gate-evidence-<folder>-attempt<N>`, `examples-console-attempt<N>`,
`run-summary-attempt<N>`. The verdict job
reads its own attempt's only. Re-run all jobs: after a re-run of only the failed jobs, the other jobs' artifacts keep
the earlier attempt's name, and the verdict fails (ARGUED from the artifact names and GitHub's documentation of
re-runs). `integrity.yml`, `mathkernel-linux.yml` and `drift.yml` each cancel a run of their own on the same ref when
a newer one starts, `main` included: a `main` commit followed within a run's time by another has no complete run of
its own. Its verdict, kept by `always()`, fails; if every other job had already succeeded, it may even read green with
no run record read (ARGUED).

### When the image or a library changes

The image is cached under the Dockerfile's hash, so a changed Dockerfile builds a new image. GitHub also removes a
cached image that no run has read for seven days (its default) and evicts the least recently read entries when the
repository's caches exceed their size limit, so the first run after a quiet week, or after the cache filled, builds
the image again (READ, GitHub's dependency-caching documentation). Its toolchain is then
compared with `ci/mathkernel/EXPECTED-TOOLCHAIN.txt`, and its libraries, in every gate, with
`kernel/coq/EXPECTED-CI-LIBRARIES.txt`. A difference fails the job: a review event, not an error to silence. After
review the new values enter those files, which are judge files, so `MK_ANCHOR_CI` changes with them. Another version
of Coq or of a library can also change what coqc prints about a planted copy: row 16 of the gate-log check then fails
and prints the new text beside the one of `kernel/coq/PLANT-REASONS.tsv`, a judge file too. The new text enters that
list only after the copy's reason was read against it. A new copy, or a new gated folder, brings its lines of that list
with it, the printed ends read from a run of the folder's gate. The Dockerfile pins its base image by digest and names
two opam packages on its install line, `coq.8.20.1` and `coq-flocq.4.2.1`, as
in the four builds the records come from; it names no dependency, because opam would make a named package a root of
the switch and change the switch export the record holds. The dependencies are held by the record instead: it lists
every opam package those builds installed, at its version, apart from the compiler's three base-* packages, which the
check allows by name at version "base", so one that drifts fails the toolchain check. A changed
Dockerfile still builds a new image on its first run, and the apt packages are not pinned, so a rebuild after an
Ubuntu update can change the sha256 of `python3`, or of `coqc` and `coqchk`, which are compiled with the archive's
compiler (ARGUED, NOT MEASURED): a review event, not a false pass.

### Rehearsed locally

<details>
<summary>The rehearsal of 2026-11-18 to 2026-11-21 on one Windows host, before these workflows ran on GitHub</summary>

On one x86-64 Windows host with Python 3.14 and Git Bash, 2026-11-18 to 2026-11-21 (UTC), on the tree as proposed
after eight reviews, and where said after the ninth, tenth and eleventh (their new refusals, plants, mutants and
wording; the workflow emulation below was not run on those trees). MEASURED there; not on GitHub, not on Linux, not
with Python 3.12:

- `tools/ci/inventory.py`: `INVENTORY HELD: 148 of 148 rows`; for each of the 13 folders the number of files it finds
  the gate requires equals the "N required" that `gate4.py` printed for that folder in CI run 44223174587. Its
  statement-names row read every sentence of the 13 statement files (230 sentences, 201 names; `FMAX32` the one name in
  two of them), each of them printable ASCII outside its comments and strings; `THEOREMS.md` (71 lines) and `ANCHORS.md`
  are in the Markdown subset it reads. `tools/ci/judge_digest.py`: `CI JUDGE HELD: 20 of 20 rows` (243 judge files), and
  21 of 21 given its own digest as `MK_ANCHOR_CI`; given an empty value it failed and printed the value to set.
- `tools/ci/check_toolchain.py` on lines in the probe's form derived from what CI run 44223174587's image job printed
  (the record-only keys, which that job did not print, filled with a placeholder): `TOOLCHAIN HELD: 9 of 9 rows`.
- Feature rows 3 and 4 on all 19 freeze lists (13 gated folders, 6 copies): each held.
- `tools/ci/check_gate_log.py` on the 13 saved gate logs of CI run 44223174587, against this tree: rows 1 to 13 ok for
  each. Rows 14 and 15 read the `out4/Closure.out` that a gate writes, which this tree does not hold, and failed there
  as designed.
- `tools/ci/tests/run_all.py` in its CI form (nothing from outside the tree, `PYTHONSAFEPATH=1`): `CI TESTS FAILED: 1 of
  11 rows`. Every case held as predicted (`check_gate_log --repo-data` 79 of 79 cases, `check_toolchain --repo-data` 33
  of 33, `feature_row4` 186 of 186, `inventory` 265 of 265, `judge_digest` 79 of 79, `read_audit` 60 of 60, `records` 92
  of 92, `safepath` 10 of 10, `usage` 23 of 23, `workflow_guards` 133 of 136) but three workflow-guard cases whose
  planted value ends in a carriage return: Git Bash drops that character before the guard sees it, as the test's probe
  reported, while bash on Linux keeps it (NOT MEASURED here). In the local form, given the saved logs as well: `CI TESTS
  HELD: 13 of 13 rows` (the saved-log modes: `check_gate_log` 79 of 79, `check_toolchain` 33 of 33; `workflow_guards
  --local` 133 of 133, those three cases printed NOT RUN with that reason).
- Time, measured after the eighth review on that host alone (nothing else of this work running but a poll of the
  process list every 20 seconds during the audit), the two runs one after the other as the integrity job runs them:
  `run_all.py` in its CI form took 22 minutes 13 seconds (its slowest test, `test_inventory.py`, 16 minutes 48
  seconds, against the limit of 60 minutes a test), then `tools/ci/read_audit.py` 26 minutes 18 seconds (its longest
  run, the tests under its hook, about 26 minutes against its limit of 90 minutes a run; `test_inventory.py` about 20
  of them, by the poll, against the same 60 minutes a test: a margin of about 40), 48 minutes 31 seconds together
  against the integrity job's limit of 150 minutes, which also holds its shorter steps: margins of about 40, 43, 64
  and 101 minutes. On that host under heavy outside load the slowest test ran past 59 minutes under the hook. GitHub's
  runner: NOT MEASURED; its first run's step times are the measurement, and a slower runner narrows these margins.
- `tools/ci/read_audit.py` on this tree (the tests in their CI form and the 38 feature-row runs, under its hook): `READ
  AUDIT HELD: 3 of 3 rows`. The runs read 805 files inside the tree: 243 judge files, 416 freeze lists and files they
  list, 140 files the import's manifests name (Verðandi's records and notes beside its copies, `README.md`,
  `kernel/coq/ieee64/gate_ieee64.py`), 6 absent or in a temporary folder; and, as a copy's source, 47 folders. Of the
  183446 links, removals and moves they logged, none was of a file inside the tree outside a run's temporary folder.
  Every Python process the runs started outside a run's temporary folder ran under the hook (875 process starts were
  logged by process id and run; the count varies with process-id reuse). Of the 1716 starts the hook logged (5 of them
  changes to the environment, `os.putenv` and `os.unsetenv` in the read audit's own planted trees, logged as starts it
  cannot judge), 1536 were given the hook's environment: 859 Python processes and 677 runs of `git`, `bash` and `sh`,
  each in a run's temporary folder (no program that is not Python was started outside one); the other 180, in a run's
  temporary folder without it (the read audit's own planted trees and one probe), are not judged, nor are the 8
  imports and starts its planted trees make there that it cannot judge.
- The cases added after each review were written down before their first run, and each new check was seen to matter:
  with the check taken out, its test failed the cases expected of it and no other case it ran (after the sixth and
  seventh reviews the inventory's and the read audit's tests ran only that round's cases under each mutant; after the
  eighth, each mutant ran its whole test, every case of every round, the image step's two mutants run with `--local`,
  without the three carriage-return cases this host cannot run). After the first review: the checker as it
  was stops with a traceback on the two new gate-log plants; a feature row 4 that no longer refuses `Context`, an
  inventory without its new required-entries check and a judge that ignores `"held"` each turn their tests red. After
  the second review: an inventory without its stray-line checks, its statement-names row, its plain-file test and its
  case-folding comparison; a judge without its three new groups; run records that read a gate log's byte-order mark and
  timestamps as before, or take a folder name that starts with a digit; a gate-log check that takes a folder name in
  capitals; and a matrix step without its one-line guard, with one exception: without that guard, a matrix holding a
  carriage return after its first character was expected to fail its case, and the case held, because the matrix's
  pattern refuses that value too and its message holds the words the case checked (two cases added after the third
  review check the guard's own words, and do fail without it). After the third review: the statement-names row as it was
  (37 plants of other defining commands, constructors, fields, second names, unread commands and unparsable sentences
  pass it), the tables read as before (7 plants), listed paths read without their exact spelling (2 plants, on Windows:
  on Linux those paths are absent anyway), feature row 4 without its five new refusals (29 plants), the scripts' parsers
  taking `--help` and abbreviations (10 usage cases), run records accepting a log check of another row count (2), the
  toolchain check taking an expected file with no key (1), the verdict's fpenv step and the fpenv leg's own check
  accepting anything (7 and 3), the read audit without its reads row or its process check (3 and 2), and the
  `ANCHORS.md` step with its earlier reader (4). After the fourth review: the statement-names row splitting words as
  before (2 plants of a constructor's bar or a field's semicolon glued to a symbol) and without its printable-ASCII rule
  (1), the proved table found as before (3) or without its indented reading (1), the Successors heading counted at one
  level only (2), feature row 4 without its module type and functor refusal (10), and the read audit's hook taking a
  process given no environment as keeping the hook (1), judging a Python run by its first argument only (1), reading
  options as before (2), seeing `subprocess.Popen` only (2), and the read audit taking any JSON object as the inventory
  (4) or abbreviated options (1 usage case). One more, the read audit matching a run's first process by its process id
  alone, failed no case: on these plants it is an equivalent mutant, since none makes the system reuse a process id.
  After the fifth review: feature row 4 with the fourth round's module pattern (10 plants) or without its character rule
  (9), its file, load-path and plugin words (17) or its Class count (1); its test without its count of each predictions
  file's cases (a file whose P1 heading is misspelled then goes unseen); the inventory without its block-quote and
  list-item rule (5), its delimiter rows read at any indent (2), its heading text read as GitHub shows it (3), its check
  of successor-shaped tables (1), its header cells read as GitHub shows them (2) or its refusal of a folder named `ci`
  (1); the read audit's hook taking its folder anywhere on `PYTHONPATH` (1), not logging `os.putenv` and `os.unsetenv`
  (2), judging a shell given a command as any program (2), splitting a Windows command line as before (1), taking every
  temporary folder logged as new (1), keeping a long-path prefix (1), not resolving a path (1) or not judging
  `PYTHONHOME` (1); and the build step's base grep as before (3 build cases). Two of the read audit's are equivalent on
  Linux, where a command line is a list and `realpath` reads a leading "//" as "/". After the sixth review: the
  inventory without its Markdown subset's rule on characters (6 plants), on a heading's or a header's characters (4), on
  text beside a name (3), on the tables of `THEOREMS.md` (2), on HTML (7) or on list items (2), reading headings at
  three spaces of indent at most (2), or comparing its output paths as before (1); the read audit's hook with one busy
  flag for every thread (1: its plant holds one thread inside the hook while another reads, and in 20 runs each the
  shared flag missed that read every time and the fixed hook never), not logging a copy's source (2), reading its folder
  at each start (1), taking a logged folder that holds the tree as new (1), not logging links (2), removals (3), moves
  (1), an import of `multiprocessing` (1), forks (2) or an unpaired `_winapi.CreateProcess` (1); feature row 4 without
  its `From` rule (3), its new file commands (3) or its list-line rule (4); the image step's `FROM` count as before (4),
  or without its directive (1) or continuation (2) refusal; and the judge and the run records comparing an output path
  with a long-path prefix as before (1 each). One more, the hook without `shutil.rmtree`'s own event, failed no case: an
  equivalent mutant on these plants, declared before its run (the folder's last removal is logged too); three of these
  are equivalent on Linux (the copy and the two output paths: there `shutil.copy2` and `copytree` open their sources,
  and `realpath` reads a leading "//" as "/"), and one fails one case fewer there (the links: a read through a symbolic
  link is refused by its resolved path). After the seventh review: the inventory without its folding of look-alike
  headers and headings (4 plants), without its backslash rule (3), its rule of a backtick run left open on its line
  (1), its rule of a code span holding a `|` (1) or its character rule (5), or comparing its output paths as before
  (1); the judge and the run records resolving an output path as before (1 each); the read audit without its rule of a
  program that is not Python (1); and the image step without its byte rule (3), its first-line rule (2), its directive
  rule on every line (2) or its continuation rule for a comment or a blank line (2). The inventory without its
  code-fence rule failed one plant, not the four expected: a fence of three backticks is also a backtick run left open
  on its line, which the backtick rule refuses too; without both rules, all four and the plant of a code span across
  lines failed, as a second run, written down before it ran, expected. The three output-path mutants are equivalent on
  Linux, where there is no volume path. After the eighth review, each mutant running its whole test: the inventory
  without its rule of a `#` that can open a heading outside a top-level heading's line (5 plants), its rule of `[`
  (6), its fence after list markers (2), its junction test (2), its refusal of a linked folder (2), its test of two
  output paths that are one file (1) or its refusal of an output with another name (1); the judge without its refusal
  of a `--json` file with another name (1); the read audit's output guard as before (2); the run records' walk without
  its junction test (2); the toolchain probe printing a value with a line feed as it is (2: the probe case and its
  plant); and the image step's `FROM` count as before (3) or its byte rule without `-a` (1). Each failed exactly the
  cases written down and no other case of any round (the image step's two mutants without the three carriage-return
  cases this host cannot run); two are equivalent on Linux, where the plants are symbolic links,
  refused before too (the inventory's and the run records' junction tests). After the ninth, tenth and eleventh
  reviews, each mutant running its whole test: the inventory without its rule of a line of `=`, or of `-` with a colon
  allowed at either end, under a line that is not blank (11 plants: setext headings after an earlier underline, after
  a block start indented four spaces, starting on a list item's line and with trailing blanks; a setext heading and a
  `-` underline in `ANCHORS.md`; a table without pipes in both files), the inventory with that rule's pattern lacking
  the colon at the end of a `-` line (1: a table without pipes whose delimiter row is `-:`), the inventory with that
  rule reading a line of any white space as blank (1: a line of U+00A0 only above an underline, which then fails the
  Markdown subset row only, for its character), the read audit without its refusal of an existing `--json` file with
  another name (1, its message showing the file written through its other name) and the run records' walk without its
  record of a folder it cannot list (1). Each failed exactly the cases written down and no other case; the inventory's
  first such run, after the ninth, also failed its predictions row, since a decoy had been written under a plant's
  prefix, and the decoy was renamed before any run on the honest tree had a result (a stopped run had started the
  tests there; none was kept). On the first run of the old inventory
  test against the new `#` rule one frozen plant, a lone carriage return before a Successors heading, also failed the
  successor row; the rule now leaves out a line the character rule refuses, and the plant held as first predicted.
  On the first run after the fifth review one earlier inventory plant, a tree
  with nothing in it, also failed the new block-quote row; that row is now not printed when `THEOREMS.md` cannot be
  read, and the plant held as first predicted. On the first runs after the second review, which this host cut short part
  way through the inventory test (it stopped starting processes), two earlier inventory plants also failed the new
  statement-names row, which then read its statement files from `THEOREMS.md`; the row now finds them from the gated
  folders, and both plants held as first predicted. On the first run after the third review one case of the read audit's
  test missed its prediction: a Python process started with `-I` was not seen as one, because Windows hands the hook a
  command line as one string; the hook now splits it, and the case held on its next run.
- The two workflows' steps, run in order by Git Bash in a scratch git repository holding a copy of the tree's
  workflows, tools, `ci/`, `kernel/` and Verðandi's copies, with the actions emulated, `docker` replaced by a
  stand-in that replays CI run 44223174587's gate consoles and writes a `Closure.out` built from each, and the fpenv
  job's two legs run with stand-ins for their compilers and check. On the tree as first proposed, after the first
  review and after each later one up to the eighth but the fifth and the seventh (whose changes to the workflows,
  the build step's
  base grep and the image step's checks of the Dockerfile, with their comments, `test_workflow_guards.py` runs), the
  honest run was green
  through `MathKernel verdict` (`RUN RECORDS HELD: 11 of 11 rows` over 13 records; on the later trees each gate's
  evidence also held its `Closure.out`, and on the last four each
  fpenv leg kept its evidence and the verdict read both), and every planted run failed at exactly the steps predicted
  for it before it first ran: a missing `MK_ANCHOR_CI`, a wrong folder anchor, a gate loading another image id, a
  base image other than the pinned one, another `coqc` hash in the gate jobs, a console saying one library came from
  the log, a tracked `.pyc`, a failed fpenv job, a feature-row plant in the integrity workflow, and on the last four
  trees (after the third, fourth, sixth and eighth reviews) an arm64 fpenv leg that failed, the same leg with the
  job's
  combined result read as a success (the verdict
  still fails, at that leg's missing evidence), and a leg whose check printed a FAILED line and exited 0. For two of
  them the first
  prediction missed one step (the verdict job's download of an artifact never uploaded fails too); the corrected
  predictions were written before those runs were made again. The rehearsal also found and fixed four defects of its
  own and of the workflows. On the copy the integrity workflow's manifests step failed, as it needs the whole tree.
  Its other steps held on the tree after the first review (its tests `CI TESTS HELD: 8 of 8 rows`); on the later
  trees the tests failed too, only on the carriage-return cases above (`CI TESTS FAILED: 1 of 9 rows`, then `1 of 11
  rows`), so that scenario missed its prediction, written for the first tree, which named the manifests step only;
  after the third, fourth and sixth reviews its read-audit step held; after the eighth, the rehearsal's own limit of
  one hour
  a step cut that step twice while other work shared the host, and the read audit, run directly on that tree, held
  (above). Not run there: GitHub, the actions themselves, docker, the image's build, opam, Coq, the fpenv job's own
  check.

</details>

## The anchors (the owner's act)

The anchor is what binds a gate to the owner's record of a folder: the gate compares the sha256 of the folder's freeze
list with the anchor it is given, so a change that rewrites both a folder's sources and its freeze list fails. The
anchor must therefore come from outside the checkout the job judges. Each job refuses to start its gate when its
variable is missing or is not exactly 64 lower-case hex digits; nothing in the workflow computes an anchor.

In the repository's Settings, under Secrets and variables, Actions, Variables, set one variable per folder, named
`MK_ANCHOR_<FOLDER>` in capitals (`MK_ANCHOR_F32` for `f32`), each holding the owner's own sha256 of that folder's
freeze list, `kernel/coq/<folder>/FROZEN4.txt` or, in the `noaxiom` tier, `FROZEN5.txt`, in lower case, computed by
the owner from a copy the owner holds, for example in PowerShell from that copy's root:

    (Get-FileHash kernel\coq\f32\FROZEN4.txt -Algorithm SHA256).Hash.ToLower()

or with `sha256sum kernel/coq/f32/FROZEN4.txt`. A variable, once set,
is what later commits are judged against until the owner changes it.

The binding holds only while the code that applies it is the reviewed code: the workflow file and the gate scripts in
`kernel/coq/gate/` are taken from the commit being judged, so a change that also edits one of them can
weaken the check. A change to `.github/workflows/` or `kernel/coq/gate/` is read before its green run counts.

## What a green run shows, and what it does not

A green `gate` job shows that its folder's gate held on a GitHub-hosted Ubuntu 24.04 runner, with Coq and Flocq built
from opam, against the owner's anchor, provided the workflow file and the gate script at that commit are the reviewed
ones: a second machine, a second operating system on that machine, and a second build of the tools, beside the records
of the authors' host. It is MEASURED evidence of that run.

A green run does not show:

- anything beyond what the statements say (`BOUNDARIES.md` says where each stops);
- that the runner, GitHub Actions, opam, OCaml, Coq, Flocq or the processor are correct;
- that compiled code computes what a statement says, or gives the same bits on two machines. The sweep job runs the C
  of `floor32` and `ceil32` on every input, the dxmc job that of `dxsqrt32` on a list of cases, that of `crql.h` on a
  sample and the printed texts of `sf64c` and `mulhi128` on some inputs; no other gated function's code is run;
- that CRQ_CLEAR, on which `sincos32c` and `sincos32j` rest, holds at this commit. Only the long gate checks it. It is
  started by hand, and nothing says when its last run is older than a change in `kernel/longgate/` or in the 16 files of
  `kernel/coq/sincos32c/` that it compiles;
- that the Coq files of `kernel/hardening/features/` and `kernel/records/rayline7/` compile: no workflow compiles them;
- that a change to a file outside the judge's list and the freeze lists was reviewed: `tools/check_manifests.py` holds
  such a file to the last table row of `CHANGES-AFTER-IMPORT.md` that names it, so a change to both passes;
- that Ørlǫg's or Verðandi's own checks hold: no workflow here runs them.

## Rehearsed locally

<details>
<summary>The rehearsal of 2026-11-17 on one Windows host, before the workflows were proposed</summary>

Before the workflows were proposed, some of their commands were run on the published tree (main d7732b0d) on one
x86-64 Windows host, 2026-11-17: `tools/check_manifests.py`; `feature_row3.py` and each folder's `gate4.py`, one
folder at a time on a copy of `kernel/`, `--network none`, in a Debian image with Coq 8.20.1 and Flocq 4.2.1 from
Debian's packages; and `check_fpenv.py` with clang only. Not run there: the image's build (docker and opam), anything
with GCC, anything on Linux outside a container, anything on arm64. Twelve folders ran without an anchor, so each gate
counts one row fewer than `THEOREMS.md`, whose counts are anchored runs (the row comparing the anchor is counted only
when an anchor is given); `sincos32z` ran with the owner's anchor.

| Folder | Feature row, then gate | Folder | Feature row, then gate |
|---|---|---|---|
| f32 | HELD, 19 of 19 | sin32 | HELD, 74 of 74 |
| p32 | HELD, 34 of 34 | cos32 | HELD, 102 of 102 |
| p32r | HELD, 40 of 40 | sincos32 | HELD, 133 of 133 |
| exp32 | HELD, 46 of 46 | log32 | HELD, 72 of 72 |
| exp32r | HELD, 53 of 53 | sincos32i | HELD, 289 of 289 |
| ieee64 | HELD, 147 of 147 | sincos32z | HELD, 288 of 288 (anchored) |
| compose | HELD, 144 of 144 | | |

On the same host, on the tree as proposed: `tools/check_manifests.py`, MANIFESTS RECONCILED 8 of 8 rows;
`kernel/runtime/check_fpenv.py` with clang 22.1.8, FPENV CHECK HELD 13 of 13 rows. A rehearsal on one host is not a
run on GitHub: another image, another build of Coq and Flocq, another machine.

</details>

## The first runs (2026-11-18 UTC)

<details>
<summary>What the first runs printed, at both attempts</summary>

On commit 01c174bda7ff2a2771ea3a412f8eda1806870dbe, the head of pull request #1 (the pull request's runs checked out
GitHub's merge commit 6c362ac6, whose tree c69f62bd is the same; read through GitHub's API). MEASURED, read from the
jobs' logs:

- Integrity, runs 44211905905 (pull request) and 44211854876 (push): MANIFESTS RECONCILED 8 of 8 rows; the feature
  row held on all 13 freeze lists.
- MathKernel on Linux, runs 44211905832 (pull request) and 44211854754 (push). First attempt of each: both `fpenv`
  jobs and the image green; all 13 gate jobs refused at their first step with the missing-anchor line (exit 2).
  The anchor variables were set 13 to 48 seconds after these runs were created, and the gate jobs, starting 7 to 9
  minutes later, still saw none, so an attempt appears to read the variables when it is created (ARGUED; GitHub
  does not document it). Second attempt of each (a re-run of the failed jobs, which saw the variables): all 13 gates
  held, each printing its anchor and passing the anchored row, with `THEOREMS.md`'s counts: f32 20, p32 35, p32r 41,
  exp32 47, exp32r 54, ieee64 148, sin32 75, cos32 103, sincos32 134, log32 73, sincos32i 290, sincos32z 288,
  compose 145.
- `fpenv`: x86-64 with GCC 13.3.0 and clang 18.1.3, 26 of 26 rows; arm64, 21 of 21. GCC refused the ISO C99
  contraction build at compile time; clang's was reported by the run-time canary.
- The image was built twice, once per cache scope (ids 6c7f6ead... and 383301de...), from the same base
  (`ubuntu:24.04@sha256:73b999393d07f2bf65a40373778a44dc9a6d54ad7718d29247d8ff9413c4d6a8`, read from the build
  output; the job's own `base image:` line printed nothing, the inspected image not being in Docker's local store).
  Nothing else the two builds printed differs: the switch export (9016502d...), `coqc`, `coqchk` and `python3`
  (966d4693..., 72a15917..., e50d468e...), and the opam and apt package lists. Their ids differ, so some bytes of the
  two images do. Coq 8.20.1, Flocq 4.2.1, OCaml 4.14.2; the Flocq smoke test passed.

The jobs ran on GitHub-hosted runners, one per job, with GitHub's runner images (x86-64 20261111.370.1 and
20261111.127.1, arm64 20261111.182.1). What a green run shows and does not show is the section "What a green run
shows, and what it does not".

</details>

## What to keep from each run

The commit, the run's id, the image job's printed digest, id, switch and hashes, each gate job's image id, and from
each gate its anchored row (`freeze list is the anchored one ... ok ANCHOR <16 digits>`) and last line
(`<NAME> GATE4 HELD: n of n [anchor ...]`, or `GATE5`, n equal to `THEOREMS.md`'s count). GitHub keeps the logs for a
limited time; a run that is to be cited is saved with them. A run of the hardened workflows that is to be cited is
saved with its `run-summary-attempt<N>`, `run-record-<folder>-attempt<N>`, `gate-evidence-<folder>-attempt<N>`,
`fpenv-<runner>-attempt<N>`, `sweep-<runner>-attempt<N>` and `sweep-console-<runner>-attempt<N>` artifacts, because
GitHub deletes a
repository's workflow runs, logs and artifacts when its retention period ends (90 days by default). That period
covered artifacts and logs; from 1 October 2026 it covers checks, workflow runs and commit statuses too (READ by a
review of this file, in GitHub's documentation of a repository's Actions settings:
<https://docs.github.com/en/repositories/managing-your-repositorys-settings-and-features/enabling-features-for-your-repository/managing-github-actions-settings-for-a-repository>).
