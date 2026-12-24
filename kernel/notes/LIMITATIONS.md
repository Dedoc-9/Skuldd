<!-- SPDX-License-Identifier: AGPL-3.0-only -->
# Limitations of the kernel, stated plainly

What the kernel's statements, proofs and measurements do not give. A reader should take this file with
[THEOREMS.md](../../THEOREMS.md): that file lists what is proved, this one what is not.

## The radian and logarithm functions (folders sin32, cos32, log32)

- **Proved about Coq graphs only.** Their statements are about graphs over Flocq's real-number model (no overflow, one zero). No IEEE-level statement, native program, exhaustive sweep or backend exists for them. SIN32 covers binary32 x with |x| <= 13176795 / 2^23 and COS32 |x| <= 13176794 / 2^22, in radians (a little more than a quarter turn and a little less than a half turn each way); LOG32 covers 0 < x < 2^128. Like the five below, they state no rule for the sign of a zero, for infinite or NaN inputs, or for overflow.

## The five older functions (folders f32, p32, p32r, exp32, exp32r, exp32a, ieee64, compose)

- **No rule for the sign of a zero result, for infinite or NaN inputs, or for overflow.** Their statements speak of
  finite inputs within stated domains (numbers of the binary32 format; for narrow, binary64 values); what the functions return outside those premises is not stated, so
  nothing is claimed there.
- **hypot32 is faithful, not always the nearest number.** It misses the nearest binary32 number on 3,618,773,080
  ordered pairs of finite inputs, of about 1.83 x 10^19 (MEASURED outside this tree; that there are no others is argued
  outside it, not proved; `BOUNDARIES.md` row B145). `hypot32c` is the one to use where the nearest number is wanted
  ([docs/engineering/HYPOT32C.md](../../docs/engineering/HYPOT32C.md)); it is a function in Coq, and no program text
  of it is in this tree.
