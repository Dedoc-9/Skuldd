<!-- SPDX-License-Identifier: AGPL-3.0-only -->
# RSQRT32CR: the rsqrt32 graph is correctly rounded on every positive finite binary32 input, in p32's model

The conclusion of the work on `kernel/coq/rsqrt32cr`, written by the assistant on 2026-12-25 (UTC). It is read with
`THEOREMS.md`, which lists what is proved and the folder gate's verdict. Every claim below carries its grade: PROVEN
(a theorem, checked), MEASURED (a run produced it), READ (read in a file), ARGUED (an inference), DECLARED (the
authors' word), NOT_MEASURED.

## What is proved

The statement `rsqrt32cr.RSQRT32CR_Statement.RSQRT32_CR`, in `kernel/coq/rsqrt32cr/RSQRT32CR_Statement.v`, is proved
by `rsqrt32cr.Final.RSQRT32_CR_proved`, which `kernel/coq/rsqrt32cr/Identity.v` types by the statement, on exactly the
four standard axioms that the `flocq4` tier rests on (PROVEN; the gate's Print Assumptions row). Read the statement
file, not this summary of it.

On every binary32 number x with 0 < x < 2^128, subnormal numbers included, the `rsqrt32` graph of `p32`, in that
folder's model (real numbers, rounded after each step), gives the binary32 number nearest to 1 / sqrt x, ties to even.
There is never a tie. The graph is unchanged. `p32`'s statement `RSQRT32` says less of
it (one of the two binary32 numbers beside 1 / sqrt x) and stays as it is.

Its status is **candidate**: proved, and not yet read by the owner as approved (`THEOREMS.md`). A proof shows that the
statement follows; it does not show that the statement is the right one.

## The proof

The graph takes the binary64 square root of x, the binary64 reciprocal of that, and narrows it to binary32. What follows
is PROVEN, in the files named.

1. **Scaling** (`Scale.v`). Every such x is a binary32 number r of [1, 4) times a power of four, and the graph and the
   true answer both scale by a power of two. [1, 4) holds 2^24 binary32 numbers.
2. **What a wrong answer needs** (`Base.v`). The number y before the last rounding satisfies |y sqrt r - 1| <= 1.6 /
   2^53. If y and 1 / sqrt r rounded to different binary32 numbers, a point halfway between two neighbours would lie
   between them, or be one of them. It is m / 2^25 with m odd, 2^24 < m < 2^25, and is at least as close to 1 / sqrt r
   as y is. Then some multiple of m^2 lies within 2^22 of 2^73.
3. **There is no such m** (`Walk.v`, `Part0.v` to `Part7.v`). Coq's kernel computes 2^73 modulo m^2 for each of the
   2^23 odd m, each from the one before, with whole numbers, and compares.

The least distance is 5,034,742, at m = 19,677,501; the next is 33,902,736, at m = 22,855,849; the proof needs more
than 2^22 = 4,194,304 (the two distances MEASURED outside this tree, by a direct division for each m; the first is a
theorem elsewhere, see "Prior art"). The inputs are 0x403A18E3 (about 2.907769) and 0x4009F038 (about 2.155287), and
each of them times a power of four.

Coq's virtual machine computes the eight parts when they are compiled; `coqchk` computes them again without it, by the
kernel's own conversion (the gate's coqchk rows; `BOUNDARIES.md`, row B001).

## The gate

The folder's gate refuses ten plants (MEASURED, on one host), written with its
`gate.json` by `kernel/coq/rsqrt32cr/plants/make_plants.py` from one table, each with what it shows. Among them: the
walk asked for a distance of 2^23, which is false at m = 19,677,501 and is refused in the part that holds this m; a
part that stops one number early; a statement that asks for the number below; and one that asks it of every real
number. A refusal shows that the gate rejects the planted file, not that the plant's claim is false.

## What it does not show

- Anything about x = 0, negative x, infinities and NaN, exception flags or another rounding mode.
- Anything at the IEEE binary64 layer as a theorem. That the IEEE 754 binary64 operations give the graph's value on
  every positive finite binary32 input is `ieee64`'s theorem (its part `IEEE_RSQRT32`). That they therefore give the
  nearest number is ARGUED: no theorem of this tree states the two together (`BOUNDARIES.md`, row B155).
- That a compiler, a processor or a program in any language performs these operations in this order.
- Any theorem about another function.

## Prior art

- **The key fact is known.** C. Iordache and D. W. Matula, "On infinitely precise rounding for division, square root,
  reciprocal and square root reciprocal" (14th IEEE Symposium on Computer Arithmetic, 1999), show that 1 / sqrt x is
  never exactly halfway between two neighbours (Observation 15) and bound how close it can come, which says how exact
  a computed value must be; this proof uses the same idea. The first fact is also Property 3.6 of G. Revy's thesis
  (Lyon, 2009) and Theorem 3 of C.-P. Jeannerod, N. Louvet, J.-M. Muller and A. Panhaleux, "Midpoints and exact points
  of some algebraic functions in floating-point arithmetic" (IEEE Transactions on Computers 60, 2011) (all READ).
- Table 2 of the 1999 paper gives 28 as the longest run of ones below a halfway point for 24 bits. Counted in whole
  numbers it is 27 (MEASURED outside this tree).
- **Programs that are right on every input exist.** C.-P. Jeannerod and G. Revy, "Optimizing correctly-rounded
  reciprocal square roots for embedded VLIW cores" (2009): binary32 in integer arithmetic, the error of the evaluation
  checked with Gappa, every input compared with two libraries (READ: their poster, not the paper). CORE-MATH has
  `rsqrtf` and checks its binary32 functions of one input on every input (DECLARED, its page). `rsqrtf` of LLVM's C
  library is this formula (READ: `libc/src/__support/math/rsqrtf.h` at commit 604e4ade); its sources hold a test of
  every input from 0 to infinity in four rounding modes (READ; no run of it was seen). FreeBSD's `rsqrtf` (2026) is
  another algorithm; early versions were wrong at 0x1.13e07pN with N odd, the second input above, since corrected
  (READ: its bugs 295089 and 295706).
- **Machine-checked proofs exist, one of them of these very steps.** as-if (Lean 4) proves that the binary64 square
  root, the binary64 reciprocal and the conversion to binary32 give the nearest binary32 number on every positive finite
  binary32 input (`AsIf/Optimizations/WideIEEE.lean`, theorem `positive`, 2026-12-21). Its `WideRoot.lean` proves the
  least distance named above, 5,034,742 at 0x403A18E3, and that no other pair comes as near (theorem `minimum`), from a
  checked table of the close cases, where the proof here walks over all 2^23 halfway points. as-if also proves an x86
  routine with these steps (`WideX86.lean`) and a second function, on every word, special values included
  (`real/AsIfReal/Rsqrt.lean`).
- In Lean 4 as well, Mathri proves a binary32 `rsqrtf` correctly rounded in every rounding mode on every word
  (`rsF_isRound` and `fn_spec`, first committed on 2026-12-20); its program corrects results near a rounding boundary
  with whole numbers. FloatLib proves its software reciprocal square root for any IEEE binary format, Azurite one for
  any precision, both in every rounding mode. (READ on 2026-12-24, as-if's first two files again on 2026-12-25; none was
  built here.)
- What is here: the same result as as-if's, stated and proved in Coq for this kernel's own graph, the plain formula with
  no correction step, on every positive finite binary32 input, to nearest, with the finite check computed by Coq's
  kernel. Nothing here is claimed to be new.
