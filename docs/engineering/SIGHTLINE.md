<!-- SPDX-License-Identifier: AGPL-3.0-only -->
# SIGHTLINE and ONEWALL: is there a free straight line between two boxes?

The conclusion of the work on `kernel/coq/sightline` and `kernel/coq/onewall`, written by the assistant on 2026-12-29
and 2026-12-30 (UTC). It is read with `THEOREMS.md`, which lists what is proved and the folders' gate verdicts. Claims
below carry a grade: PROVEN (a theorem, checked), MEASURED (a run produced it), READ (read in a file), ARGUED (an
inference), NOT_MEASURED.

**What it is for.** A program that decides who can see whom, on a map of walls, has to say yes or no about places that
are known only as boxes: somebody stands somewhere in this box, and something is somewhere in that one. A test of a few
points can miss a line. These two folders hold the question for all real points, and answers in whole numbers.

## What is proved

**`sightline.SIGHTLINE_Statement.SIGHTLINE`** (PROVEN; `sightline.Closed.sightline_holds`, typed by the statement in
`kernel/coq/sightline/Identity.v`). P and Q are two boxes in the plane, their sides parallel to the axes and on whole
numbers, and the walls are a list of such boxes, of any length. The program `sees` says yes exactly if some point of P
and some point of Q can be joined by a straight line that no wall touches. The points are any real points. The boxes and
walls may be apart, touch, overlap, have no width or be empty.

**`onewall.ONEWALL_Statement.ONEWALL`** (PROVEN; `onewall.Closed.onewall_holds`, typed by the statement in
`kernel/coq/onewall/Identity.v`). For two boxes and one wall, with whole numbers and a few products:

1. **"Hidden" is right.** Where `says_hidden` is given, the wall meets every straight line from a point of the first box
   to a point of the second.
2. **"Free" is right.** Where `says_free` is given, it meets none of them.
3. Both stay right for all smaller boxes inside the two; the two are never given together; and each is given for some
   boxes and a wall that have an inside.
4. **One line.** `line_meets`, asked of two whole points, says yes exactly if the line between them meets the wall. It
   gives the same from either end, and one number, `line_number`, is above 0 exactly if the line misses the wall.
5. Where "hidden" or "free" is given, the test of a single line agrees with it at every pair of whole points, one in
   each box.

Read the statement files, not this summary of them. Both folders rest on **two axioms** of Coq's standard library,
`ClassicalDedekindReals.sig_forall_dec` and `FunctionalExtensionality.functional_extensionality_dep`: the two that Coq's
real numbers bring along here. Their tier, `reals2`, accepts exactly these two (PROVEN; the gates' Print Assumptions
rows). Their status is **candidate**: proved, and not yet read by the owner as approved (`THEOREMS.md`).

## The proofs

**SIGHTLINE.** Every wall is made larger by a hair, a number that is positive and smaller than every positive fraction,
and a line may touch a larger wall but not enter it. A line that is free of the walls keeps a distance from them, so it
is free of the larger ones too. It can be slid until it touches a corner, and turned about that corner until it touches
a second one, and it stays free. So it is enough to try every line through two corners and, for boxes that share a
place, also every corner by itself. The proof counts the place on a line by x + y, turns the hair into a small real
number, and finds the nearest corner and the nearest direction as the smallest elements of finite lists.

**ONEWALL.** The direction from the middle of one box to the middle of the other gives one number for the middle of the
wall. Both questions compare this number with what the sizes of the three boxes can add to it. The proofs are sums and
products of whole and of real numbers.

## The gates

The gate of `sightline` held 55 of 55 rows and refuses 14 planted copies; that of `onewall` held 51 of 51 rows and
refuses 14 (MEASURED on one host, in a container with no network). Among the copies are walls that keep their border to
themselves, a hair left out, a product whose square is cut off, a line that is accepted though it meets the second box
before the first, an answer given one unit too early, a wall as wide as it is high, a proof without a step, an admitted
theorem and an axiom. Each is listed with its reason in `kernel/coq/PLANT-REASONS.tsv`. A refusal shows that the gate
rejects the planted copy, not that the copy's claim is false.

A folder's `gate.json` names its list of axioms, and no script ties a list to certain folders. The gate asks for exactly
the list that is named, and `gate.json` is in the folder's freeze list, whose sha256 the owner sets.

## The first form

Both statements were frozen and proved in a first form outside this tree, ONEWALL on 2026-12-26 and SIGHTLINE on
2026-12-27; each folder's `FROZEN.txt` gives the sha256 of that form. The heads were written again for a reader who does
not know the program they came from, and definitions got a stated type where this tree's inventory asks for one.

- **SIGHTLINE** was called `SEES`. What it says is unchanged.
- **ONEWALL** was called `WALL`. Two of its parts are called otherwise now: `SIGHT` is `MEETS`, and `ONE_LINE` is
  `LINE_NUMBER`. Two parts are left out, `CELLS` and `SAME_SHADOW`: they held these answers against two formulas of one
  particular program, which is not in this tree.

The owner computed the sha256 of the new files before the proofs were written against them.

## What it does not show

- **Nothing about a program in C, Rust or Python.** Whoever writes one ties it to these definitions by reading and by
  tests, or by a proof of their own.
- Nothing about walls that end at a height, doors that open while somebody looks, smoke, or how a box for "somewhere
  here" is found.
- `sees` is a definition to hold a fast program against, and not a fast program: it tries every line through two
  corners. Nothing is said about the time that anything takes.
- If neither answer of `onewall` is given, nothing is said: that wall may stop some lines and not others, or the two
  questions were too coarse. Walls that hide only together are the subject of `sightline`, not of `onewall`.
- The numbers have no upper limit in these definitions. That a program's sums and products stay in its words has to be
  shown for that program.

## Prior art

Neither the question nor the way to answer it is new.

- **Lines through corners.** S. Teller and C. Séquin (SIGGRAPH 1991) work out, for a floor plan whose walls are parallel
  to the axes, which cells are joined by a sight line through a row of openings; Teller's later work treats three
  dimensions (READ, abstracts). S. Nirenstein, E. Blake and J. Gain (2002) and D. Haumont, O. Mäkinen and S. Nirenstein
  (2005) give exact answers for polygons in space, over sets of stabbing lines (READ, abstracts).
- **One wall.** S. Coorg and S. Teller (1997) sort the places of a viewer against one convex occluder into three
  regions, complete, partial and no occlusion, by supporting and separating planes (READ, a summary). "Hidden" and
  "free" here are tests for the first and the last of these, for two boxes and a wall in the plane.
- **The hair.** A positive number too small to matter, carried along by rule and never given a value, is the way of H.
  Edelsbrunner and E. P. Mücke's Simulation of Simplicity (1990), which removes special cases with it (READ, abstract).
- **Machine-checked geometry.** A paper of ITP 2025 proves in Rocq, with the Mathematical Components library, that a
  program finds safe paths for a point among obstacles in the plane (READ, abstract). Y. Bertot's proof of a
  triangulation algorithm in Coq (2018) is of the same kind.
- One search found no machine-checked proof of this question for two boxes and a list of walls. That does not show that
  none exists.
