<!-- SPDX-License-Identifier: AGPL-3.0-only -->
# Limitations of the kernel, stated plainly

What the kernel's statements, proofs and measurements do not give. A reader should take this file with
[THEOREMS.md](../../THEOREMS.md): that file lists what is proved, this one what is not.

## The radian and logarithm functions (folders sin32, cos32, log32)

- **Proved about Coq graphs only.** Their statements are about graphs over Flocq's real-number model (no overflow, one
  zero). This tree holds no IEEE-level statement, native program, exhaustive sweep or backend of them. SIN32 covers
  binary32 x with |x| <= 13176795 / 2^23 and COS32 |x| <= 13176794 / 2^22, in radians (a little more than a quarter
  turn and a little less than a half turn each way); LOG32 covers 0 < x < 2^128. Like the five below, they state no
  rule for the sign of a zero, for infinite or NaN inputs, or for overflow. They do not say which of the two
  neighbouring binary32 numbers comes back: outside this tree log32 was found to miss the nearest number on 383 inputs
  of its range, sin32 on 144 and cos32 on 15,688 (MEASURED, `BOUNDARIES.md` row B162). `log32c`, `sin32c` and `cos32c`
  of the folder raise32 are the ones to use where the nearest number is wanted.

## The five older functions (folders f32, p32, p32r, exp32, exp32r, exp32a, ieee64, compose)

- **No rule for the sign of a zero result, for infinite or NaN inputs, or for overflow.** Their statements speak of
  finite inputs within stated domains (numbers of the binary32 format; for narrow, binary64 values); what the functions
  return outside those premises is not stated, so nothing is claimed there. No statement says that the values in between
  are finite, or that a conversion to binary32 returns the result (`BOUNDARIES.md` rows B016 and B021).
- **hypot32 is faithful, not always the nearest number.** It misses the nearest binary32 number on 3,618,773,080
  ordered pairs of finite inputs, of about 1.83 x 10^19 (MEASURED outside this tree; that there are no others is
  argued outside it, not proved; `BOUNDARIES.md` row B145). `hypot32c` is the one to use where the nearest number is
  wanted ([docs/engineering/HYPOT32C.md](../../docs/engineering/HYPOT32C.md)); it is a function in Coq, and no
  statement is about a program text of it. For exp32 no statement says which of the two neighbouring numbers comes
  back, and it misses the nearest one on 1,714 inputs (MEASURED, row B162): `exp32d` of the folder raise32 is the one
  to use there. For rsqrt32 `rsqrt32cr` says it.
- **Only sqrt32, rsqrt32 and exp32 were swept on every finite input of their domains.** narrow was run at five binary64
  values per finite binary32 number, leaving out values of magnitude at or above the largest, and hypot32 on samples
  only (`verdandi/mathkernel/F32/CLAIMS.md`, section 6). The sweeps skip infinite and NaN inputs.

## The turns kernel (folders sincos32, sincos32i, sincos32z, sincos32n)

- **Turns, not radians.** A caller with radians divides by 2 pi first, and that rounds; nothing here covers it. From
  |x| = 2^21 on every result is exactly 0, 1 or -1.
- **Its law on 32-bit patterns is stated, not proven in this tree.** The law (patterns in and out, both conversions on integer
  bits, the one NaN pattern 0x7FC00000, the sign of every zero, on a finite input every intermediate finite and of
  moderate size) is written and checked to compile, and it is measured on all 2^32 inputs through a C transcription (not
  in this tree), shown equal bit for bit to Coq's evaluation of the law at 2,096 patterns; this tree holds no proof of
  it, and its statement is withheld from this tree until an independent reviewer has written a blind formalisation of
  the same convention and a gated proof shows that the law implies it (`BOUNDARIES.md` row B050).
- **Faithful, not correctly rounded.** Every finite result is one of the two binary32 numbers around the real value, or
  the value itself where it is one. The exhaustive measurement found 762 sine and 14,556 cosine results, of
  4,278,190,080, that are faithful but not the nearest.
