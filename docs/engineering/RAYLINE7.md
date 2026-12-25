<!-- SPDX-License-Identifier: AGPL-3.0-only -->
# RAYLINE7: tables of three rays on the pairs of n things, over F_7 with its cubes divided out

The conclusion of the work on `kernel/coq/rayline7`, `kernel/coq/rayline7s` and `kernel/coq/rayline7w`, written by the
assistant on 2026-12-14 (UTC) under the owner's rulings RL-1 (b), RL-2 (c), RL-4 (a), RL-5 (a), RL-6 (b), RL-7 (a),
LQ-5 (a) and LQ-6 (b) (adopted by the owner's representation). It is read with `THEOREMS.md`, which lists what is
proved and each folder gate's verdict, and with `BOUNDARIES.md`, which says where each proof stops. The grades used
below: PROVEN (a theorem, checked), MEASURED (a run produced it), READ (read in a file), ARGUED (an inference), DECLARED
(the authors' word), REPORTED (another agent's result, not checked again here), NOT_MEASURED.

## What is proved

Three statements, each in its own folder of `kernel/coq/`, each proved by a closing theorem that the folder's
`Identity.v` types by the statement, in Coq 8.20.1, on no axiom at all (PROVEN; each gate's Print Assumptions row
reads exactly "Closed under the global context"). Read the statement files, not this summary of them.

The objects: a ray is one of three values, the classes of the nonzero elements of F_7 modulo cubes: + for 1 and 6, -
for 3 and 4, | for 2 and 5. A table gives a ray to each pair a < b of things. The four-point test asks, of every four
things, that the three products of opposite pairs can be written, as classes, as three elements of F_7 that sum to 0.
"Comes from points" means there are points in the plane over the field whose 2 by 2 determinants have the table's
classes; over F_4 the elements 1, w and w + 1 count as +, - and |.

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

  CODE is a list of 120 different numbers below 3^20. Each number below 3^20 stands for a table on eight things in
  normal form, and the table passes exactly when the number is in CODE; every table of CODE comes from eight points
  over F_7; any two numbers of CODE differ in at least 8 of their 20 base-3 digits.

Their status is in `README.md`, under Proved. A proof shows that the statement follows; it does not show that the
statement is the right one.

## The proof

- RAYLINE7 (`kernel/coq/rayline7/Rayline7.v`, PROVEN): a table is put in a normal form by rescaling (the class of a
  row and a column can be changed together without changing whether it passes or comes from points); every passing
  table in normal form on k + 3 things is in a list `level k` that Coq computes by growing one thing at a time; for
  every table of every level up to five a witness list of points over F_7 or F_4 is found by computation; level six
  is empty, so no table on nine things passes.
- RAYLINE7S (`kernel/coq/rayline7s/Rayline7s.v`, PROVEN): points over F_7 give a passing table by an identity of
  brackets; over F_4 Coq tries every choice of four points; with RL7_LIFT, the equivalence.
- RL7_CODE (`kernel/coq/rayline7w/Rayline7w.v`, PROVEN): from the list to the test, Coq computes the test on each
  of the 120 words. From the test to the list, never by enumerating the 3^20 words: a word below 3^20 stands for a
  table in normal form, so its rows are in `level 5`; Coq computes that every table of level 5 agrees, on the pairs
  of eight things, with the table of a word of CODE; two words below 3^20 whose tables agree there have the same 20
  digits and so are equal. Points and distance are computed over the list and its 7,140 pairs.

`Rayline7.v` defines its five recursive functions (`cfg_of`, `all_rows`, `level`, `ins`, `perms`) with the
standard library's recursors `nat_rect` and `list_rect`, as the kernel's feature rows ask (ruling Q4). In its first
version, by pioneer1 (the assistant, in a side session; the file is not in this tree), each was a recursive definition
of its own. A probe proves by induction, on no axiom, that each of the five equals the first version's on every
argument; it refuses a changed step of `ins` (MEASURED, `kernel/records/rayline7/probe/`).

Coq's virtual machine computes the large checks (`vm_compute`). coqchk checks them again (the gate's coqchk rows),
without that machine by the authors' statement (DECLARED, `BOUNDARIES.md`, row B001).

## The gate

Each folder's gate is `kernel/coq/gate/gate5.py`, the fifth form of the kernel's folder gate: the fourth form with a
tier for statements that rest on no axiom. Its identity row accepts exactly one line, "Closed under the global context";
its reader is planted in every run (seven rows: the closed line accepted; an axiom listed, an axiom beside the closed
line, two answers, a tier that expects axioms, an unexpected line and a blank line refused). Its freeze list is
`FROZEN5.txt`, its outputs `out5/`, its verdict line `<NAME> GATE5 HELD` or `FAILED`.

