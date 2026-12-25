<!-- SPDX-License-Identifier: AGPL-3.0-only -->
# HYPOT32C: a hypotenuse that is correctly rounded on every pair of binary32 inputs

The conclusion of the work on `kernel/coq/hypot32c`, written by the assistant on 2026-12-24 (UTC). It is read with
`THEOREMS.md`, which lists what is proved and the folder gate's verdict. Every claim below carries its grade: PROVEN
(a theorem, checked), MEASURED (a run produced it), READ (read in a file), ARGUED (an inference), DECLARED (the
authors' word), NOT_MEASURED.

## What is proved

The statement `hypot32c.HYPOT32C_Statement.HYPOT32C_CR`, in `kernel/coq/hypot32c/HYPOT32C_Statement.v`, is proved by
`hypot32c.IEEE.HYPOT32C_CR_proved`, which `kernel/coq/hypot32c/Identity.v` types by the statement, on exactly the four
standard axioms that the `flocq4` tier rests on (PROVEN; the gate's Print Assumptions row). Read the statement file,
not this summary of it. The function is `G_hypot32c`, a function in Coq, computed with Flocq's IEEE 754 binary64
operations, rounding to nearest even. Its result is a binary64 value:

- **Two finite binary32 inputs** (zeros of either sign and subnormal numbers included): the result is finite, its sign
  is positive (a zero is +0), and its value is `RN32 (sqrt (x^2 + y^2))`, where `RN32` rounds to the nearest number of
  binary32's format without an upper exponent bound, ties to even. Where the root is below 2^128 - 2^103 that is a
  finite binary32 number. At or above it the value is at least 2^128, which IEEE 754 makes an infinity on conversion
  to binary32.
- **An infinite input**, of either sign, beside anything, NaN included: +infinity.
- **Otherwise, a NaN input:** a NaN.

This is a new function beside the hypot32 of the folder `p32`, which stays as it is with its statement `HYPOT32`
(faithful: one of the two binary32 numbers beside the root; PROVEN there).

Its status is **candidate**: proved, and not yet read by the owner as approved (`THEOREMS.md`). A proof shows that the
statement follows; it does not show that the statement is the right one.

**A correction to the statement file's first comment.** Its lines 7 to 10 say that the result is "the neighbour above
R when w > 0, the one below when w < 0". Where R is itself a binary32 number, both choices are R, and so is the result:
read "the larger of k and k2" and "the smaller". The definitions, which the theorem is about, say it right (READ). The
file is frozen and keeps its bytes.

## The function and the proof

hypot32 takes the binary64 square root R of hi, the binary64 sum of the two squares, and narrows R to binary32. The
squares are exact; the sum and the root are rounded. (PROVEN in `kernel/coq/hypot32c/Model.v`, and carried to the IEEE
operations in `kernel/coq/hypot32c/IEEE.v`:)

1. The computed R never crosses a binary32 number or the midpoint of two neighbours: the square of each is a binary64
   number, and rounding keeps order. So R and the exact root never lie on opposite sides of one.
2. Only where R is itself such a midpoint can narrowing pick the wrong neighbour. With k = narrow R, the number
   k2 = 2R - k is exact, and is a binary32 number only if R is one or is a midpoint.
3. There, Knuth's TwoSum gives lo, the part that the sum lost, and w = (hi - R^2) + lo has the sign of x^2 + y^2 - R^2.
   The result is the larger of k and k2 where w > 0 and the smaller where w < 0; w = 0 is an exact tie, or R is exact,
   and narrowing's choice stands.

Infinite and NaN inputs are decided first, by comparisons. No operation is used that `ieee64` does not already define
(READ: the statement file).

## Where `p32`'s hypot32 misses the nearest number

It misses on 3,618,773,080 ordered pairs of finite inputs, of about 1.83 x 10^19 (MEASURED outside this tree; row B145
of `BOUNDARIES.md`). An example, checked with whole numbers (MEASURED, there too): for the inputs with patterns
4B000072 and 45350544 it returns 4B000072, and the nearest number is 4B000073. **Where the nearest number is wanted,
`hypot32c` is the one to use.**

<details> <summary>The pairs by cause, and what the correction gives back</summary>

They are the images, by sign, by exchange and by a power of two, of 1,813,044 base pairs. Images with a root above 2^128
are left out: 286,200 more, where the results of both functions are stored as +infinity. On every one of the pairs the
computed root R is exactly the midpoint of two neighbours, the exact root lies beside it, and the tie goes to the wrong
neighbour (MEASURED outside this tree, on 2026-11-29 and again on 2026-12-24, when two more programs, written separately
and by other methods, gave the same counts; the list and the programs are not here).

| Question | Answer | Base pairs |
|---|---|---|
| Where was the difference lost? | in the sum of the squares | 1,080,321 |
| | in the root | 732,723 |
| The result of hypot32 is | the neighbour below the nearest number | 1,622,732 |
| | the neighbour above it | 190,312 |

On each base pair, in its eight orders and signs, hypot32c returned the nearest number. With `lo` left out of w it
missed on exactly the 1,080,321 pairs whose difference the sum had lost; `lo` is what gives that back (MEASURED, in the
same runs).

That there are no other pairs is argued on paper in the authors' workspace, not proved (ARGUED). The theorem does not
rest on it: it speaks of every pair of inputs.

</details>

## The gate

The folder's gate refuses ten plants, deliberately wrong copies (MEASURED, on one host; `THEOREMS.md` gives the run's
count and its console's sha256), written with its `gate.json` by `kernel/coq/hypot32c/plants/make_plants.py` from one
table, each with what it shows. Among them: the function without its correction, the function that steps the wrong way,
a statement whose overflow clause asks for at least 2^129, one with a negative result, and one that asks for a NaN
beside an infinity. A refusal shows that the gate rejects the planted file, not that the plant's claim is false.

## What it does not show

- That a compiler, a processor or a program in any language performs these operations in this order (`BOUNDARIES.md`,
  row B144). No C, HLSL or Rust text of `G_hypot32c` is in this tree. One Python text repeats its steps, the
  demonstration [demo/nearest](../../demo/nearest/README.md): on one host it gave the nearest number on every pair
  it was tried on, the 1,813,044 base pairs of row B145 among them (MEASURED, row B146). No theorem is about it.
- That storing the binary64 result as binary32 gives an infinity above the threshold: that is IEEE 754's conversion
  (row B143). Exception flags and other rounding modes.
- Anything about a NaN's payload, sign or quiet bit, or about two finite binary64 inputs of which one is not a binary32
  number (row B142). The model has one NaN, so +infinity beside a NaN is stated for a signalling NaN too; the hypotf of
  glibc and of LLVM returns a NaN there (READ, 2026-12-24).
- Any theorem about the published `hypot32`, `rsqrt32` or any other function. The counts above are measurements.

## Prior art

- **The method is known.** LLVM's C library (T. Ly, commit f1ec99f973bd, 2022) and CORE-MATH (A. Sibidanov, 2022)
  compute their binary32 `hypotf` in the same way: a binary64 square root of the sum of squares, and at a rounding
  boundary a correction by the sign of what the sum and the root lost. Both are written for every rounding mode, and
  neither file cites a machine-checked proof (READ on 2026-12-24: that commit; `libc/src/__support/math/hypotf.h` of
  llvm-project at commit 604e4ade, of 2026-02-10; CORE-MATH's `src/binary32/hypot/hypotf.c`, in a mirror). Nothing of
  LLVM's file was used here (DECLARED).
- **Machine-checked proofs exist.** Two projects in Lean 4 prove nearly this method, a binary64 root corrected at or
  beside a midpoint only, without a fused operation, for every pair of binary32 inputs, infinities and NaN included:
  Mathri (github.com/lifthrasiir/mathri, `hypotfCR_spec`, first committed on 2026-12-09) and as-if
  (github.com/phongndo/as-if, `hypotf_correct` and `hypotf_special`; its midpoint proof, by the argument of step 1
  above, first committed on 2026-12-20). By 2026-12-25 as-if proves its `hypotf` for the machine code of two builds,
  x86-64 and AArch64, and for its text in PTX, the intermediate language that NVIDIA's tools turn into GPU code, as
  well, over models of the instructions written by hand (READ on 2026-12-25, commit ce011d48). rattle
  (github.com/anthropics/rattle), a language with its own proof assistant, proves its `f32::hypot_nearest` for every
  pair too: it narrows the binary64 root where that is clear of a midpoint, and decides in whole numbers where it is
  not. FloatLib (Lean 4, arXiv:2609.19352) proves a hypotenuse taken from an exact sum correctly rounded in every IEEE
  binary format, for finite inputs. READ on 2026-12-24: statements and code, at commits 0e84c72b, f05ec44d and 3237c149,
  and FloatLib's `HypotProof.lean`. None was run here.
- N. Brisebarre, M. Joldes, P. Kornerup, E. Martin-Dorel and J.-M. Muller, "Augmented Precision Square Roots and 2-D
  Norms, and Discussion on Correctly Rounding sqrt(x^2+y^2)" (ARITH 2011): how near to a midpoint the root can lie, and
  when that allows correct rounding (the abstract's level only; the paper was not read).
- C. F. Borges, "An Improved Algorithm for hypot(a,b)", arXiv:1904.09481, and Algorithm 1014 of the ACM (2020): a
  correction of the rounded root in the same precision. Its fused form was right on every random binary64 pair
  tried, 10^9 in each of 31 tests, with no proof that it always is (READ: the preprint; the ACM paper was not read).
- TwoSum is Knuth's; the lemma used is Flocq's, as is Sterbenz' lemma (READ: `Model.v`).
- What is here: the statement and a Coq proof for this kernel's own graph, checked by the kernel's gate. Nothing here
  is claimed to be new.
