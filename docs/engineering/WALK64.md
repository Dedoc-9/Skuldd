<!-- SPDX-License-Identifier: AGPL-3.0-only -->
# WALK64: a walker that divides only when it is set up

The conclusion of the work on `kernel/coq/walk64`, written by the assistant on 2026-12-29 and 2026-12-30 (UTC). It is
read with `THEOREMS.md`, which lists what is proved and the folder gate's verdict. Claims below carry a grade: PROVEN (a
theorem, checked), MEASURED (a run produced it), READ (read in a file), ARGUED (an inference), NOT_MEASURED.

**What it is for.** A loop that needs the floor of n t / d for n = n0, n0 + s, n0 + 2 s, ... can divide each time, or
divide at the start and from then on add. Added floating-point numbers drift. This walker carries the rest of the
division along in whole numbers, so it never drifts. Verðandi's fast camera draws its floors and walls with one
(`verdandi/kernel/bearingfast.rs`), beside a slow text that divides for every pixel (`verdandi/kernel/bearing.rs`).

## What is proved

The statement `walk64.WALK64_Statement.WALK64` is proved by `walk64.Closed.walk64_holds`; `kernel/coq/walk64/Identity.v`
types it by the statement, with **no axiom** (PROVEN; the gate accepts only "Closed under the global context"). Read the
statement file, not this summary of it. Its parts:

1. **`WALK_EXACT`.** After any number of steps the walker holds exactly the floor and the rest that the division would
   give there, for every step s, also a negative one, and every positive divisor.
2. **`WALK_WORDS`.** One step is a program of eight instructions on 64-bit words, without a branch. For every positive
   divisor up to 2^63 it gives the words of the step, and run again and again it gives the words of what part 1 names.
3. **`FLOOR_PIXEL`, `WALL_PIXEL`.** For every camera that the fast text accepts, every row and every column: the floor's
   cell, its place in the tile, whether the cell is in the level, and the wall's row in its tile, read from the walker's
   words as the fast text reads them, are the ones that the slow text works out by division.
4. **`FLOOR_FITS`, `WALL_FITS`.** The numbers of a walker's set-up and of its steps, as `setup_fits` and `step_fits`
   list them, stay in 64 bits, or in 128 bits where the fast text uses 128. The other numbers of the fast text, such as
   the products from which a walker's first number is made, are not in these lists.

The language of part 2 is written down in `kernel/coq/walk64/PC_W64_Contract.v`: straight-line programs on 64-bit words,
the contract of `kernel/coq/mulhi128/PC_W32_Contract.v` with every width doubled. Its head names the two differences;
its version number is its own, 1, where that of the other file is 2.

Its status is **candidate**: proved, and not yet read by the owner as approved (`THEOREMS.md`).

## The proof

The rest after a step is the old rest plus the step's own rest, less the divisor if the sum reaches it, and then the
whole part gains one. That is the rule of adding with a carry, and a division by the same number gives the same pair,
because floor and rest are the only ones that fit. For the words, two rests below 2^63 add up to less than 2^64, so
nothing is cut off. For the camera, the walker's place and the slow text's place are the same number after a common
factor is taken out.

## The gate

The folder's gate held 58 of 58 rows and refuses 15 planted copies (MEASURED on one host, in a container with no
network): among them a comparison turned round, two rests exchanged, a carry of two, a divisor up to 2^64, a cell of the
wrong size, a bit of the tile lost, a bound of 57 bits, a proof without a step, an admitted theorem and an axiom. Each
is listed with its reason in `kernel/coq/PLANT-REASONS.tsv`. A refusal shows that the gate rejects the planted copy, not
that the copy's claim is false.

## The earlier forms

Both statement files were frozen and proved in a first form outside this tree, earlier on 2026-12-29; the folder's
`FROZEN.txt` gives the sha256 of that form. In `WALK64_Statement.v` only the head comment changed. `PC_W64_Contract.v`
lost two parts that nothing here uses, the sentence that every value of a run is a word and the way a program is written
as a text, and its head now names what differs from the 32-bit contract. The owner computed the sha256 of the new files
before the proof was written against them.

On 2026-12-30, after the proof and after an outside review, the words of the head comment of `WALK64_Statement.v` were
narrowed: its part 4 had spoken of every number of the fast text. No definition changed, and the proof is the same file.
The owner computed the sha256 of this form as well; `FROZEN.txt` names the one before it. The first line of
`FROZEN5.txt`, which but for the folder's name is the same in every folder of this tier, says that `FROZEN.txt` was
written before the proofs; here that is so for the sha256 of `PC_W64_Contract.v` only.

## What it does not show

- **That the Rust text does what the formulas in the statement do.** They were copied by hand from Verðandi's two texts
  at commit 5dead7f3 (READ). The first eight digits of the two texts' sha256 are in the statement file's head; no check
  of this tree compares a formula with a line of Rust.
- That the numbers of the fast text that part 4 does not list stay in their width.
- Nothing about the ray that finds the wall, which both texts share, about the column in a wall's tile, about colours
  and edge lines, or about threads, except that a band may begin at any row.
- That a compiler or a processor gives an instruction of the word language the meaning written down here.
- Nothing about the time a step takes. No text is printed from the program of part 2.

## Prior art

- **Stepping with a carried rest** is the way of J. Bresenham's line algorithm (1965): it, too, holds an error in whole
  numbers and corrects by one.
- **Machine-checked or formal proofs of it exist.** The Toccata gallery has Bresenham's algorithm proved in Why3: every
  point drawn is the nearest to the line. L. S. Marshall gave a formal specification that it satisfies (1985) (READ, a
  gallery page and a summary).
- What is here: the walker for any step and any positive divisor, its step on 64-bit words, and one camera's use of it.
  Nothing here is claimed to be new.
