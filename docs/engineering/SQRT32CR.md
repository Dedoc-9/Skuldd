<!-- SPDX-License-Identifier: AGPL-3.0-only -->
# SQRT32CR: the sqrt32 graph is correctly rounded on non-negative binary32 inputs, in p32's model

The conclusion of the work on `kernel/coq/sqrt32cr`, written by the assistant on 2026-12-05 (UTC) under the owner's
rulings GD-2 (a) and GD2-D (a) (adopted by their representation). It is read with `THEOREMS.md`, which lists what is
proved and the folder gate's verdict. The grades used below: PROVEN (a theorem, checked), MEASURED (a run produced it),
READ (read in a file), ARGUED (an inference), DECLARED (the authors' word), NOT_MEASURED.

## What is proved

The statement `sqrt32cr.SQRT32CR_Statement.SQRT32_CR`, in `kernel/coq/sqrt32cr/SQRT32CR_Statement.v`, is proved by
`sqrt32cr.SQRT32CR.sqrt32_cr`, which `kernel/coq/sqrt32cr/Identity.v` types by the statement, in Coq 8.20.1 with
Flocq 4.2.1, on exactly the four axioms of the `flocq4` tier (`THEOREMS.md`) (PROVEN; the gate's Print Assumptions
row). The gate's console prints no release; CI checks that its image has these two
(`ci/mathkernel/EXPECTED-TOOLCHAIN.txt`).
Read the statement file, not this summary of it:

    Definition SQRT32_CR : Prop :=
      forall x : R, format32 x -> 0 <= x -> g_sqrt32 x = RN32 (sqrt x).

`g_sqrt32` is the graph of `kernel/coq/p32/Graphs.v`, `narrow (RN64 (sqrt x))`: one binary64 square root, then the
kernel's narrowing to binary32 built from binary64 operations. SQRT32 (`p32`) states that this graph returns one of
the two binary32 values that bracket the square root (faithful rounding). SQRT32_CR states that on the same inputs it
returns the nearest one, ties to even (correct rounding). SQRT32 stays as it is.

Its status is in `README.md`, under Proved. A proof shows that the statement follows; it does not show that the
statement is the right one.

## The proof

Two steps, in `kernel/coq/sqrt32cr/SQRT32CR.v` (PROVEN):

1. T32, proved in `p32`, says `narrow v = RN32 v` for every binary64 value v. So `g_sqrt32 x = RN32 (RN64 (sqrt x))`.
2. Flocq's `round_round_sqrt_FLT` (module `Flocq.Prop.Double_rounding`) says that rounding the square root of a
   number of the format FLT(emin, p) to nearest in FLT(emin', p') and then to nearest in FLT(emin, p) gives the
   same result as one rounding to nearest in FLT(emin, p), when emin <= 0, p' >= 2p + 2, and emin' <= emin - p - 2
   or 2 emin' <= emin - 4p - 2. Here p = 24, p' = 53, emin = -149 and emin' = -1074, and the conditions used hold
   (53 >= 50 and -1074 <= -175).

## The gate

The folder's gate refuses its plants, deliberately wrong copies (MEASURED; `THEOREMS.md` names the run on the authors'
host). `kernel/coq/sqrt32cr/plants/make_plants.py` writes them and `gate.json` from one table: the statement
without `format32 x` (false: ARGUED, and evaluated outside Coq on 26 inputs by a reviewing agent's run listed in
`kernel/records/INDEX.md`), the statement with rounding down (false at x = 5), the double rounding lemma through 49 bits
(2p + 1, one bit short of the theorem's condition; false at x = 4 - 2^-22), that lemma admitted, that lemma as an axiom,
another statement under the name `SQRT32_CR`, and a proof from a recursion whose termination check is switched off. The
two counterexamples were found with exact arithmetic outside this tree (MEASURED; the runs are listed in
`kernel/records/INDEX.md`; each plant's entry in `gate.json` gives its numbers). A refusal shows that the gate rejects
the planted file, not that the plant's claim is false.

## What it does not show

- Anything about a processor's square-root instruction, a compiler, x87 or FMA contraction, floating-point flags or
  modes. The model's binary64 square root is the exact square root rounded to nearest; no row of the gate checks
  that a machine's square root returns that.
- Anything for an infinite or a NaN input: x is a real number.
- Anything for x < 0. There Coq's square root is 0, and `g_sqrt32` gives 0 as well, so the statement without the premise
  `0 <= x` would hold in the model (MEASURED once, outside this tree; `kernel/records/INDEX.md` lists the run) while a
  machine's square root returns NaN. The premise is kept so that the statement claims nothing the machine contradicts;
  the proof does not use it.
- Anything about the sign of a zero result, overflow, or inputs that are not binary32 values: the model is `p32`'s,
  Flocq's formats without an upper exponent bound, the sign of a zero not seen.
- Anything at the IEEE binary64 layer as a theorem. `ieee64.IEEE64_Statement.IEEE64` (its part `IEEE_SQRT32`) says
  that Flocq's IEEE binary64 operations, in the graph's order, return a finite value that denotes `g_sqrt32 x` for
  every binary32 x with 0 <= x <= FMAX32; with SQRT32_CR, that value is `RN32 (sqrt x)` there. That is ARGUED: no
  theorem of this tree states the two together (`BOUNDARIES.md`, row B116).
- Anything new about RSQRT32 and HYPOT32, whose statements claim faithful rounding only.

## Prior art

- IEEE 754 requires a correctly rounded square root (READ in a paper by J. Harrison, 2000; the standard's own text was
  not read). Computing a binary32 square root with a binary64 square root and one conversion is a known technique: the
  WebAssembly reference interpreter does it, and GCC and Go replace such a pair by one binary32 square root (READ: their
  sources, 2026-12-24). It is correct because double rounding is innocuous for the square root when the wider precision
  p' is at least 2p + 2. The course notes of W. Kahan with D. Goldberg (lecture 9, May 31, 1988, section 2, Theorem 1)
  prove this for radix 2 and show that 2p + 1 is not enough (READ). S. A. Figueroa, "When is double rounding
  innocuous?", ACM SIGNUM Newsletter 30(3):21-26, July 1995, gives the same condition (as the paper below reports; the
  original is behind a wall), and the same author's thesis, New York University, 2000, proves it (section 6.2.5, Theorem
  5; READ). These proofs leave out underflow.
