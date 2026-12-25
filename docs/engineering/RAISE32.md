<!-- SPDX-License-Identifier: AGPL-3.0-only -->
# RAISE32: exp, ln, sine and cosine with the nearest binary32 number wherever the true value is clear

The conclusion of the work on `kernel/coq/raise32`, written by the assistant on 2026-12-24 (UTC). It is read with
`THEOREMS.md`, which lists what is proved and the folder gate's verdict. Every claim below carries its grade: PROVEN
(a theorem, checked), MEASURED (a run produced it), READ (read in a file), ARGUED (an inference), DECLARED (the
authors' word), NOT_MEASURED.

**Where the nearest number is wanted, and the input lies in the range below, these are the expressions to use:** by
proof they give it on every clear input, and by measurement every input is clear. The expressions do not test the range
of their input; outside it the result can be wrong. The tree holds no program of them. The published functions stay as
they are, with their statements (one of the two binary32 numbers beside the true value). They miss the nearest number
on so many inputs (MEASURED outside this tree, on every input of the ranges; `BOUNDARIES.md`, row B162):

| Published | Misses the nearest number on | The corrected form | Its range |
|---|---:|---|---|
| `exp32` | 1,714 inputs | `exp32d` | from -13627828 / 2^17 to 11629079 / 2^17 (about -103.97 to 88.72) |
| `log32` | 383 inputs | `log32c` | every positive finite binary32 number |
| `sin32` | 144 inputs | `sin32c` | up to the first binary32 number above pi/2, in absolute value |
| `cos32` | 15,688 inputs | `cos32c` | up to the last binary32 number below pi, in absolute value |

**The names.** `sin32c` and `cos32c` take x in radians, up to about pi/2 and pi. `sincos32c` is another function: the
sine and cosine of 2 pi x. Unlike `hypot32c`, these four are proved nearest only where the true value is clear.

## What is proved

The statement `raise32.RAISE32_Statement.RAISE32`, in `kernel/coq/raise32/RAISE32_Statement.v`, is proved by
`raise32.Final.RAISE32_proved`, which `kernel/coq/raise32/Identity.v` types by the statement, on exactly the four
standard axioms that the `flocq4` tier rests on (PROVEN; the gate's Print Assumptions row). Read the statement file,
not this summary of it. The functions are the expressions of `Steps.v`, computed with Flocq's IEEE 754 binary64
operations, rounding to nearest even. For every binary32 number in a function's range:

- the result is a finite binary64 number, and its value is one of the two numbers of binary32's format beside the true
  value v (v itself where v is one of them);
- its value is a finite binary32 number, at most the largest one in size, so storing it as binary32 changes nothing and
  gives no infinity;
- **if v is clear, the result is the number of that format nearest to v**, ties to even. Clear means that everything
  within e |v| of v rounds to one and the same number; e is 1.25 (exp), 73/2048 (ln) and 9/64 (sine, cosine) times
  2^-53.
- For |x| at most 2^-12 the sine's result is the nearest number without that condition: it is x.
- **If every input of the four ranges is clear, every result is the nearest number.** That every input is clear is not
  proved: the next section says what was measured.
- Beside `exp32d`'s range: for every binary32 number above it the nearest answer is an infinity, for every one below it
  0. That `exp32d` gives them is not stated.

Its status is **candidate**: proved, and not yet read by the owner as approved (`THEOREMS.md`). A proof shows that the
statement follows; it does not show that the statement is the right one.

## What is measured, and not proved

That every input is clear. Two programs with whole-number arithmetic, of different construction, measured how far v
lies from the nearest halfway point between two binary32 numbers, for every input of the four ranges but these:
|x| < 2^-64 for exp, |x| < 2^-12 for sine and cosine, and x = 1 for ln. There the nearest halfway point is at least 33
parts of 2^-53 away, by an argument, and ln 1 is 0 (MEASURED and ARGUED outside this tree, 2026-12-23). The four
closest inputs were measured once more with 80 digits (MEASURED outside this tree, 2026-12-24); the figures are cut
off, not rounded:

| Function | "Clear" needs, in parts of 2^-53 | The nearest halfway point of any input | At the input |
|---|---:|---:|---|
| exp | 1.25 | 1.2791 | -14.56709 (bits C16912CD) |
| ln | 0.0357 | 0.03647 | 1.27837837e23 (bits 65D890D3) |
| sine | 0.1407 | 2.6319 | 0.475609273 (bits 3EF3830F) |
| cosine | 0.1407 | 0.9095 | 0.00881955586 (bits 3C107FE6) |

Each closest input lies further from a halfway point than "clear" needs; the room is smallest for ln. The theorem names
the measured fact as a condition (`RAISE32_CLEAR`), proves what follows from it, and does not say that it holds.

## The functions and the proof

`log32c`, `sin32c` and `cos32c` split the answer into a large part a and a small part b, and round a + b once to
binary32. Where the binary64 sum of the two is a tie, the part that the sum lost decides (`narrow2` in `Steps.v`;
`OneRound.v`). `exp32d` takes 2^(k/32) from a list in two parts, multiplies by a short polynomial, scales by a power
of two and narrows once.

Each operation's rounding error is bounded by Flocq's half-unit lemma, what a polynomial leaves out by calculus. The
constants are checked in whole numbers, each division rounded outward: the list of `exp32d` by five squarings, ln 2
and the list of `log32c` by sums for e^x (`Sums.v`), pi/2 and the lists of sine and cosine by sums for these two
(`TrigSums.v`). No tactic that computes with intervals is used. (READ: the files named.)

## The gate

The folder's gate refuses sixteen plants (MEASURED, on one host), written with its `gate.json` by
`kernel/coq/raise32/plants/make_plants.py` from one table, each with what it shows. Among them: the sine with its sign
turned for the wrong inputs; a list of `exp32d` with one last digit changed; a statement that asks for the number
below; one that drops the condition that the input is finite; one that promises the nearest number without the
condition that every input is clear; and an upper bound that is rounded down. A refusal shows
that the gate rejects the planted file, not that the plant's claim is false.

## What it does not show

- That every input is clear (above).
- Anything about inputs outside the ranges, infinities, NaN, the sign of a zero result, exception flags or another
  rounding mode.
- That a compiler, a processor or a program in any language performs these operations in this order.
- Any theorem about the published `exp32`, `log32`, `sin32` and `cos32`. The counts above are measurements.

## Prior art

- **Stronger results exist.** Four public projects state the nearest number for these four functions as a theorem, on
  the ranges above, with nothing left to a measurement (READ: pages and statement files, 2026-12-24; none was run
  here). Mathri (`expf_cr`, `logf_cr`, `sinf_cr`, `cosf_cr`; what it needs about the hard inputs stands apart as
  axioms, as "clear" does here, and an optional build proves them) and as-if (`expf_correct`, `logf_correct`,
  `sinf_correct`, `cosf_correct`), both in Lean 4, with C programs, of December 2026: for every binary32 input.
  FloatLib (Lean 4): for finite inputs in every IEEE binary format, in software. rattle (a language with its own proof
  assistant, a research preview): exp and ln on every input, sine and cosine up to 6.5.
- The design of `exp32d`, a list of 2^(j/32) in two parts and a short polynomial, is P. T. P. Tang's (1989).
  J. Harrison proved in HOL Light that Tang's binary32 form errs by less than 0.54 units in the last place, 0.77 where
  the result is subnormal (READ). A faithful binary64 exponential is proved in Coq (Faissole and others, 2024).
- Such lists, and a small second part for the hard cases, are usual for the other three too (Tang, 1990 and 1991).
- CORE-MATH, RLIBM and LLVM's libc give correctly rounded programs, each run on every binary32 input (READ:
  `docs/paper/SYSTEM-GUARANTEES.md`, section 7; for RLIBM, arXiv:2504.07409). LLVM's `logf` treats the input 65D890D3
  as a special case (READ): others found it hard too.
- What is here: a Coq proof on Flocq for this kernel's own expressions. It proves less than Mathri, as-if, FloatLib
  and rattle do, and it gives no program. Nothing here is claimed to be new.