The three gates held on one host on 2026-12-14 (UTC), each on a copy of the folder tree in the pinned image with no
network, each given the sha256 of its `FROZEN5.txt` as its anchor (MEASURED,
`kernel/records/rayline7/consoles/s12-g5-run1.txt`; that the image was the pinned one, with no network, is DECLARED: the
console names neither):

- `rayline7`, anchor 8c5b67c6214647daf78234bad875c5a48445a1005522fa8d3344f780050d715c; plants `lift-no-f4`,
  `nine-is-eight`, `eight-is-nine` refused.
- `rayline7s`, anchor 29b44ff3eea1f41d0f2683960be1e93416044edd8a49c871fa9be2714d4531bf; plant `exact-no-f4` refused.
- `rayline7w`, anchor 8b3c90d77cef2f148dc3b1593d7afdd58aeb32d19021ff8680dd72ff25416858;
  plants refused: one number of the list changed (`code-number`, line 54: the four-point test fails on it), the
  distance bound raised to 9 (`dist-nine`, line 96), and the test over words below 3^21 (`test-wide`, line 210: a
  word of the list plus 3^20 passes and is not in the list).

Each plant replaces the statement by a copy that differs in one place and is false (the folder's `gate.json` says how
that was judged); each is refused where the proof meets the difference. A plant shows the proof is tied to the
statement; it does not show the planted statement is unprovable. No plant is aimed at RL7_SOUND7, RL7_SOUND4,
RL7W_LIST or RL7W_POINTS.

In those runs the 182 outside libraries were taken from the library log, not checked. One run of `rayline7`'s gate on
the same host with `--recheck` had coqchk check them all, and held (MEASURED,
`kernel/records/rayline7/consoles/s12-pilot-run1.txt`). CI builds another image, and there each gate runs with
`--recheck` on every push and pull request; `docs/engineering/MATHKERNEL-LINUX-CI.md` lists runs that held.

## What it does not show

- **The layer from Coq to the law and to C.** The record's law (an Orlog program) prints the counts 5, 22, 60, 120,
  120, 0 for 4 to 9 things and 120 words; the sweep (a C program, eight things only) finds the same 120 words
  (MEASURED, `kernel/records/rayline7/`). That their steps are the statement's definitions is ARGUED (their tables are
  built from sums in F_7 as the statement's `zero3` is), not proved. Coq checks only the statements above.
- **The input class.** The statements are about F_7 with its cubes divided out, about points in the plane (rank 2)
  over F_7 or F_4, and about tables with a ray on every pair: two points on one line through the origin are outside.
  Over F_13 with its cubes divided out, the same statement is reported to fail (the evidence block below; not stated
  in Coq). Nothing is stated or measured for any other field.
- **The model.** A table is a function on pairs of natural numbers, read only at a < b < n. RL7_CODE's numbering of
  the pairs (the digit of the pair (a, b) is (b-1)(b-2)/2 - 1 + a - 1) is the project's own.
- **Trust.** Coq 8.20.1's kernel and coqchk, and the container image the gates ran in (`BOUNDARIES.md`, rows B001 and
  B124).
- **Readers.** RAYLINE7 and RAYLINE7S were read by their author only, RL7_CODE by its author and one more reader, all
  agents of one model family. Who outside the authors has read a statement: `docs/GUARANTEES-LEDGER.md`, Outside
  reading.

<details>
<summary>REPORTED: the counts over F_13 with its cubes divided out</summary>

On 5, 6 and 7 things, 15 of 132, 1,947 of 3,042 and 53,532 of 61,692 classes of tables that pass the four-point test
with F_13 in place of F_7 come from no points over F_13, F_7 or F_4 (F_13's two rays other than + named in one fixed
way, those of F_7 and F_4 in either). REPORTED: pioneer1's report, row 9, from one console of one script; a second
script with code of its own, by another agent, gave the same three numbers on 2026-12-24, and 0, 972 and 45,612 with
the rays of F_13 too in either naming. Neither script and no console of them is in this tree, and nothing of this is
stated in Coq. If the counts are right, the statement is not one for every field; nothing in this tree shows that they
are right.

</details>

## Prior art

From one round of eight web searches by pioneer1 (2026-12-13) and a second round by another agent (2026-12-24), who
opened the works below at their own text. REPORTED marks what was read only in another author's words.

- A. Dress, "Duality theory for finite and infinite matroids with coefficients" (Adv. Math. 59 (1986) 97-123:
  REPORTED), and A. Dress and W. Wenzel, "Matroids with coefficients" (Séminaire Lotharingien de Combinatoire 18
  (1987), pages 137 and 138: READ): matroids over fuzzy rings, among them the quotient of a ring by a group of its
  units, through Grassmann-Plücker relations. Hyperfields are among the fuzzy rings, with the same matroids (J.
  Giansiracusa, J. Jun and O. Lorscheid, arXiv:1607.01973v2, Theorems A and B: READ).