- P. Roux, "Innocuous Double Rounding of Basic Arithmetic Operations", Journal of Formalized Reasoning 7(1):131-142,
  2014: the conditions proved in Coq, for any radix and with underflow, for the four basic operations and the square
  root; its conclusion names the case used here, binary32 through binary64. The proofs are part of Flocq, and
  `round_round_sqrt_FLT` (in the paper `double_round_sqrt_FLT`) is the theorem this proof uses (READ: the paper's text
  and the theorem in Flocq 4.2.1, by agents of the authors' model family, 2026-12-05 and 2026-12-24; the theorem's use,
  PROVEN by the gate).
- S. M. Rump, "IEEE754 Precision-k Base-beta Arithmetic Inherited by Precision-m Base-beta Arithmetic for k < m", ACM
  Transactions on Mathematical Software 43(3), 2016, treats both steps of this graph with proofs by hand: a narrowing
  that uses only the wider format's operations, with overflow, NaN, infinity and signed zeros (Theorem 3.5), and the
  square root (Lemma 4.7), where 4 - 2^-22 is, up to even powers of two, the one input on which 2p + 1 bits fail
  (READ: the author's version, 2026-12-24).
- Two projects proved this step by machine for binary32 through binary64 before this folder's statement of 2026-12-05:
  proof2weights (C. C. Norton, Coq), from the same Flocq theorem on 2026-08-18, and on 2026-09-17 for Flocq's IEEE 754
  values too, with infinities, NaN and signed zeros; and LeanExe (Lean 4), on 2026-10-28, for every 32-bit word, against
  a definition of the root in integers. Both narrow by a conversion, not by arithmetic. Also in Lean 4, mpfx-lean
  (2026-07-16, radix 2) and FloatSpec, a port of Flocq, prove Roux's theorem (READ: their sources, 2026-12-24).
- S. Boldo and G. Melquiond, "Emulation of a FMA and correctly rounded sums: proved algorithms using rounding to
  odd", IEEE Transactions on Computers 57(4):462-471, 2008: after a first rounding to odd, two extra bits are enough
  for a second rounding, to nearest even, to be correct (Theorem 3, proved in Coq). Not used here (READ: the authors'
  version, 2026-12-24).
- What this adds to them: the statement for this kernel's own graph, through its own narrowing (T32), checked by the
  kernel's gate. The theorems that do the work are Flocq's: `round_round_sqrt_FLT` and, inside T32 from 2^-126 up,
  `Veltkamp_Even`, S. Boldo's Coq proof of the splitting of G. W. Veltkamp and T. J. Dekker (1971).
