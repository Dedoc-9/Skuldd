<!-- SPDX-License-Identifier: AGPL-3.0-only -->
# EVERY32 and DOT32: what comes out for every 32-bit pattern, and an exact dot product

The conclusion of the work on `kernel/coq/every32`, written by the assistant on 2026-12-30 (UTC). It is read with
`THEOREMS.md`, which lists what is proved and the folder gate's verdict. Claims below carry a grade: PROVEN (a theorem,
checked), MEASURED (a run produced it), READ (read in a file), ARGUED (an inference), DECLARED (the authors' word),
NOT_MEASURED.

**What it is for.** The older statements of this kernel speak of real numbers, or of 64-bit numbers inside a stated
range. They do not say what comes out for a minus zero, an infinity, a NaN or an input past the end of a range. A
program holds 32 bits, needs 32 bits back, and wants the same ones on every machine. This folder writes nine functions
as whole texts from 32-bit patterns to 32-bit patterns and says what each gives on every one of them; and beside them a
sum of products that does not depend on the order in which it is added up.

## What is proved: `EVERY32`

`every32.EVERY32_Statement.EVERY32` is proved by `every32.Closed.every32`, and `kernel/coq/every32/Identity.v` types it
by the statement, on exactly the four standard axioms of the `flocq4` tier (PROVEN). Read the statement file, not this
summary of it. It is about the texts `W_...` of `kernel/coq/every32/EV_Model.v`: steps on 32-bit whole numbers alone, on
the models of `sf64f`.

| Functions | On the inputs that have a true value |
|---|---|
| `floor32`, `ceil32` | the whole number itself, with the sign of the input |
| `sqrt32`, `rsqrt32`, `hypot32c` | the true value rounded once to the nearest number, ties to even: no condition |
| `exp32d`, `log32c`, and `sin32c`, `cos32c` in radians on their ranges | always one of the two numbers beside the true value, and the true value itself where it is a binary32 number; the nearest one wherever the true value is clear of the point halfway between two numbers by a stated margin |

- **That every input is clear is not proved.** It is MEASURED outside this tree, for the smallest inputs ARGUED
  ([RAISE32.md](RAISE32.md)). `EVERY32` says: if all are clear, the four are nearest on all of their inputs.
- **Special inputs.** The statement gives one answer for each zero, each infinity, each NaN and each number outside a
  function's range. A NaN gives 7FC00000, with one exception: `hypot32c` of an infinity and a NaN is +infinity.
- **`sin32c` and `cos32c` work on a range only.** A number outside it gives the NaN. This is a limit of these two
  functions; IEEE 754 gives the sine and the cosine of every number.
- **Zeros, infinities, NaNs and numbers below zero** are answered as we take IEEE 754-2019 to ask. The standard's text
  was not read here. A public reference on C's functions (cppreference.com, for an implementation that follows the
  standard) gives the same answers for the square root, the hypotenuse, exp, ln, sine and cosine (READ on 2026-12-30);
  for 1/sqrt none was looked up.
- The opening comment of the statement file is less careful at three places.
  [The note beside it](../../kernel/coq/every32/NOTE-EVERY32-2026-12-30.md) says how to read them.
- **One answer.** For a true value and the sign of a zero, at most one 32-bit pattern is right (`EV_ONE`). So two texts
  that are both right give the same 32 bits.
- Whatever 32-bit pattern goes in, a 32-bit pattern comes out.

## What is proved: `DOT32`

`every32.DOT32_Statement.DOT32` is proved by `every32.ClosedDot.dot32`, typed and gated in the same way (PROVEN). It is
about `kernel/coq/every32/DOT_Model.v`, for lists of at most 65,535 pairs:

1. **Right.** If every number is finite, the result is the exact sum of the exact products, rounded once to the nearest
   binary32 number, ties to even.
2. **Bad inputs.** If any number is an infinity or a NaN, also one that is multiplied by zero, the result is 7FC00000.
   IEEE 754 treats an infinity in another way.
3. **Order and split.** The 75 words that hold the sum do not depend on the order of the terms, and a sum split in two
   anywhere has the same 75 words once the parts are joined, for lists of any length.
4. **No wrap.** Up to 65,535 terms, each of the 75 words is the plain sum of what the terms gave to it, below 2^32.

**The count is the caller's to keep.** It is that of the whole sum, all parts and all threads together. `D32_N` is a
number that the caller writes down; `dot32.h` counts nothing, and past 65,535 terms it can give a wrong answer without a
sign of it. An example: 65,537 equal terms, each 3FFFFFFF times 41FFFFFF, gave 427DFFFE, and the right answer is
4A80007F (MEASURED on one host).