- **NaN payloads and signs are not kept.** By the law, every infinite or NaN input gives the single pattern 0x7FC00000.
- **Floating-point exception flags are not specified**, on the condition that every exception is masked; when the
  printed backends exist, each will refuse at entry a state with any exception unmasked or a rounding mode other
  than round-to-nearest-even, and will report flush-to-zero and denormals-are-zero, to which the integer-bit
  conversions should make the turns kernel immune (ARGUED from the measured ranges of its intermediate values on finite inputs, each a zero or of magnitude in [2^-400, 2^400); no run has had either mode on).

## Floor and ceiling (folders floor32, ceil32, rti32, order32, bits32, fclink)

- **Proved about Flocq's binary64 operations, not about a program.** FLOOR32 and CEIL32 speak of binary32 numbers
  held in binary64 and of Flocq's IEEE binary64 operations in round to nearest even. They say nothing about the
  widening of a binary32 input to binary64 or the store of the result to binary32, nor about a compiler, a processor
  or a program in any language. BITS32 models the widening (`widen32`) and the binary32 result over Flocq's Binary
  binary32 and its Bits encoding; that a processor's widening is `widen32`, or that its store returns that binary32,
  is not stated. FCLINK proves that this tree's printer (`kernel/coq/fclink/CPrint.v`), applied to the two shapes, gives
  the C text that `kernel/coq/fclink/KernelText.v` quotes from the sweep program `kernel/coq/fclink/sweep_fc2.c` (the
  gate checks that `KernelText.v` is what `kernel/coq/fclink/gen_kernel_text.py` prints from that program; that its
  strings are the lines' bytes is argued from the generator, `BOUNDARIES.md` row B067); what that C text means is
  declared, not proved, and no statement speaks of a compiler or a processor.
- **Inputs that are not binary32 numbers are not covered**: the branch for magnitudes of 2^23 or more returns its
  input unchanged, and for such an input that need not be a whole number. RTI32, ORDER32 and BITS32 say nothing of
  what floor32 and ceil32 return on a finite input whose value is not in the binary32 format either.
- **One NaN, no flags.** Flocq's `BinarySingleNaN` has one NaN, so "an infinite or NaN input is returned as it is"
  says nothing of NaN payloads, the quiet bit or signalling NaNs. Exception flags are not stated: Flocq's operations
  carry none, and `x + 1.5 * 2^52` may be inexact where IEEE's round-to-integral raises nothing. BITS32 states the
  bits of its integer specification SPEC32 on every pattern, NaN patterns included (the quiet bit set, every other bit
  kept), and that the program's results have SPEC32's bits on every pattern that is not a NaN; which NaN the program
  returns for a NaN pattern is not stated. What was measured, on one host: `BOUNDARIES.md`, row B075.
- **Denormals-are-zero must be off.** With that processor mode on, programs of floor32 and ceil32 that convert through
  C's casts gave other results on 8,388,607 subnormal inputs of each function. One caller that converts on the integer
  bits did not (MEASURED on one host, `BOUNDARIES.md` rows B065 and B075).
- **Order on values, not on NaN bits.** ORDER32 states how floor32's and ceil32's results are ordered on binary32
  inputs (as real numbers, under Flocq's `Bleb`, and under IEEE 754's totalOrder read on values that are not NaN) and
  how the two functions relate; it says nothing of what a NaN carries. On bit patterns, totalOrder puts a positive
  signalling NaN below its quieted result, so floor32(x) <= x fails there, and x <= ceil32(x) fails on a negative one
  (reported by a research agent of the authors' family, measured on one host). That `fc_total_nn` reads clauses a) to c)
  of IEEE 754-2008's 5.10 correctly is trusted.
- **Tied to IEEE 754's text only through a transcription.** `FL_IEEE` and `CL_IEEE` say the computation equals
  Flocq's `Bnearbyint` toward minus and plus infinity. RTI32 adds that the computation meets IEEE 754's
  roundToIntegralTowardNegative and roundToIntegralTowardPositive clauses as transcribed, and that `Bnearbyint` is
  exactly those clauses. The transcription is of a paraphrase of the 2008 text, which this project's research read
  from an unofficial copy, and no one has set it beside the standard's text (2008 or 2019): that it says what the
  standard says is trusted, as RTI32's header says, not proved.

## The ray line over F_7 (folders rayline7, rayline7s, rayline7w)

- **F_7, and points over F_4.** The tables are over F_7 with its cubes divided out and have no zero entry. The points
  lie in a plane (rank 2), over F_7 or, in RAYLINE7 and RAYLINE7S, over the field of four elements. RL7_CODE speaks of
  eight things and of numbers below 3^20. Over F_13 with its cubes divided out, the like of RAYLINE7's first part (every
  passing table comes from points) is reported to fail (two scripts that agree, neither in this tree). Nothing is
  stated for any other field.
- **The law and the sweep are not Coq.** The record's Orlog law and C sweep agree with the proof's word list; that
  they compute the statement's definitions is argued.

## Cubic classes and sums of cubes (folders cubicsign, cubesum7)

- **Primes up to 999 only.** CUBICSIGN states, for the primes p up to 999 with p mod 3 = 1, when the cubic classes are
  thin, Gauss's count of consecutive cubes, and that the count's L and M exist; for a larger prime none of the three is
  stated or measured (`BOUNDARIES.md` row B129).
- **Divisibility, not Fermat.** CUBESUM7 is about Coq's unbounded integers, not a fixed-width type; of x^3 + y^3 =
  z^3 it states only that 7 divides x y z, not that there is no solution with x y z nonzero (row B131).
- **Proofs by computation.** Each proof rests on a computation (a check of every prime p up to 999 with p mod 3 = 1; the
  343 triples of remainders mod 7), run by Coq's virtual machine when the proof is compiled and checked again by coqchk,
  by the authors' statement without that machine (rows B001, B128 and B130).

## Gauss's counts and an autocorrelation (folders cubicclass, cubicacf)

- **Primes up to 999 for the counts.** CUBICCLASS states the labels (COVER) and the shift rule (SHIFT) for every
  prime p with p mod 3 = 1, given L and M with 4p = L^2 + 27 M^2 and L mod 3 = 1. That such L and M exist, and Gauss's
  nine counts at shift 1, it states for p up to 999 only; CUBICACF states the autocorrelation for such p up to 999 only
  (`BOUNDARIES.md` rows B133 and B136).
- **Labels, not cubes.** The labels are fixed by tests on u^((p-1)/3) chosen by L and M; that label 0 falls
  exactly on the cubes is not stated, and CUBICACF counts over a formal cube root of unity, not over the complex
  numbers (rows B134 and B137).
- **Proofs partly by computation.** COVER and SHIFT have elementary proofs for every such prime; Gauss's counts for p up
  to 999, on which the autocorrelation rests, end in computations run by Coq's virtual machine when the proof is
  compiled and checked again by coqchk, by the authors' statement without that machine (rows B001, B132 and B135).

## Newer folders, from dxsqrt32 to basic32

The folders `dxsqrt32`, `sqrt32cr`, `sincos32c`, `sincos32j`, `hypot32c`, `rsqrt32cr`, `raise32`, `sf64`, `sf64f`,
`sf64c`, `mulhi128`, `walk64`, `sightline`, `onewall`, `every32`, `side32`, `sincos32c_fast`, `xmul64` and `basic32`.

- **sincos32c and sincos32j rest on CRQ_CLEAR.** Their folders prove the rounding only if this finite check holds. A
  long gate, started by hand, proves it, and with it `SINCOS32_CR` without a condition; no CI run on a push does
  (`kernel/longgate/sincos32c/README.md`).
- **dxsqrt32 is about a Coq model**, not about a shader, a driver or a device.
- **sqrt32cr is about the graph**, for finite x >= 0, not about IEEE operations or a program.
- **rsqrt32cr is about the graph**, for finite x > 0, not about IEEE operations or a program.
- **raise32 is nearest where the value is clear.** That every input of its ranges is clear is measured outside this
  tree, for the smallest inputs argued, and not proved. Its functions hold no range test: outside the ranges the result
  can be wrong. No program text is in this tree ([docs/engineering/RAISE32.md](../../docs/engineering/RAISE32.md)).
- **sf64 and sf64f are about models in Coq**; sf64c ties one C text to them, by a meaning of C that its authors wrote
  down. That a compiler keeps to that meaning is tested, not proved. No exception flag, no rounding mode but to nearest,
  one NaN ([docs/engineering/SF64.md](../../docs/engineering/SF64.md)).
- **mulhi128 is one step of crql.h, not crql.h.** Its four printed texts are tied to one program, by meanings of the
  four languages that its authors wrote down. Only the test of `demo/printed/` uses them in
  this tree ([docs/engineering/MULHI128.md](../../docs/engineering/MULHI128.md)).
- **hypot32c returns a binary64 value.** Its store to binary32 is not stated.
- **walk64 is about formulas**, copied by hand from two Rust texts of Verðandi, and not about these texts
  ([docs/engineering/WALK64.md](../../docs/engineering/WALK64.md)).
- **sightline and onewall are about the plane and about definitions in Coq**, not about a program, walls that end at a
  height, or time ([docs/engineering/SIGHTLINE.md](../../docs/engineering/SIGHTLINE.md)).
- **every32 is about models on 32-bit whole numbers**, not about a program text in C or for a shader. It says what comes
  out for every pattern; for exp, ln, sine and cosine the nearest number only where the value is clear, as raise32. No
  exception flag, one NaN ([docs/engineering/EVERY32.md](../../docs/engineering/EVERY32.md)).
- **Its dot product follows a C text, `dot32.h`, by reading.** It holds for at most 65,535 terms, all parts of a split
  sum counted together, which the text cannot check. Nothing is said about threads that add to shared words. An infinity
  among the inputs gives the NaN, not what IEEE 754 gives.
- **side32 leaves the side open where the true value is not apart from the answer.** That it is apart at every input of
  exp, ln, sine and cosine is measured outside this tree, not proved; the roots have no condition
  ([docs/engineering/SIDE32.md](../../docs/engineering/SIDE32.md)).
- **sincos32c_fast says that two texts agree**, for angles in turns: a Coq copy of `crqf_sincos` and crq. That crq is
  nearest is the statement of sincos32c; that the copy follows the C text is read; its function for many inputs is not
  in the copy ([docs/engineering/SINCOS32C-FAST.md](../../docs/engineering/SINCOS32C-FAST.md)). `sin32c` and `cos32c`,
  in radians, are other functions.
- **xmul64 is about formulas**, copied by hand from the four texts of Ørlǫg, and not about these texts; and about the
  product of two Fix numbers only ([docs/engineering/XMUL64.md](../../docs/engineering/XMUL64.md)).
- **basic32 is about steps written in Coq**, with no text in another language. Where the numbers that go in and the
  answer are finite, it says that the rest of the operation is one more binary32 number, not how to compute it; for
  times, divide and the root this leaves out very small numbers, below 2^-102 in size
  ([docs/engineering/BASIC32.md](../../docs/engineering/BASIC32.md)).
- More: their notes in `docs/engineering/`, and `BOUNDARIES.md`.

## Everything

- **Who wrote and read them.** Every statement was written, and every proof made and Coq's checks of it run, by AI
  assistants working for the owner. `README.md`, under Proved, says which statements the owner has read and approved as
  stated; `docs/GUARANTEES-LEDGER.md`, under Outside reading, says which ones a model outside the authors' family has
  read. Of the noaxiom tier's statements only RL7_CODE, XMUL64 and WALK64 had a reader besides the author: the first two
  a model of the same family, the third two models outside it. On 2026-12-30 agents of the same family compared the
  README's words for every folder with its statement file, which tests the words and not the statements. No reading of a
  statement by a human third party is on record, nor a secondary verification with acceptance by one, which would be
  useful further support.
- **One host for most measurements, one Coq release.** The authors ran each measurement on one host, most of them with
  one compiler. The Linux CI repeats some of them on GitHub's machines, with a second build of the same releases of Coq
  and Flocq: the folder gates, the examples, the floor32/ceil32 sweep, the floating-point guard, the C step of
  dxsqrt32's model check, the check of the page on crql.h and that of the printed texts
  (`docs/engineering/MATHKERNEL-LINUX-CI.md` lists runs that held). Coq's known bugs, and what covers them: the
  paper's section 5.5 (`docs/paper/SYSTEM-GUARANTEES.md`).
- **Whose anchor.** CI gives each folder's gate the sha256 of its freeze list as the owner computed it
  (`kernel/coq/ANCHORS.md`). The gate runs on the authors' host that `THEOREMS.md` names for the first thirteen folders
  and for `walk64`, `sightline`, `onewall`, `every32`, `side32`, `sincos32c_fast`, `xmul64` and `basic32` had hashes
  that the authors computed; the owner set the same values later. Of all folders, only `sincos32i` and `sincos32z` have
  passed the minimal harness, which reads coqchk's whole summary; it was given the owner's own hashes.
- **No statement speaks of a compiler, a processor or an exception flag, and only those of `sf64c` and `mulhi128` say
  what a program's text gives**, by meanings of C, Rust, Python and Ørlǫg that the authors wrote down in Coq. What that
  leaves to trust: [README.md](../../README.md), under What is trusted.
- **No library of the kernel exists yet in C, Rust, Python or Ørlǫg**; the printers that would make them are
  designed, not built. Printers inside Coq exist for single programs only: those of `sf64c` and `mulhi128`, and
  `kernel/coq/fclink/CPrint.v`, which prints the C text of floor32 and ceil32.
  That this text means the computation is declared, not proved, and the sweep program that holds it is a test, not a
  library. `kernel/coq/sincos32c/crql.h` is a C and HLSL text of the integer turns kernel crq, written by hand:
  CRQL_LIMB is about its Coq transcription, and that the transcription follows the text is read, not proved
  (BOUNDARIES.md row B121).
- **No check compares the records in `kernel/records/` with their index.** `kernel/records/INDEX.md` lists each record
  by name and sha256 (those of `rayline7/` are in that folder's `README.md`). CI holds each record only to the sha256
  that `CHANGES-AFTER-IMPORT.md` gives it (`tools/check_manifests.py`), so a change to both passes.
- **Where each proof stops**, what covers the part beyond and where proof picks up again, one row per stop: the
  boundary map, [BOUNDARIES.md](../../BOUNDARIES.md). A check that CI runs (`tools/ci/check_boundaries.py`) holds
  every proved statement to a well-formed row there; it does not show that a row is true.
- **Comments in frozen files.** Frozen bytes never change, so some comments are out of date or cite files that are not
  in this tree: drafts, prototypes, measurements and hash records of the authors' workspace. fclink's `TRUSTED.md` and
  `PLANTS.md` are among them; what the first declared, brought to the proved state, is in
  `kernel/notes/FCLINK-TRUSTED-2026-11-22.md`. Line 1 of most freeze lists says that an older `FROZEN.txt` is kept
  beside it: some folders hold none here (those of f32, p32, p32r, exp32 and exp32r are beside Verðandi's copies in
  `verdandi/mathkernel/F32/`), and where there is one, it says itself when it was written. [README.md](../../README.md),
  under Proved, says where the corrections stand, and which statements are approved, whatever their headers say. These
  corrections stand only here, but for the one on lemma L11, which `kernel/coq/sincos32c/NOTE-crql-2026-12-07.md` gives
  too (READ; they concern comments, and no definition or theorem changes):
  - `P32R_Statement.v`, line 25: outside its premise a program of hypot32 also gave finite binary32 numbers
    (`BOUNDARIES.md` row B013).
  - `FLOOR32_Statement.v` and `CEIL32_Statement.v`, line 30, and `ORDER32_Statement.v`, lines 15-16: the implication is
    the wrong way round. The premise's left part implies its right part.
  - `SINCOS32_IEEE_Zero_Statement.v`, line 10: where the quarter-turn number is 1, the frozen shape of the cosine gives
    -0 only where the cosine is exactly 0, not everywhere.
  - `CRQ_Kernel.v`, lines 18-19: `cut`, and so `round32`, gives the nearest number only where its shift is 1 or more
    (`cut 5 0` is 6).
  - `CRQL_Limb_Statement.v`, lines 30-31, and `CRQ_NoWrap_Statement.v`, line 28: not every step has a guard. A right
    shift by a fixed count has none, and cannot leave its word.
  - `crql.h`, lines 1, 3 and 18: the file is no longer scratch, and lemma L11, for which line 18 waits, is proved for
    the Coq transcription of the text (`CRQL_LIMB`). It is on no freeze list; the runs that `BOUNDARIES.md` row B122
    gives for its third version are of these bytes.
  - `Rayline7w.v`, lines 11-12: `Rayline7.v` holds no Fixpoint.
  - `CUBICACF_Statement.v`, line 1: the sequence takes three values. Its autocorrelation takes two, at the shifts from
    1 to p-1.
