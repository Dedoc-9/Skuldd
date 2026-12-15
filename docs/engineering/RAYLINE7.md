<!-- SPDX-License-Identifier: AGPL-3.0-only -->
# RAYLINE7: tables of three rays on the pairs of n things, over F_7 with its cubes divided out

The conclusion of the work on `kernel/coq/rayline7`, `kernel/coq/rayline7s` and `kernel/coq/rayline7w`, written by the
assistant on 2026-12-14 (UTC) under the owner's rulings RL-1 (b), RL-2 (c), RL-4 (a), RL-5 (a), RL-6 (b), RL-7 (a),
LQ-5 (a) and LQ-6 (b) (adopted by the owner's representation). It is read with `THEOREMS.md`, which lists what is
proved and each folder gate's verdict, and with `BOUNDARIES.md`, rows B124 to B127. Every claim below carries its
grade: PROVEN (a theorem, checked), MEASURED (a run produced it), READ (read in a file), ARGUED (an inference),
DECLARED (the authors' word), NOT_MEASURED.

## What is proved

Three statements, each in its own folder of `kernel/coq/`, each proved by a closing theorem that the folder's
`Identity.v` types by the statement, in Coq 8.20.1, on no axiom at all (PROVEN; each gate's Print Assumptions row
reads exactly "Closed under the global context"). Read the statement files, not this summary of them.

- `rayline7.RAYLINE7_Statement.RAYLINE7`, proved by `rayline7.Closed.rayline7_holds`:

      Definition RAYLINE7 : Prop := RL7_LIFT /\ RL7_NINE /\ RL7_EIGHT.

  RL7_LIFT: every table that passes the four-point test on n things comes from n points over F_7 or over F_4.
  RL7_NINE: no table on nine things passes. RL7_EIGHT: some table on eight things passes and comes from F_7.
- `rayline7s.RAYLINE7S_Statement.RAYLINE7S`, proved by `rayline7s.ClosedS.rayline7s_holds`:

      Definition RAYLINE7S : Prop := RL7_SOUND7 /\ RL7_SOUND4 /\ RL7_EXACT.

  A table from points over F_7 passes; one from points over F_4 passes; so a table passes exactly when it comes from
  F_7 or F_4.
- `rayline7w.RL7_CODE_Statement.RL7_CODE`, proved by `rayline7w.Closed.rayline7w_holds`:

      Definition RL7_CODE : Prop := RL7W_LIST /\ RL7W_TEST /\ RL7W_POINTS /\ RL7W_DIST.

  A list CODE of 120 different numbers below 3^20; a number below 3^20 stands for a passing table on eight things
  in normal form exactly when it is in CODE; every word of CODE comes from eight points over F_7; any two words of
  CODE differ in at least 8 of their 20 base-3 digits.

The objects: a ray is one of three values, the classes of the nonzero elements of F_7 modulo cubes (written +, -
and |); a table gives a ray to each pair a < b of things; the four-point test asks, of every four things, that the
three products of opposite pairs can be written, as classes, as three elements of F_7 that sum to 0. "Comes from
points" means there are points in the plane over the field whose 2 by 2 determinants have the table's classes.

Their status is **candidate**: proved, and not yet read by the owner as approved. A proof shows that the statement
follows; it does not show that the statement is the right one.

## The proof

- RAYLINE7 (`kernel/coq/rayline7/Rayline7.v`, PROVEN): a table is put in a normal form by rescaling (the class of a
  row and a column can be changed together without changing whether it passes or comes from points); every passing
  table in normal form on k + 3 things is in a list `level k` that Coq computes by growing one thing at a time; for
  every table of every level up to five a witness list of points over F_7 or F_4 is found by computation; level six
  is empty, so no table on nine things passes.
- RAYLINE7S (`kernel/coq/rayline7s/Rayline7s.v`, PROVEN): points give a passing table by an identity of brackets;
  with RL7_LIFT, the equivalence.
- RL7_CODE (`kernel/coq/rayline7w/Rayline7w.v`, PROVEN): from the list to the test, Coq computes the test on each
  of the 120 words. From the test to the list, never by enumerating the 3^20 words: a word below 3^20 stands for a
  table in normal form, so its rows are in `level 5`; Coq computes that every table of level 5 agrees, on the pairs
  of eight things, with the table of a word of CODE; two words below 3^20 whose tables agree there have the same 20
  digits and so are equal. Points and distance are computed over the list and its 7,140 pairs.

`Rayline7.v` defines its five recursive functions (`cfg_of`, `all_rows`, `level`, `ins`, `perms`) with the
standard library's recursors `nat_rect` and `list_rect`, as the kernel's feature rows ask (ruling Q4), not as
pioneer1 wrote them (each a recursive definition of its own). A probe outside the folders compiles both files
and proves by induction that each of the five equals pioneer1's on every argument, on no axiom; one step of
`ins` changed is refused by it (MEASURED, `kernel/records/rayline7/probe/`).

Coq's virtual machine computes the large checks (`vm_compute`); coqchk rechecks them without it, by the kernel's
own conversion (the gate's coqchk rows).

## The gate

Each folder's gate is `gate/gate5.py`, the fifth form of the kernel's folder gate: the fourth form with a tier for
statements that rest on no axiom. Its identity row accepts exactly one line, "Closed under the global context"; its
reader is planted in every run (seven rows: the closed line accepted; an axiom listed, an axiom beside the closed
line, two answers, a tier that expects axioms, an unexpected line and a blank line refused). Its freeze list is
`FROZEN5.txt`, its outputs `out5/`, its verdict line `<NAME> GATE5 HELD` or `FAILED`.

The three gates, each on a copy of the folder tree in the pinned image with no network, each under the sha256 of
its `FROZEN5.txt` given as its anchor, on one host, on 2026-12-14 (UTC) (MEASURED):

- `RAYLINE7 GATE5 HELD: 28 of 28` (360 s), anchor 8c5b67c6214647daf78234bad875c5a48445a1005522fa8d3344f780050d715c;
  plants `lift-no-f4`, `nine-is-eight`, `eight-is-nine` refused.
- `RAYLINE7S GATE5 HELD: 34 of 34` (119 s), anchor 29b44ff3eea1f41d0f2683960be1e93416044edd8a49c871fa9be2714d4531bf;
  plant `exact-no-f4` refused.
- `RAYLINE7W GATE5 HELD: 36 of 36` (324 s), anchor 8b3c90d77cef2f148dc3b1593d7afdd58aeb32d19021ff8680dd72ff25416858;
  plants refused: one number of the list changed (`code-number`, line 54: the four-point test fails on it), the
  distance bound raised to 9 (`dist-nine`, line 96), and the test over words below 3^21 (`test-wide`, line 210: a
  word of the list plus 3^20 passes and is not in the list).

Each plant replaces the statement by a copy that differs in one place and is false; each is refused where the proof
meets the difference. A plant shows the proof is tied to the statement; it does not show the planted statement is
unprovable. In those runs the 182 outside libraries were taken from the library log, not checked; the pilot below
checked them afresh for `rayline7`.

The pilot of RL-7 (a), as CI runs a gate: `rayline7`, the smallest of the three (four sources, no dependency), its
gate with `--recheck` on a copy whose library log was emptied, in one container with a 60-minute limit: `RAYLINE7
GATE5 HELD: 28 of 28`, all 182 outside libraries checked by coqchk -norec in that run (0 from the log), 383 s wall
from the container's clock (MEASURED, one run, this host). The local image
(sha256:e5d68b0139b5e97e0664f6c1f704e9173d8bcaccba4dc213c6437f31e1bb1b03) is not byte-equal to the one CI builds:
the 295 outside libraries a `--recheck` gate of `f32` checks on it all have another sha256 than CI's
`kernel/coq/EXPECTED-CI-LIBRARIES.txt` lists (MEASURED, one host, 2026-12-14). So the gate-log check's row against
CI's library list (`tools/ci/check_gate_log.py`, row 11) is NOT_MEASURED for these logs here; the pull request's own
CI run is the first to exercise it. With `--recheck`, under the CI judge taught the fifth form, `rayline7` held 28
of 28 in 385 s, `rayline7s` 34 of 34 in 145 s and `rayline7w` 36 of 36 in 355 s (MEASURED, one run each, this host).
The toolchain and image values in the local run records are stand-ins (a probe whose `coqc-where`, coqchk default
and four environment values read `stand-in`, an image id and a base image of repeated digits): they exercise the
record's checks and are not measured CI evidence. The local record set holds 4 records (`f32` and the three) of the
27 gated folders, so `tools/ci/verify_records.py` fails its folders row, as it should. The full record set and the
real image are the pull request's own CI run.

## What it does not show

- **The layer from Coq to the law and to C.** The record's law (an Orlog program) and the sweep (a C program)
  compute the same counts and the same 120 words (MEASURED, `kernel/records/rayline7/`). That their steps are the
  statement's definitions is ARGUED (their tables are built from sums in F_7 as the statement's `zero3` is), not
  proved. Coq checks only the statements above.
- **The input class.** The statements are about F_7 with its cubes divided out. Over F_13 with its cubes divided
  out, the same statement is reported to fail (the evidence block below; not stated in Coq). Nothing is stated
  or measured for any other field.
- **The model.** A table is a function on pairs of natural numbers, read only at a < b < n. RL7_CODE's numbering of
  the pairs (the digit of the pair (a, b) is (b-1)(b-2)/2 - 1 + a - 1) is a definition of the statement, not a
  convention of any other source.
- **Trust.** Coq 8.20.1's kernel and coqchk, and the container image the gates ran in (`BOUNDARIES.md` row B001 and
  the image row). Each gate ran on one host.
- **Readers.** RAYLINE7 and RAYLINE7S were read by their author only (pioneer1, Fable 5.2; the owner's decision B
  (b) of 2026-12-13, no second reading for now); RL7_CODE was read by its author (the builder, the assistant, Opus
  5.5) and one reader (the lead, then on Fable 5.2). The owner has not approved them, and no human third party has
  read them.

<details>
<summary>REPORTED: the counts over F_13 with its cubes divided out</summary>

On 5, 6 and 7 things, 15 of 132, 1,947 of 3,042 and 53,532 of 61,692 classes are uncovered. REPORTED: pioneer1's
report, row 9, from one console of one script, with no second implementation; not rerun by the builder, not
carried in `kernel/records/rayline7/`, and not stated in Coq. It shows that the statement is not one for every
field; it does not show these counts are right.

</details>

## Prior art

From one round of eight web searches by pioneer1 (2026-12-13), each paper then checked against its arXiv abstract
page by the lead (2026-12-14); no paper's full text was opened.

- M. Baker and N. Bowler, "Matroids over hyperfields" (arXiv:1601.01204) and "Matroids over partial
  hyperstructures" (arXiv:1709.09707): matroids over hyperfields and, in the second, over tracts, each with
  cryptomorphic axiom systems that include Grassmann-Plücker functions (READ, abstract pages). Every operation these
  statements use (the product of rays, the three-term test, the bracket) is of that kind; in rank 2 every
  Grassmann-Plücker relation is a three-term one (ARGUED).
- M. Baker and O. Lorscheid, "The moduli space of matroids" (arXiv:1809.03542): pastures, and moduli spaces of
  matroids over them (READ, abstract page). "Foundations of matroids I: Matroids without large uniform minors"
  (arXiv:2008.00014): a matroid's foundation classifies its representations up to rescaling equivalence (READ,
  abstract page). With T. Zhang, "Foundations of matroids -- Part 2: Further theory, examples, and computational
  methods" (arXiv:2310.19952): its abstract names U(2,4) and U(2,5), uniform matroids of rank 2, in a minimal list
  of building blocks of foundations (READ, abstract page). The counts in the proof (5, 22, 60, 120, 120, 0 classes
  on 4 to 9 things) are of that kind (ARGUED); no count for F_7 with its cubes divided out is in these abstracts.
- M. Baker and O. Lorscheid, "Lift theorems for representations of matroids over pastures" (arXiv:2107.00981):
  lift theorems for representations over pastures, among them a generalization of Pendavingh and van Zwam's lift
  theorem for partial fields (READ, abstract page). RL7_LIFT is a statement of that form (ARGUED); nothing on
  quotients of finite fields by cubes is in the abstract.
- T. Zhang and J. Chen, "Representing matroids via pasture morphisms" (arXiv:2307.14275): algorithms that compute
  a matroid's foundation and all morphisms between two pastures, used among other things to compute all
  representations of a matroid over a finite field (READ, abstract page). That they would give the same counts is
  ARGUED; nothing was run here.
- No machine-checked statement of this kind (matroids over hyperfields, in Coq, Lean or Isabelle) was found by one
  search, which returned only papers.

What this adds, and only this: the three statements above, PROVEN in Coq 8.20.1 on no axiom, with the 120 words
named and checked in Coq. Whether any of the three is new is NOT_MEASURED: one short round of searches, summaries
only, finds absence in that round and nothing more. The kind of mathematics is known (2016 on); this work does not
found a new kind.