- M. Baker and N. Bowler, "Matroids over hyperfields" (arXiv:1601.01204v5) and "Matroids over partial hyperstructures"
  (arXiv:1709.09707v2): matroids over hyperfields and, in the second, over tracts, each with cryptomorphic axiom
  systems that include Grassmann-Plücker functions (READ: Theorems 3.13 and 3.17 of the first, 3.17 and 3.21 of the
  second). The quotient of a ring by a group of its units is their Remark 2.7 (READ). Every operation these statements
  use (the product of rays, the three-term test, the bracket) is of that kind; in rank 2 every Grassmann-Plücker
  relation is a three-term one (ARGUED). RL7_SOUND7 and RL7_SOUND4 are cases of their push-forward along a map of
  hyperfields (section 4.2: READ; that F_7 and F_4 have such maps to F_7 by its cubes: ARGUED).
- M. Baker and O. Lorscheid, "The moduli space of matroids" (arXiv:1809.03542v2): pastures, and moduli spaces of
  matroids over them (READ: Definition 6.19, section 7). "Foundations of matroids, Part 1: Matroids without large
  uniform minors" (arXiv:2008.00014v1; Memoirs of the AMS 305, no. 1536, 2025): a matroid's foundation classifies its
  representations up to rescaling equivalence (READ: page 6). With T. Zhang, "Foundations of matroids, Part 2: Further
  theory, examples, and computational methods" (arXiv:2310.19952v2): the foundation of U(2,n), the uniform matroid of
  rank 2 on n things, is C. Semple's (n-3)-regular partial field (READ: Proposition 3.4, n at least 3). So the counts
  in the proof (5, 22, 60, 120, 120, 0 classes on 4 to 9 things) are counts of maps from these partial fields to F_7
  by its cubes (ARGUED); no count for F_7 with its cubes divided out was found in these papers.
- M. Baker and T. Jin, "On the structure of hyperfields obtained as quotients of fields" (arXiv:1912.11496v2; Proc.
  AMS 149 (2021) 63-70): F_7 with its cubes divided out is the second of their hyperfields with four elements (READ:
  section 4, case 3). Nothing on matroids is there.
- The table on eight things from F_7 is the data of a known graph: the 24 nonzero vectors of the plane over F_7 up to
  sign, joined where the determinant is a cube. It is one of the graphs sometimes called Mathon graphs (READ:
  S. Goryainov and others, arXiv:2512.16653v1, Theorem 2.1), and is called the Klein graph (REPORTED); that its data
  are this table is ARGUED.
- M. Baker and O. Lorscheid, "Lift theorems for representations of matroids over pastures" (arXiv:2107.00981v1): lift
  theorems for representations over pastures, among them a generalization of Pendavingh and van Zwam's lift theorem
  for partial fields (READ: Theorem C; Pendavingh and van Zwam's own paper, arXiv:0804.3263: REPORTED). RL7_LIFT is
  near that form (ARGUED): theirs lift along one map, and uniquely; ours gives points over one of two fields, in rank
  2 only, and states no uniqueness. Nothing on quotients of finite fields by cubes was found in the paper.
- J. Chen and T. Zhang, "Representing matroids via pasture morphisms" (arXiv:2307.14275v1): algorithms, with a
  Macaulay2 implementation, that compute a matroid's foundation and all morphisms between two pastures, used among
  other things to compute all representations of a matroid over a finite field (READ: Algorithms 1 to 5). That they
  would give the same counts is ARGUED; nothing was run here.
- Machine-checked, in Lean 4 (files of December 2026: READ, not run): google-deepmind/formal-papers makes the quotient
  of a field by a group of its units a hyperfield, and defines a matroid over any hyperfield by the three-term
  Grassmann-Plücker relations (`WeakGrassmannPlucker`), for rank 2 the four-point test of these statements (ARGUED).
  Its theorems there are about U(2,n) over triangular hyperfields (after E. Ercan, arXiv:2608.20606).
  google-deepmind/formal-papers-2026 has representations of polymatroids over the tracts where 1 = -1 and 1 + 1 + x is
  null for some unit x, with foundations and the push-forward along a map (after A. Pomeranz, arXiv:2608.17130). F_7
  by its cubes is such a tract (ARGUED); no field is (READ: a theorem there), so RL7_SOUND7 and RL7_SOUND4 are not
  cases of it. No lift theorem, and no count for F_7 by its cubes, was found in Coq, Lean or Isabelle.

What this adds, and only this: the three statements above, PROVEN in Coq 8.20.1 on no axiom, with the 120 words named
and checked in Coq. Two short rounds of searches found neither RL7_LIFT, RL7_NINE nor the list of 120 in earlier work;
that shows nothing about works not found. The kind of mathematics is known (matroids with coefficients, 1986; over
hyperfields, 2016), and so are RL7_SOUND7, RL7_SOUND4 and the table of RL7_EIGHT, as said above.