**Threads are not in the statement.** A sum that each thread keeps for itself, and that is joined once all are done, is
a split sum as in point 3. Where threads add to shared words, each word needs adds that lose nothing, and all of them
must be done before `d32_round` reads the first word. That this is enough is not proved here.

`kernel/coq/every32/dot32.h` is the C text that the model follows. It was written before the proof, and its opening
still says "UNPROVED scratch"; the note beside it, `NOTE-dot32-2026-12-30.md`, says what is so now. The folder's gate
holds the file to the sha256 that the model names, and to nothing more.

## The proof

For `EVERY32`: the published theorems of `ieee64`, `sqrt32cr`, `rsqrt32cr`, `hypot32c`, `floor32`, `ceil32` and
`raise32` say what the binary64 expressions give in their ranges, and `sf64f` that whole-number steps give the same. New
are the step that finds a place in a table (`Trunc.v`), the four raised functions on whole-number steps (`Three.v`,
`Same.v`), and everything outside the ranges, which short tables answer (`Raised.v`, `Plain.v`).

For `DOT32`: a term gives four digits of 16 bits to neighbouring columns of a long number whose unit is 2^-298
(`DotTerm.v`). Adding is adding column by column, so order and split do not matter (`DotSum.v`). One carry, one
comparison, one difference and one rounding at the end give Flocq's rounding of the real sum (`DotEnd.v`,
`DOT32_Proof.v`).

## The gate

The folder's gate held 611 of 611 rows and refuses 15 planted copies (MEASURED on one host, in a container
with no network). `kernel/coq/PLANT-REASONS.tsv` gives the reason for each. Eleven are stopped at a line of a proof,
among them a carry taken twice, a dot product asked for up to 70,000 terms, and two lists of one length asked to give
one sum; one by the check of the names; and three, an admitted theorem, an axiom and a recursion without its check, only
by the reader of the assumptions. A refusal shows that the gate rejects the planted copy, not that the copy's claim is
false.

## What it does not show

- That every input of exp, ln, sine and cosine is clear, and so that these four are nearest everywhere.
- **That a C text, a compiler, a processor or a graphics card does what the models do.** That `DOT_Model.v` follows
  `dot32.h` is READ, by its author; the authors' tests of the C text are not in this tree. No C text of the nine
  functions with their tables is in this tree.
- Exception flags, NaN payloads, signalling NaNs, another rounding mode, or more than 65,535 terms.
- Anything about time.

## Prior art

- **The nine functions.** Correctly rounded programs exist for all of them (CORE-MATH, RLIBM and LLVM's libc, each for
  some). For exp, ln, sine and cosine they were run on every binary32 input ([RAISE32.md](RAISE32.md), "Prior art",
  READ). A hypotenuse has too many pairs of inputs for that: CORE-MATH checks its own on known hard cases (READ on
  2026-12-30, its page).
- **Machine-checked proofs in Lean 4 say more than `EVERY32` does**: they prove the nearest number for exp, ln, and sine
  and cosine in radians too ([RAISE32.md](RAISE32.md), "Prior art", READ). They do not all assume the same. as-if proves
  its C functions at every binary32 input. Mathri (github.com/lifthrasiir/mathri) takes what it needs about the hard
  inputs as axioms, and an optional build proves those of its binary32 functions. FloatLib
  (github.com/lean-dojo/FloatLib) proves functions that run in software, at finite inputs in every binary format; it has
  faster ones too, for which its page says that no general error bound is proved (both pages READ on 2026-12-30).
- **One exact sum, rounded once.** The idea is U. Kulisch's and W. Miranker's: a fixed-point register long enough to
  hold every product (REPORTED). R. Neal, "Fast exact summation using small and large superaccumulators"
  (arXiv:1505.05571, 2015), uses overlapping chunks so that carries are rare, and says that exact sums are the same in
  any order and in parallel (READ, the abstract). The posit standard's quire is such a register too.
- **It has been proved by machine before, and more widely.** In Lean 4, silmaril-lean proves an exact dot product for
  any binary interchange format, every rounding mode and the flags: one rounding of the exact sum, the same state for
  every order and every way of joining, and the width that no sum leaves (github.com/hiloopai/silmaril-lean,
  `Silmaril/Numeric/Superaccumulator/Thms.lean`, commit a8c21a6d of 2026-12-10). FloatLib has proofs about posit quires.
  OddDot (arXiv:2612.14038) proves another method, by rounding to odd (READ on 2026-12-30: the first one's theorems, the
  second's list of files, the third's abstract; none was run here).
- What is here: Coq proofs on Flocq for this kernel's own expressions, and for a sum whose steps are those of 32-bit
  words, written after one C text that is meant for C and for shaders. Nothing here is claimed to be new.
