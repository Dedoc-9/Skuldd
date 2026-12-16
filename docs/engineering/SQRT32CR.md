<!-- SPDX-License-Identifier: AGPL-3.0-only -->
# SQRT32CR: the sqrt32 graph is correctly rounded on non-negative binary32 inputs, in p32's model

The conclusion of the work on `kernel/coq/sqrt32cr`, written by the assistant on 2026-12-05 (UTC) under the owner's
rulings GD-2 (a) and GD2-D (a) (adopted by their representation). It is read with `THEOREMS.md`, which lists what is
proved and the folder gate's verdict. Every claim below carries its grade: PROVEN (a theorem, checked), MEASURED (a
run produced it), READ (read in a file), ARGUED (an inference), DECLARED (the authors' word), NOT_MEASURED.

## What is proved

The statement `sqrt32cr.SQRT32CR_Statement.SQRT32_CR`, in `kernel/coq/sqrt32cr/SQRT32CR_Statement.v`, is proved by
`sqrt32cr.SQRT32CR.sqrt32_cr`, which `kernel/coq/sqrt32cr/Identity.v` types by the statement, in Coq 8.20.1 with
Flocq 4.2.1, on exactly the four standard axioms that every closing theorem of `THEOREMS.md` rests on (PROVEN; the
gate's Print Assumptions row). No console in this tree prints a release: Coq's, 8.20.1, is READ from
`kernel/records/dxsqrt32/TOOLCHAIN.txt`, whose image the anchored run used (the run's host record, kept outside this
tree, names its id; the 297 outside libraries the two share have equal sha256); Flocq's, 4.2.1, was printed from
the image's `Version.v` by an unanchored rehearsal outside this tree, and is DECLARED here. Read the statement
file, not this summary of it:

    Definition SQRT32_CR : Prop :=
      forall x : R, format32 x -> 0 <= x -> g_sqrt32 x = RN32 (sqrt x).

`g_sqrt32` is the graph of `kernel/coq/p32/Graphs.v`, `narrow (RN64 (sqrt x))`: one binary64 square root, then the
kernel's narrowing to binary32 built from binary64 operations. SQRT32 (`p32`) states that this graph returns one of
the two binary32 values that bracket the square root (faithful rounding). SQRT32_CR states that on the same inputs it
returns the nearest one, ties to even (correct rounding). SQRT32 stays as it is.

Its status is **candidate**: proved, and not yet read by the owner as approved (`THEOREMS.md`). A proof shows that
the statement follows; it does not show that the statement is the right one.

## The proof

Two steps, in `kernel/coq/sqrt32cr/SQRT32CR.v` (PROVEN):

1. T32, proved in `p32`, says `narrow v = RN32 v` for every binary64 value v. So `g_sqrt32 x = RN32 (RN64 (sqrt x))`.
2. Flocq's `round_round_sqrt_FLT` (module `Flocq.Prop.Double_rounding`) says that rounding the square root of a
   number of the format FLT(emin, p) to nearest in FLT(emin', p') and then to nearest in FLT(emin, p) gives the
   same result as one rounding to nearest in FLT(emin, p), when emin <= 0, p' >= 2p + 2, and emin' <= emin - p - 2
   or 2 emin' <= emin - 4p - 2. Here p = 24, p' = 53, emin = -149 and emin' = -1074, and the conditions used hold
   (53 >= 50 and -1074 <= -175).

## The gate

The folder's gate refuses seven plants (MEASURED, on one host; its run is named in `THEOREMS.md`), written with its
`gate.json` by `kernel/coq/sqrt32cr/plants/make_plants.py` from one table, each with what it shows: the statement
without `format32 x` (false: ARGUED, and evaluated outside Coq on 26 inputs by a reviewing agent's run listed in
`kernel/records/INDEX.md`), the statement with rounding down (false at x = 5), the double rounding lemma through 49 bits
(2p + 1, one bit short of the theorem's condition; false at x = 4 - 2^-22), that lemma admitted, that lemma as an axiom,
another statement under the name `SQRT32_CR`, and a proof from a recursion whose termination check is switched off. The
two counterexamples were found with exact integers outside this tree (MEASURED; the runs are listed in
`kernel/records/INDEX.md`; each plant's entry in `gate.json` gives its numbers). A refusal shows that the gate rejects
the planted file, not that the plant's claim is false.

## What it does not show

- Anything about a processor's square-root instruction, a compiler, x87 or FMA contraction, floating-point flags or
  modes. The model's binary64 square root is the exact square root rounded to nearest; no row of the gate checks
  that a machine's square root returns that.
- Anything for x < 0. There Coq's square root is 0, and `g_sqrt32` gives 0 as well, so the statement without the premise
  `0 <= x` would hold in the model (MEASURED once, outside this tree: without the premise, the same proof, with the
  premise's binder removed, compiled on the four axioms; the run is listed in `kernel/records/INDEX.md`) while a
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

- IEEE 754 requires a correctly rounded square root (not read here in the standard's text). Computing a binary32 square
  root with a binary64 square root and one conversion is a known technique (DECLARED); it is correct because double
  rounding is innocuous for the square root when the wider precision p' is at least 2p + 2. S. A. Figueroa, "When is
  double rounding innocuous?", ACM SIGNUM Newsletter 30(3):21-26, July 1995, gives that condition for radix 2, without
  underflow (as the paper below reports; the original was not read).
- P. Roux, "Innocuous Double Rounding of Basic Arithmetic Operations", Journal of Formalized Reasoning 7(1), 2014:
  the conditions proved in Coq, with underflow, for the four basic operations and the square root; the proofs are
  part of Flocq, and `round_round_sqrt_FLT` is the theorem this proof uses (READ: the paper's text, by a reviewing
  agent of the authors' model family, 2026-12-05; the theorem's use, PROVEN by the gate).
- S. Boldo and G. Melquiond, "Emulation of a FMA and correctly rounded sums: proved algorithms using rounding to
  odd", IEEE Transactions on Computers 57(4), 2008: a first rounding to odd makes a second rounding correct with
  a smaller margin. Not used here, and not read here: cited for orientation (its existence and title were checked).
- What this adds to them: the statement for this kernel's own graph, through its own narrowing (T32), checked by the
  kernel's gate. The theorem that does the work is Flocq's.