- **Their exhaustive sweeps skip non-finite inputs.** The program that ran them skips every input whose exponent
  field is all ones (the loop's own comment: "infinities and NaNs"), so no measurement covers those inputs either.
- **Comments in the tier's frozen statements and freeze lists cite files that are not here.** Line 1 of every
  folder's `FROZEN4.txt` but sqrt32cr's and hypot32c's says an older `FROZEN.txt` is kept beside it; for the first
  thirteen folders
  none is (the five in this tree, of f32, p32, p32r, exp32 and exp32r, are beside Verðandi's copies in
  `verdandi/mathkernel/F32/`), and the eight folders added later (sincos32n, exp32a, floor32, ceil32, rti32, order32,
  bits32, fclink) hold theirs. dxsqrt32, added in Push B2, holds one, written after its proofs, and so does sqrt32cr,
  added in GD-2, whose `FROZEN4.txt` names it on line 1 without calling it older, and hypot32c, whose
  `FROZEN4.txt` does the same. sincos32c holds the older one its
  line 1 names: its `FROZEN.txt` lists the statement-set files, says they were written before the proofs (DECLARED;
  this tree does not show the order) and carries the owner's sha256 of each, given on 2026-12-07.
  `coq/compose/COMPOSE_Statement.v` cites the folder's `STATE.md` (line 5) and a probe, `RvCompose.v` (line 13);
  `coq/dxsqrt32/DXSQRT32_Statement.v` line 20 cites `S2_Statement.v`;
  `coq/dxsqrt32/DXSQRT32_Kernel.v` lines 6-7, 39 and 45 and `g1.py` (which prints it) cite the study's
  `core3.h`, `core.h` and `S2_Kernel.v`; dxsqrt32's `gate.json` and `modelcheck.c` cite scripts and probe files
  of the authors' workspace;
  `coq/sin32/SIN32_Statement.v` line 28, `coq/cos32/COS32_Statement.v` line 31 and `coq/log32/LOG32_Statement.v`
  line 41 cite `DESIGN.md`; `coq/sincos32/SINCOS32_Statement.v` line 9 cites `DRAFT2-Graph.v` and `proto_turn2.py`;
  `coq/sincos32z/SINCOS32_IEEE_Zero_Statement.v` lines 8 and 18 cite `zero-sign/MEASURE-run1.txt` and
  `zero-sign/MEASURE-step-run1.txt`. The frozen files of the eight folders added later cite records of the authors'
  workspace: the measurements named in the plant descriptions of their `gate.json`, and records of the owner's hashes
  and messages named in their `FROZEN.txt` and in `FloorIEEE.v` and `CeilIEEE.v`; `rti32`'s `FloorRTI.v` and one of its
  plants cite a draft folder and its `PLANTS.md`, and `fclink`'s `FCLINK_Statement.v`, `CPrint.v`, `gen_kernel_text.py`
  and `sweep_fc2.c` cite its `TRUSTED.md` and `PLANTS.md`. None of these is in this tree. What `TRUSTED.md` declared,
  brought to the proved state, is in `notes/FCLINK-TRUSTED-2026-11-22.md`; `PLANTS.md` stays out. The comment at line
  195 of `coq/ieee64/IEEE64_Statement.v` says "ieee64/STATE.md has the measurements and the reason"; that file stayed in
  the authors' workspace and is not part of this tree. `coq/rti32/RTI32_Statement.v` line 3 calls the file "DRAFT 3
  (2026-11-21), a scratch candidate": it is the frozen statement, hashed as it is under ruling A5 (c) and proved as a
  candidate. Frozen bytes never change; this note stands beside them.

## The turns kernel (folders sincos32, sincos32i, sincos32z, sincos32n)

- **Its law on 32-bit patterns is stated, not proven in this tree.** The law (patterns in and out, both conversions on integer
  bits, the one NaN pattern 0x7FC00000, the sign of every zero, every intermediate finite and of moderate size) is
  written and checked to compile, and it is measured on all 2^32 inputs through a C transcription (not in this tree), shown equal bit for bit to Coq's evaluation of the law at 2,096 patterns; this tree holds no proof of it, and its statement is
  withheld from this tree until an independent reviewer has written a blind formalisation of the same convention.
- **Faithful, not correctly rounded.** Every finite result is one of the two binary32 numbers around the real value.
  The exhaustive measurement found 762 sine and 14,556 cosine results, of 4,278,190,080, that are faithful but not
  the nearest; nothing here claims correct rounding.
- **NaN payloads and signs are not kept.** Every infinite or NaN input gives the single pattern 0x7FC00000.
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
  is not stated. FCLINK proves that Coq's printer, applied to the two shapes, gives the C text that
  `coq/fclink/KernelText.v` quotes from the sweep program `coq/fclink/sweep_fc2.c` (the gate checks that
  `KernelText.v` is what `coq/fclink/gen_kernel_text.py` prints from that program; that its strings are the lines'
  bytes is argued from the generator, `BOUNDARIES.md` row B067); what that C text means is declared, not proved, and
  no statement speaks of a compiler or a processor.
- **Inputs that are not binary32 numbers are not covered**: the branch for magnitudes of 2^23 or more returns its
  input unchanged, and for such an input that need not be a whole number. RTI32, ORDER32 and BITS32 say nothing of
  what floor32 and ceil32 return on a finite input whose value is not in the binary32 format either.
- **One NaN, no flags.** Flocq's `BinarySingleNaN` has one NaN, so "an infinite or NaN input is returned as it is"
  says nothing of NaN payloads, the quiet bit or signalling NaNs. Exception flags are not stated: Flocq's operations
  carry none, and `x + 1.5 * 2^52` may be inexact where IEEE's round-to-integral raises nothing. BITS32 states the
  bits of its integer specification SPEC32 on every pattern, NaN patterns included (the quiet bit set, every other bit
  kept), and that the program's results have SPEC32's bits on every pattern that is not a NaN; which NaN the program
  returns for a NaN pattern is not stated. What was measured, on one host: `BOUNDARIES.md`, row B075.
- **Order on values, not on NaN bits.** ORDER32 states how floor32's and ceil32's results are ordered on binary32
  inputs (as real numbers, under Flocq's `Bleb`, and under IEEE 754's totalOrder read on values that are not NaN) and
  how the two functions relate; it says nothing a NaN carries. On bit patterns, totalOrder puts a positive signalling
  NaN below its quieted result, so floor32(x) <= x fails there, and x <= ceil32(x) fails on a negative one (reported
  by a research agent of the authors' family, measured on one host). That `fc_total_nn` reads clauses a) to c) of
  IEEE 754-2008's 5.10 correctly is trusted.
- **Tied to IEEE 754's text only through a transcription.** `FL_IEEE` and `CL_IEEE` say the computation equals
  Flocq's `Bnearbyint` toward minus and plus infinity. RTI32 adds that the computation meets IEEE 754's
  roundToIntegralTowardNegative and roundToIntegralTowardPositive clauses as transcribed, and that `Bnearbyint` is
  exactly those clauses. The transcription is of a paraphrase of the 2008 text, which this project's research read
  from an unofficial copy, and no one has set it beside the standard's text (2008 or 2019): that it says what the
  standard says is trusted, as RTI32's header says, not proved.

## The ray line over F_7 (folders rayline7, rayline7s, rayline7w)

- **Readers.** RAYLINE7 and RAYLINE7S were read by their author only (pioneer1, Fable 5.2; the owner's decision B
  (b) of 2026-12-13, no second reading for now); RL7_CODE was read by its author (the builder, the assistant, Opus
  5.5) and one reader (the lead, then on Fable 5.2). The owner has not approved them and no human third party has
  read them.
- **F_7 only.** They speak of F_7 with its cubes divided out; over F_13 the same statement fails (reported, one
  script). Nothing is stated for any other field.
- **The law and the sweep are not Coq.** The record's Orlog law and C sweep agree with the proof's word list; that
  they compute the statement's definitions is argued.
- **CI with the fifth form.** The kernel's CI judge files learn the fifth gate form in this landing; on one host,
  in a scratch clone, the inventory, the boundary map, the gate-log check and the record check hold the three
  folders (measured; the workflows themselves were read, not run), the gate-log check against a list of the
  local image's libraries: the local image is not CI's (measured), so the check against CI's list is not
  measured here and the pull request's own CI run first exercises it. The kernel's feature rows 3 and 4 pass
  on the three folders (measured on this host). The toolchain and image values of the local run records are
  stand-ins, not measured CI evidence. The local record set holds 4 records of the 27 gated folders, so the record
  set check fails its folders row, as it should. The full record set and the real image are the pull request's
  own CI run. Since then (2026-12-16 UTC) the Linux CI has run the three folders' gates on main with every other
  folder's: all 29 held at adb87cec (run 49726435529).

## Cubic classes and sums of cubes (folders cubicsign, cubesum7)

- **Readers.** CUBICSIGN and CUBESUM7 were read by their author only (the assistant, Opus 5.5). The owner has not
  approved them and no human third party has read them.
- **Primes up to 999 only.** CUBICSIGN states, for the primes p up to 999 with p mod 3 = 1, when the cubic classes
  are thin and Gauss's count of consecutive cubes; for a larger prime neither part is stated or measured
  (`BOUNDARIES.md` row B129).
- **Divisibility, not Fermat.** CUBESUM7 is about Coq's unbounded integers, not a fixed-width type; of x^3 + y^3 =
  z^3 it states only that 7 divides x y z, not that there is no solution with x y z nonzero (row B131).
- **Proofs by computation.** Each proof ends in a computation (every prime up to 999; the 343 triples of remainders
  mod 7), run by Coq's virtual machine when the proof is compiled and again by coqchk without it; each gate refuses
  three plants (rows B128 and B130).
- **Consoles.** Their gate runs on one host held (CUBICSIGN 28 of 28, CUBESUM7 28 of 28); those consoles are not in
  this tree. In the Linux CI, both gates held on main at adb87cec (run 49726435529).

## Gauss's counts and an autocorrelation (folders cubicclass, cubicacf)

- **Readers.** CUBICCLASS and CUBICACF were read by their author only (the assistant, Opus 5.5). The owner has
  not approved them and no human third party has read them.
- **Primes up to 999 for the counts.** CUBICCLASS states the labels (COVER) and the shift rule (SHIFT) for every
  prime p with p mod 3 = 1, and Gauss's nine counts at shift 1 for such p up to 999 only; CUBICACF states the
  autocorrelation for such p up to 999 only (`BOUNDARIES.md` rows B133 and B136).
- **Labels, not cubes.** The labels are fixed by tests on u^((p-1)/3) chosen by L and M; that label 0 falls
  exactly on the cubes is not stated, and CUBICACF counts over a formal cube root of unity, not over the complex
  numbers (rows B134 and B137).
- **Proofs partly by computation.** COVER and SHIFT have elementary proofs for every such prime; Gauss's counts
  and the autocorrelation for p up to 999 end in computations run by Coq's virtual machine when the proof is
  compiled and again by coqchk without it; the two gates refuse five plants (rows B132 and B135).
- **Consoles.** Their gate runs on one host held (CUBICCLASS 29 of 29, CUBICACF 34 of 34); those consoles are not
  in this tree. In the Linux CI, both gates held on main at cc98e14c (run 49961931942).

## Everything

- **Approved as stated, and fifteen candidates.** Every one of the thirty-six statements was written, and every proof
  made and Coq's checks of it run, by AI assistants working for the owner. One model outside that family has read the
  first thirteen statement files, as the owner reports (G6; its text is not in this tree); no reader outside the
  authors' family has read the twenty-three added later (sincos32n, exp32a, floor32, ceil32, rti32, order32, bits32,
  fclink, dxsqrt32, sqrt32cr, sincos32c's four, sincos32j's, hypot32c's, and the noaxiom tier's seven: RAYLINE7,
  RAYLINE7S, RL7_CODE, CUBICSIGN, CUBESUM7, CUBICCLASS and CUBICACF), and no human third party has read any. The owner
  has read twenty-one of the statements and confirms that each says what they meant and is as designed (2026-11-30):
  they are approved as stated. Fifteen, dxsqrt32's, sqrt32cr's, sincos32c's four, sincos32j's, hypot32c's and the
  noaxiom tier's seven, are candidates: proved, and not yet read by the owner as approved. A secondary verification
  with acceptance by a human third party would be useful further support; none has been made.
- **One host for the measurements, one compiler per program, one Coq release** (clang for the older functions' C
  programs and rustc for the Rust backend of their corpus step, GCC 14.2.0 for the turns kernel's exhaustive
  measurement; Coq 8.20.1, with Flocq 4.2.1 in the flocq4 tier; the gates of the first 13 folders ran on
  GitHub-hosted runners from 2026-11-18, with the same releases built from opam, and since then every folder's gate
  has: on main, all 29 held at adb87cec, 2026-12-16 UTC, run 49726435529, and all 31 at cc98e14c, 2026-12-17 UTC,
  run 49961931942). Coq's own
  list of critical bugs has 45
  entries that affect that release and one unclear (REPORTED: read by agents of the authors' model family; an adversarial check upheld 45 of 46 labels). The tier does use Coq's virtual machine: its entries, and #16891, which the tier's `field` calls reach, are covered only by coqchk's re-check without the virtual machine. The constructs behind most of the other entries
  are refused by a source row on every run, and the 15 reachable only through library code wait for a second release.
  Three guard-checker bugs published on 2026-10-26 (CVE-2026-72703, -72704 and -72705; REPORTED) need a recursive
  definition, which the tier's own files do not hold (MEASURED, the paper's section 5.5); they stay open through
  library code, and no release yet fixes the second.
- **The eleven older folders' recorded verdicts have no anchor of the owner's**: the gate runs behind them were given
  freeze-list hashes the authors computed. Since 2026-11-18 the Linux CI runs every folder's gate against an anchor
  the owner set from the owner's own copy, and all 13 gates of that tree held (run 44211905832). Only `sincos32i` and
  `sincos32z` had the owner's own anchors before the import, and only those two folders have also
  passed the stricter harness that reads coqchk's whole summary. The gates of the eight folders added later ran on one
  host against anchors equal to the owner's own sha256 of their freeze lists, computed by the owner on 2026-11-18
  (sincos32n, exp32a, floor32, ceil32) and on 2026-11-22 (rti32, order32, bits32, fclink); the harness has not run
  on them, and the Linux CI, which had not then, has run their gates since (on main, at adb87cec, 2026-12-16 UTC).
  The gates of the seven noaxiom folders ran on one host, each given its folder's `FROZEN5.txt` sha256 as its
  anchor, and the Linux CI runs them against the owner's anchors; the harness has not run on them. The gate of
  sqrt32cr ran on one host against an anchor equal to the owner's own sha256 of its freeze list, computed by the owner on 2026-12-05; the harness has not run on it. The gate of
  sincos32c ran likewise, against the owner's sha256 computed on 2026-12-07; the harness has not run on it, and
  its finite check CRQ_CLEAR is checked by a long gate on one host and, started by hand on main, on GitHub's hosted
  runners in CI's image, never by a CI run on a push or a pull request; coqchk's strict check of it has run on one
  host only (BOUNDARIES.md rows B119 and B120).
  The gate of sincos32j ran likewise, against the owner's sha256 of its freeze list computed on 2026-12-18; the
  harness has not run on it, and its statement rests on the same finite check CRQ_CLEAR (row B138).
  The gate of hypot32c ran likewise, against the owner's sha256 of its freeze list computed on 2026-12-24; the harness
  has not run on it.
- **No library of the kernel exists yet in C, Rust, Python or Ørlǫg**; the printers that would make them are
  designed, not built, but for one: `coq/fclink/CPrint.v` prints the C text of floor32 and ceil32 inside Coq.
  `coq/sincos32c/crql.h` is a C and HLSL text of the integer turns kernel crq, written by hand: CRQL_LIMB is about
  its Coq transcription, and that the transcription follows the text is read, not proved (BOUNDARIES.md row B121). That
  this text means the computation is declared, not proved, and the sweep program that holds it is a test, not a
  library.
- **The records in `kernel/records/` are bound by their index only.** `kernel/records/INDEX.md` lists each record by
  name and sha256, except those of `rayline7/`, which that folder's `README.md` lists; no judge group holds them, and
  no check compares a record with its line there (a reader computes the sha256).
  One record, the first sweep program `kernel/records/floor32/sweep_fc.c`, also has its sha256 in
  `tools/ci/SWEEP-SOURCE.txt`, and the sweep job's check holds it to that value, and to its line in its freeze list
  `kernel/records/floor32/SWEEP-FROZEN.txt`, only when the `use` line of `SWEEP-SOURCE.txt` names it. A check of
  the records against the index is left to a later push (ruling S282-3 (b) of 2026-11-22, which put
  `BOUNDARIES.md` and each folder's `FROZEN.txt` into the CI judge and left the records out).
- **Where each proof stops**, what covers the part beyond and where proof picks up again, one row per stop: the
  boundary map, [BOUNDARIES.md](../../BOUNDARIES.md). A check that CI runs (`tools/ci/check_boundaries.py`) holds
  every proved statement to a well-formed row there; it does not show that a row is true.
- Wrong or stale comments inside frozen files are corrected, without touching them: those of `F32_Statement.v`, `P32_Statement.v` and `EXP32_Statement.v` in the notes of 2026-11-14 beside Verðandi's byte-identical copies (`verdandi/mathkernel/F32/<folder>/`), those of `sincos32i` and `sincos32z` in
  [CORRECTIONS-2026-11-16.md](CORRECTIONS-2026-11-16.md), and one of `HYPOT32C_Statement.v` in
  [HYPOT32C.md](../../docs/engineering/HYPOT32C.md).
