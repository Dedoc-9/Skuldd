<!-- SPDX-License-Identifier: AGPL-3.0-only -->
# Boundaries: where each proof stops, what covers beyond it, and where proof picks up again

This file says, for each claim of a result, where its proof stops, what covers the part beyond, and whether proof picks
up again. [THEOREMS.md](THEOREMS.md) says what is proved, and
[kernel/notes/LIMITATIONS.md](kernel/notes/LIMITATIONS.md) what is not. The file is kept under the owner's ruling BM-2
(a) of 2026-11-21 (adopted by their representation); the assistant wrote its first version on 2026-11-22.

**What it covers.** Every statement of THEOREMS.md's proved table; the turns law, which THEOREMS.md names and does not
prove (its statement is withheld from this tree); the guarantee tables of `docs/paper/SYSTEM-GUARANTEES.md` (G1 to G6)
and `docs/GUARANTEES-LEDGER.md`; and the sentences of Skuldd's own documents that state a proved or measured result
(`README.md`, `AGENTS.md`, `PROVENANCE.md`, `CHANGES-AFTER-IMPORT.md`, `kernel/notes/LIMITATIONS.md`,
`kernel/notes/FCLINK-TRUSTED-2026-11-22.md`, `kernel/notes/CORRECTIONS-2026-11-16.md`, the paper, the ledger,
`docs/engineering/GPU-BIT-EXACTNESS.md`, `docs/engineering/DXSQRT32.md`, `docs/engineering/SQRT32CR.md`,
`docs/engineering/RSQRT32CR.md`, `docs/engineering/RAISE32.md`, `docs/engineering/SF64.md`,
`docs/engineering/MULHI128.md`, `docs/engineering/WALK64.md`, `docs/engineering/SIGHTLINE.md`,
`docs/engineering/EVERY32.md`, `docs/engineering/SIDE32.md`, `docs/engineering/SINCOS32C-FAST.md`,
`docs/engineering/XMUL64.md`, `docs/engineering/BASIC32.md`, `docs/engineering/RAYLINE7.md`,
`kernel/records/rayline7/README.md`, `docs/engineering/SINCOS32C.md`, `docs/engineering/HYPOT32C.md`,
`kernel/longgate/sincos32c/README.md`, `kernel/coq/sincos32c/NOTE-crql-2026-12-07.md` (not yet the note of 2026-12-24
beside it, whose measurements have no row here), `docs/engineering/MATHKERNEL-LINUX-CI.md`, `kernel/runtime/README.md`,
`kernel/records/INDEX.md`, `docs/USING-CRQL.md`, `demo/dxsqrt32/` (its comments and hash lists), `demo/dxsincos32c/`
(its comments), `demo/nearest/` (its page and its program's text), `demo/printed/` (its page), `demo/sincos32c/` (its
comments), `kernel/records/examples/EXAMPLES.md`, `kernel/records/dxsqrt32/TOOLCHAIN.txt`'s header,
`kernel/records/bits32/TRANSCRIPTION.md`, `kernel/hardening/plants/PLANT-LABELS.md`,
`kernel/hardening/big106/BIG106-NOTE-2026-11-17.md`, `kernel/coq/PLANT-REASONS.tsv`, and the comments of
`.github/workflows/`). One row stands for one stop of one claim, or of a group of claims that share it. As THEOREMS.md
says, the imported documents of `orlog/` and `verdandi/` and the comments inside frozen files keep their own words:
their claims have no rows here, except where Skuldd's own documents cite them. Sentences graded ARGUED or DESIGNED that
claim no result (the paper's section 6) have no rows.

**How a row reads.** Each row has seven fields:

- Claim: what is claimed. Statements are named in backticks as in the proved table. A Claim that starts with PENDING
  names a statement proved and gated outside this tree, not yet part of it; one that starts with STATED names a
  statement its authors have written and this tree does not prove (the turns law, whose statement is withheld from
  this tree).
- Claimed in: the files that make the claim; other documents may repeat it.
- Stop: where the proof stops.
- Kind: one of input class (inputs it does not cover), model (what its model abstracts), layer (a layer it does not
  reach) and trust (what it rests on).
- Covers beyond: what covers the part beyond the stop, with its file: a path of this tree, or the sha256 of a record
  kept outside it.
- Grade: GATED (a gated theorem of the proved table, named in Covers beyond), MEASURED, ARGUED or DECLARED (evidence,
  its file named), or NOT_MEASURED; several are written ", " apart.
- Proof again: the stage at which proof picks up again (now: a gated theorem of this tree already covers it; Push B or
  later: with the proof of the turns law, row B050, for which no date is set; later: a stage not yet set), or never,
  with why. The script also accepts Push A and Push B, two earlier batches of changes; no row names them alone now.

Names of limits: FMAX32 = (2^24 - 1) * 2^104, the largest finite binary32 number; OVF32 = 2^128 - 2^103, halfway from it
to 2^128; XMAX = 11629079 / 2^17, the largest input of exp32's statement, and XNEXT = 11629080 / 2^17, the next binary32
number; SMAX = 13176795 / 2^23 and CMAX = 13176794 / 2^22, the largest inputs in size of sin32 and cos32.

`tools/ci/check_boundaries.py` refuses the tree when a statement of the proved table has no row, a row lacks a field,
a grade is outside the list above, a Kind or a stage is not one of those listed, a row graded MEASURED, ARGUED or
DECLARED names no file or sha256 in Covers beyond, a path in backticks in Claimed in or Covers beyond is not in this
tree, or a PENDING or STATED row names a statement the proved table holds. It does not judge that a row is true, that no
stop is missing, nor that every sentence of the documents listed above that states a result has its row: for those
sentences, coverage is the authors' reading. A row changes only in a push that carries the evidence for the change.

## 1. Stops that many claims share

### B001 Coq's kernel and checker
- Claim: each statement file of the proved table is implied by its proof (G1)
- Claimed in: `THEOREMS.md`, `README.md`, `docs/paper/SYSTEM-GUARANTEES.md`, `docs/GUARANTEES-LEDGER.md`
- Stop: Coq 8.20.1's kernel accepting each proof term, and coqchk 8.20.1, which shares the kernel's code, rechecking it
- Kind: trust
- Covers beyond: each gate rechecks the compiled files with coqchk (MEASURED: the gate consoles, for example
  `verdandi/mathkernel/F32/f32/gate4-run1-console.txt`); by the authors' statement coqchk does not use Coq's virtual
  machine and checks that machine's conversions again by the kernel's own (DECLARED,
  `kernel/hardening/features/feature_row3.py` and `kernel/coq/fclink/Link.v`; no record of this tree measures it,
  `kernel/notes/FCLINK-TRUSTED-2026-11-22.md` section 3.4); the source rows refuse the constructs behind most entries of
  Coq's list of critical bugs (MEASURED, `kernel/hardening/features/runs3/row3-console.txt`, its predictions in
  `kernel/hardening/features/PREDICTIONS-row3-2026-11-17.md`); the reading of that list, entry by entry, by agents of
  the authors' family (ARGUED, reported in `docs/paper/SYSTEM-GUARANTEES.md` section 5.5); the entries reachable only
  through library code stay open, and so do two guard-checker bugs that need a recursive definition, which no Coq
  source file of the tier outside its plants holds (MEASURED, a text search of 2026-12-07, the same section, which names
  them; for the folders added since, the source rows that CI runs on every freeze list,
  `docs/engineering/MATHKERNEL-LINUX-CI.md`)
- Grade: MEASURED, ARGUED, DECLARED
- Proof again: never: a checker cannot prove its own soundness inside the project; a second, later Coq release
  (proposed under ruling A6, not run) or an independent checker would narrow this, not close it

### B002 The four axioms
- Claim: the closing theorems of each folder of the flocq4 tier, taken together, rest on exactly four axioms of Coq's
  standard library; those of the reals2 tier on two of these four (row B176), and those of the noaxiom tier on none
  (rows B124, B128, B130, B132, B135, B169 and B173)
- Claimed in: `THEOREMS.md`, `README.md`, `docs/paper/SYSTEM-GUARANTEES.md`
- Stop: the consistency of `ClassicalDedekindReals.sig_not_dec`, `sig_forall_dec`, functional extensionality and
  `classic`
- Kind: trust
- Covers beyond: Print Assumptions lists exactly these four in every gate run of the `flocq4` tier that held (MEASURED,
  against `kernel/coq/gate/expected-pa-flocq4.txt`); their consistency is a known result outside the project (ARGUED)
- Grade: MEASURED, ARGUED
- Proof again: never: the statements are about Coq's classical real numbers, which rest on these axioms

### B003 The builds of Coq and Flocq, the image, and the hosts that ran the gates
- Claim: the gate verdicts of the proved table
- Claimed in: `THEOREMS.md`, `README.md`, `docs/GUARANTEES-LEDGER.md`, `docs/engineering/MATHKERNEL-LINUX-CI.md`
- Stop: Coq 8.20.1 and Flocq 4.2.1 as built in the pinned container image, and on GitHub's runners as built from opam
- Kind: trust
- Covers beyond: a gate run with `--recheck` rechecks with coqchk every outside library that the folder's proofs load,
  each named by the sha256 of its file (MEASURED, for example `verdandi/mathkernel/F32/f32/gate4-run1-console.txt`);
  in CI each library's sha256 must equal its line of `kernel/coq/EXPECTED-CI-LIBRARIES.txt` (rows B078, B118, B170 and
  B186); the Linux CI, a second build of the same releases, runs every folder's gate on every push and pull request,
  unless GitHub skips the run, an earlier job fails or a newer push stops it, and
  `docs/engineering/MATHKERNEL-LINUX-CI.md` lists runs that held, and the folders for which none is cited (MEASURED);
  no second Coq release has run any gate (NOT_MEASURED)
- Grade: MEASURED, NOT_MEASURED
- Proof again: never: a build of a prover is checked by running it, not proved; a second Coq release would narrow it

### B004 That a statement says what its owner meant
- Claim: the statements are the right ones (G1's and G6's question): some are approved as stated, the others are
  candidates (README.md, under Proved, says which is which and what the words mean)
- Claimed in: `THEOREMS.md`, `README.md`, `docs/paper/SYSTEM-GUARANTEES.md`, `docs/GUARANTEES-LEDGER.md`,
  `kernel/notes/LIMITATIONS.md`
- Stop: whether a statement's text says what its owner meant
- Kind: trust
- Covers beyond: `docs/GUARANTEES-LEDGER.md`, section Outside reading, says who outside the authors has read which
  statement, as the owner reports (DECLARED); no reading by a human outside the authors is reported in this tree
  (NOT_MEASURED)
- Grade: DECLARED, NOT_MEASURED
- Proof again: never: whether a text means what its owner meant is a reading, not a theorem; the owner's adoption and
  outside reviews narrow it

### B005 The definitions a statement is about
- Claim: every statement of the proved table, read as a statement about binary32, binary64 and the real functions
  or, in the noaxiom tier, about integers and finite tables
- Claimed in: `THEOREMS.md`
- Stop: that Flocq's FLT formats and roundings are binary32's and binary64's numbers and roundings, that the standard
  library's sin, cos, exp, ln, sqrt and PI are the real functions and, in the noaxiom tier, that the integers, primes
  and lists they use are the usual ones
- Kind: trust
- Covers beyond: the definitions are read, not proved; most statement files name them in their headers (ARGUED, for
  example `kernel/coq/sin32/SIN32_Statement.v`, WHAT IT TRUSTS)
- Grade: ARGUED
- Proof again: never: a definition is where a proof's subject begins

### B006 From IEEE operations to a machine
- Claim: every result the tree measures of a compiled program (the C sweeps, the turns kernel's exhaustive run, the
  floor and ceiling sweeps)
- Claimed in: `docs/GUARANTEES-LEDGER.md`, `docs/paper/SYSTEM-GUARANTEES.md`, `kernel/notes/LIMITATIONS.md`
- Stop: no statement says that a compiler emits, or a processor executes, the modelled operations in the modelled
  order, in the floating-point state the model assumes
- Kind: trust
- Covers beyond: the sweeps compare compiled programs' outputs with references, most of them on one host with one
  compiler (MEASURED, `verdandi/mathkernel/F32/CLAIMS.md`, `docs/paper/SYSTEM-GUARANTEES.md` section 5.3); more machines
  or compilers: rows B064, B080, B107 and B122; the floating-point guard's prototype (MEASURED,
  `kernel/runtime/README.md`); any other machine (NOT_MEASURED)
- Grade: MEASURED, NOT_MEASURED
- Proof again: never: a compiler and a processor are measured, not proved, inside the project; a verified compiler
  route would move the compiler, never the processor

## 2. The statements of the proved table, and the turns law

### B010 F32_REL: the model of binary32
- Claim: `f32.F32_Statement.F32_REL`
- Claimed in: `THEOREMS.md`, `README.md`
- Stop: Flocq's FLT(-149, 24) without an upper exponent bound: no overflow, one zero (the sign of a zero: row B014)
- Kind: model
- Covers beyond: FAITHFUL_FINITE makes a faithful rounding of a value in binary32's finite range a finite binary32
  number (`p32r.P32R_Statement.P32R`)
- Grade: GATED
- Proof again: now: `p32r.P32R_Statement.P32R` is gated in this tree

### B011 The five older functions: the model without overflow
- Claim: `p32.P32_Statement.T32`, `SQRT32`, `RSQRT32`, `HYPOT32`, `exp32.EXP32_Statement.EXP32`
- Claimed in: `THEOREMS.md`, `README.md`, `docs/GUARANTEES-LEDGER.md`
- Stop: graphs over Flocq's FLT model of binary64, in which nothing overflows: "format32" holds of 2^128 and beyond,
  so a faithful result need not be a finite binary32 number (the sign of a zero and NaN: rows B013 and B014); which of
  the two neighbours rsqrt32 and exp32 return is not stated (hypot32: row B145)
- Kind: model
- Covers beyond: the results are finite binary32 numbers: for narrow below 2^128 - 2^103 in size, for hypot32 when the
  exact result is at most FMAX32, for the other three at every finite binary32 input of their domains
  (`p32r.P32R_Statement.P32R`, `exp32r.RANGE_Statement.EXP32_RANGE`); the limits of narrow and exp32 cannot be raised,
  and hypot32's premise cannot be dropped (P32R's parts NARROW_SHARP and HYPOT32_SHARP,
  `exp32r.RANGE_Statement.EXP32_SHARP` with `exp32a.EXP32_ADJ_Statement.EXP32_ADJ`)
- Grade: GATED
- Proof again: now: those statements are gated in this tree

### B012 The five older functions: the IEEE binary64 layer
- Claim: `p32.P32_Statement.T32`, `SQRT32`, `RSQRT32`, `HYPOT32`, `exp32.EXP32_Statement.EXP32`,
  `p32r.P32R_Statement.P32R`, `exp32r.RANGE_Statement.EXP32_RANGE`
- Claimed in: `THEOREMS.md`, `docs/GUARANTEES-LEDGER.md`
- Stop: the statements speak of the graphs, not of IEEE binary64 arithmetic
- Kind: layer
- Covers beyond: on the premises of P32R and EXP32_RANGE, Flocq's IEEE binary64 operations, in each graph's order,
  return a finite value that denotes the graph's (`ieee64.IEEE64_Statement.IEEE64`), and that value is a finite binary32
  number and a faithful rounding of the exact result (`compose.COMPOSE_Statement.COMPOSE`)
- Grade: GATED
- Proof again: now: both are gated in this tree

### B013 The five older functions: inputs outside the premises
- Claim: `p32.P32_Statement.T32`, `SQRT32`, `RSQRT32`, `HYPOT32`, `exp32.EXP32_Statement.EXP32`,
  `p32r.P32R_Statement.P32R`, `exp32r.RANGE_Statement.EXP32_RANGE`, `ieee64.IEEE64_Statement.IEEE64`,
  `compose.COMPOSE_Statement.COMPOSE`
- Claimed in: `THEOREMS.md`, `kernel/notes/LIMITATIONS.md`
- Stop: nothing is stated of negative inputs of sqrt32, inputs of rsqrt32 at or below 0, infinite and NaN inputs or,
  except for narrow, inputs that are not numbers of the binary32 format; of narrow at or above OVF32 in size and of
  hypot32 with an exact result above FMAX32 only the model without overflow speaks (T32, HYPOT32, P32R), not the IEEE
  level; exp32 above XMAX: rows B017 and B018
- Kind: input class
- Covers beyond: the exhaustive sweeps skip infinite and NaN inputs (`kernel/notes/LIMITATIONS.md`); an earlier C
  program of narrow gave 2^128 in size at and just above OVF32, where C's conversion gives infinity (MEASURED at
  33,554,434 values, `verdandi/mathkernel/F32/orl/evidence/narrow-top-run2.txt`), and one of hypot32 gave a finite
  binary32 number at 19,622 of 125,274 sampled pairs outside its premise (MEASURED,
  `verdandi/mathkernel/F32/orl/evidence/hypot-check2-run1.txt`); sqrt32 and rsqrt32 (NOT_MEASURED)
- Grade: MEASURED, NOT_MEASURED
- Proof again: later: no statement of the results outside the premises is drafted

### B014 The five older functions: the sign of a zero, NaN payloads and flags
- Claim: `ieee64.IEEE64_Statement.IEEE64`, `compose.COMPOSE_Statement.COMPOSE`
- Claimed in: `THEOREMS.md`, `docs/GUARANTEES-LEDGER.md`, `kernel/notes/LIMITATIONS.md`
- Stop: Flocq's BinarySingleNaN gives one real number to +0 and -0, has one NaN and no exception flags; which zero a
  result is, is not stated
- Kind: model
- Covers beyond: narrow equalled C's conversion bit for bit, the sign of a zero included, at 21,390,950,393 values, and
  exp32's sign bit was clear at all 3,258,020,376 inputs swept (MEASURED, `verdandi/mathkernel/F32/CLAIMS.md`, sections
  6.1 and 6.5, and for the sign bit `verdandi/mathkernel/F32/orl/exp_exhaust_nm.py`); flags and NaN payloads
  (NOT_MEASURED: the sweeps skip NaN inputs, row B013); the sign of a zero is left out by the owner's decision E (a) of
  2026-11-15, written in `kernel/coq/compose/COMPOSE_Statement.v`
- Grade: MEASURED, NOT_MEASURED
- Proof again: later: a sign-of-zero statement needs the owner's separate word (decision E (a)); flags never, since
  Flocq's operations carry none

### B015 The five older functions and the turns kernel: from the IEEE operations to a program's text
- Claim: `ieee64.IEEE64_Statement.IEEE64`, `compose.COMPOSE_Statement.COMPOSE`,
  `sincos32i.SINCOS32_IEEE_Statement.SINCOS32_IEEE`, `sincos32z.SINCOS32_IEEE_Zero_Statement.SINCOS32_IEEE_ZERO`; the C
  sweep programs and corpus laws under verdandi/mathkernel/F32/orl (the ledger, section 2)
- Claimed in: `docs/GUARANTEES-LEDGER.md`, `docs/paper/SYSTEM-GUARANTEES.md`, `AGENTS.md` (the sweeps of narrow,
  sqrt32, rsqrt32 and exp32), `THEOREMS.md`
- Stop: no statement says a program's text performs these operations, in this order, on these constants
- Kind: layer
- Covers beyond: generated programs compared with the graphs, and compiled programs swept against references, each
  with its own scope (hypot32 sampled only) (MEASURED, `verdandi/mathkernel/F32/CLAIMS.md`, sections 5 to 7); for the
  turns kernel, the sweep of a C transcription of the law (row B051)
- Grade: MEASURED
- Proof again: later: the printers that would print each language's program from the proved shapes (G3) are designed,
  not built; those that exist inside Coq print single programs (rows B076, B163 and B167)

### B016 The values in between and the value a selection does not return
- Claim: `ieee64.IEEE64_Statement.IEEE64`, `compose.COMPOSE_Statement.COMPOSE`, `floor32.FLOOR32_Statement.FLOOR32`,
  `ceil32.CEIL32_Statement.CEIL32`, `hypot32c.HYPOT32C_Statement.HYPOT32C_CR`
- Claimed in: `docs/GUARANTEES-LEDGER.md`, `THEOREMS.md`
- Stop: only the returned value is said to be finite; the intermediate operations and an unreturned branch are not
- Kind: layer
- Covers beyond: nothing in this tree for these functions (for the five older ones, `docs/GUARANTEES-LEDGER.md`, section
  1: "NOT stated")
- Grade: NOT_MEASURED
- Proof again: later: for the five older functions a successor statement is proposed in the ledger, none drafted

### B017 exp32 above XMAX
- Claim: `exp32.EXP32_Statement.EXP32`, `exp32a.EXP32_ADJ_Statement.EXP32_ADJ`
- Claimed in: `THEOREMS.md`, `docs/GUARANTEES-LEDGER.md`
- Stop: EXP32 covers inputs up to XMAX; EXP32_ADJ speaks of XNEXT, the next binary32 number, and not of the inputs
  above it
- Kind: input class
- Covers beyond: at XNEXT no faithful binary32 rounding of exp is finite (`exp32a.EXP32_ADJ_Statement.EXP32_ADJ`);
  above XNEXT the same follows from exp being increasing (ARGUED, `kernel/coq/exp32a/EXP32_ADJ_Statement.v`)
- Grade: GATED, ARGUED
- Proof again: now: EXP32_ADJ is gated in this tree for XNEXT; above it later, as a statement not drafted

### B018 exp32 at and above XNEXT, at the IEEE level
- Claim: `exp32r.RANGE_Statement.EXP32_SHARP`, `exp32a.EXP32_ADJ_Statement.EXP32_ADJ`
- Claimed in: `THEOREMS.md`, `docs/GUARANTEES-LEDGER.md`
- Stop: the model has no infinity: what an IEEE program returns there (an infinity, a flag) is not stated
- Kind: model
- Covers beyond: the program returned no infinity where it was tried: 0x1.000004p+128 at XNEXT, 0x1.3494aap+144 at 100
  and a NaN at 709 (MEASURED, `verdandi/mathkernel/F32/exp32/EXP32_Statement.NOTE-2026-11-14.md`; its console is not in
  this tree); flags (NOT_MEASURED)
- Grade: MEASURED, NOT_MEASURED
- Proof again: later: no statement of the overflowing inputs is drafted

### B019 F32's constant is not the largest that works
- Claim: the limit of F32's relative constant is near 2^-25 (a pair at relative distance 2^-25 (1 + 6e-8) whose RN32
  is not faithful)
- Claimed in: `docs/GUARANTEES-LEDGER.md`
- Stop: a measured counterexample with exact rationals; that 2^-25 itself suffices is argued, not proved
- Kind: layer
- Covers beyond: the run is reported in `docs/GUARANTEES-LEDGER.md`, section 1, and its record is not in this tree
  (MEASURED there); the sufficiency of 2^-25 (ARGUED, same file)
- Grade: MEASURED, ARGUED
- Proof again: later: no statement about the sharp constant is drafted; F32 is true as stated

### B020 Flocq's IEEE operations are IEEE 754's
- Claim: `ieee64.IEEE64_Statement.IEEE64`, `compose.COMPOSE_Statement.COMPOSE`,
  `sincos32i.SINCOS32_IEEE_Statement.SINCOS32_IEEE`, `sincos32z.SINCOS32_IEEE_Zero_Statement.SINCOS32_IEEE_ZERO`,
  `floor32.FLOOR32_Statement.FLOOR32`, `ceil32.CEIL32_Statement.CEIL32`, `rti32.RTI32_Statement.RTI32`,
  `order32.ORDER32_Statement.ORDER32`, `bits32.BITS32_Statement.BITS32`, `fclink.FCLINK_Statement.FCLINK`,
  `hypot32c.HYPOT32C_Statement.HYPOT32C_CR`
- Claimed in: `THEOREMS.md`, `docs/GUARANTEES-LEDGER.md`
- Stop: that Flocq's Bplus, Bminus, Bmult, Bdiv and Bsqrt at mode_NE, Babs, Bopp, Bleb, Bltb, Bcompare, Bsign,
  is_finite, is_nan, B2R and B754_zero are IEEE 754's operations, comparison, sign bit, class tests, value and signed
  zero
- Kind: trust
- Covers beyond: compiled programs that perform these operations agree with independent references on the inputs
  swept (MEASURED, `verdandi/mathkernel/F32/CLAIMS.md`, `docs/paper/SYSTEM-GUARANTEES.md` section 5.3, and the
  floor and ceiling sweep, `kernel/records/floor32/p1-sweep-run2-console.txt`); the
  standard's text has not been read against them (NOT_MEASURED)
- Grade: MEASURED, NOT_MEASURED
- Proof again: never: that a formalisation is a standard is a reading of the standard's text; a reading against a
  licensed copy narrows it

### B021 The store of a result to binary32
- Claim: `compose.COMPOSE_Statement.COMPOSE`, `sincos32i.SINCOS32_IEEE_Statement.SINCOS32_IEEE`,
  `sincos32z.SINCOS32_IEEE_Zero_Statement.SINCOS32_IEEE_ZERO`
- Claimed in: `THEOREMS.md`
- Stop: COMPOSE, and SINCOS32_IEEE with SINCOS32_ALL, say that the real number of the result is a binary32 number, not
  that a conversion to the binary32 format returns it
- Kind: layer
- Covers beyond: a conversion of a representable value returns it, by IEEE 754's rule (ARGUED,
  `kernel/coq/compose/COMPOSE_Statement.v`)
- Grade: ARGUED
- Proof again: never: the conversion is done by a compiler and a processor (row B006)

### B030 sin32, cos32 and log32: their domains
- Claim: `sin32.SIN32_Statement.SIN32_ALL`, `cos32.COS32_Statement.COS32_ALL`, `log32.LOG32_Statement.LOG32_ALL`
- Claimed in: `THEOREMS.md`, `kernel/notes/LIMITATIONS.md`
- Stop: SIN32 covers |x| <= SMAX and COS32 |x| <= CMAX, in radians, with no reduction of the argument; LOG32 covers
  0 < x < 2^128; each result is a faithful rounding, and which of the two neighbours comes back is not stated
- Kind: input class
- Covers beyond: this tree holds no native program, exhaustive sweep or backend of these functions
  (`kernel/notes/LIMITATIONS.md`); outside the domains their graphs can be far off: at x = 8 sin32's gives about -4.3
  (sin 8 is about 0.99) and cos32's about -0.008 (cos 8 is about -0.146), and log32's gives about -13731 at 0; inside
  the domains each misses the nearest binary32 number at some input (MEASURED, `kernel/coq/sin32/gate.json`,
  `kernel/coq/cos32/gate.json`, `kernel/coq/log32/gate.json`); sine and cosine in turns are other functions, with their
  own rows
- Grade: MEASURED, NOT_MEASURED
- Proof again: later: no wider statement is drafted

### B031 sin32, cos32 and log32: no IEEE layer, native program or exhaustive sweep
- Claim: `sin32.SIN32_Statement.SIN32_ALL`, `cos32.COS32_Statement.COS32_ALL`, `log32.LOG32_Statement.LOG32_ALL`
- Claimed in: `THEOREMS.md`, `kernel/notes/LIMITATIONS.md`, `docs/GUARANTEES-LEDGER.md`
- Stop: proved about Coq graphs only: no IEEE-level statement, native program, exhaustive sweep or backend
- Kind: layer
- Covers beyond: in this tree nothing (`kernel/notes/LIMITATIONS.md`, `docs/GUARANTEES-LEDGER.md` section 1); outside it
  a sweep of every input of the ranges found where they miss the nearest number (MEASURED, row B162)
- Grade: MEASURED, NOT_MEASURED
- Proof again: later: IEEE correspondences for the three are proposed in the ledger, none drafted

### B032 sin32, cos32 and log32: the model
- Claim: `sin32.SIN32_Statement.SIN32_ALL`, `cos32.COS32_Statement.COS32_ALL`, `log32.LOG32_Statement.LOG32_ALL`
- Claimed in: `THEOREMS.md`, `kernel/notes/LIMITATIONS.md`
- Stop: no overflow, one zero, no NaN or infinity; the results are stated to be finite binary32 numbers, but no
  operation before them is said not to overflow
- Kind: model
- Covers beyond: nothing in this tree (the arguments for the intermediate ranges are not in it)
- Grade: NOT_MEASURED
- Proof again: later: with the IEEE correspondences of row B031

### B040 The turns kernel's graphs: the model
- Claim: `sincos32.SINCOS32_Statement.SINCOS32_ALL`
- Claimed in: `THEOREMS.md`, `README.md`
- Stop: graphs over the FLT model: no overflow, one zero, no NaN or infinity
- Kind: model
- Covers beyond: the IEEE operations return the graphs' values on every finite binary32 input
  (`sincos32i.SINCOS32_IEEE_Statement.SINCOS32_IEEE`); with one more step after each shape, every exact zero has a
  stated sign and every non-finite input gives NaN (`sincos32z.SINCOS32_IEEE_Zero_Statement.SINCOS32_IEEE_ZERO`)
- Grade: GATED
- Proof again: now: both are gated in this tree

### B041 The turns kernel: zero results away from the exact points
- Claim: `sincos32.SINCOS32_Statement.SINCOS32_ALL`, `sincos32n.SINCOS32_NONZERO_Statement.SINCOS32_NONZERO`
- Claimed in: `THEOREMS.md`, `docs/GUARANTEES-LEDGER.md`, `docs/paper/SYSTEM-GUARANTEES.md`
- Stop: SINCOS32_ALL does not say that no other result is zero; SINCOS32_NONZERO says it for the graphs only, not at the
  IEEE level
- Kind: layer
- Covers beyond: the graphs' results are not zero where the function is not
  (`sincos32n.SINCOS32_NONZERO_Statement.SINCOS32_NONZERO`); SINCOS32_ALL already implies this, as at a binary32 input
  a sine or cosine that is not 0 is above 2^-149 in size (ARGUED); at the IEEE level it follows with Z_SIN_VALUE and
  Z_COS_VALUE (ARGUED, `kernel/coq/sincos32n/SINCOS32_NONZERO_Statement.v`); the exhaustive run of a C transcription of
  the law (row B051) found zero results exactly where the functions are zero (MEASURED,
  `docs/paper/SYSTEM-GUARANTEES.md` section 5.3)
- Grade: GATED, ARGUED, MEASURED
- Proof again: Push B or later: the law's zero clauses state it on 32-bit patterns (row B050)

### B042 The turns kernel at the IEEE level: zeros and non-finite inputs
- Claim: `sincos32i.SINCOS32_IEEE_Statement.SINCOS32_IEEE`
- Claimed in: `THEOREMS.md`, `kernel/notes/CORRECTIONS-2026-11-16.md` (its item 12, the values in between on sampled
  inputs)
- Stop: nothing about the sign of a zero result, an infinite or NaN input, the values in between or the value a
  selection does not return
- Kind: model
- Covers beyond: with one more step after each shape, the sign of a zero where the function is exactly zero, and NaN for
  every non-finite input (`sincos32z.SINCOS32_IEEE_Zero_Statement.SINCOS32_IEEE_ZERO`); in the exhaustive run of a C
  transcription of the law (row B051), every intermediate value finite and moderate on all finite inputs (MEASURED,
  `docs/paper/SYSTEM-GUARANTEES.md` section 5.3)
- Grade: GATED, MEASURED
- Proof again: now: SINCOS32_IEEE_ZERO for the zeros and non-finite inputs; Push B or later for the intermediate
  values, a clause of the law (row B050)

### B043 The turns kernel at the IEEE level: which NaN, and flags
- Claim: `sincos32z.SINCOS32_IEEE_Zero_Statement.SINCOS32_IEEE_ZERO`
- Claimed in: `THEOREMS.md`, `docs/GUARANTEES-LEDGER.md`
- Stop: Flocq's BinarySingleNaN has one NaN and no flags: which NaN, and any flag, are not stated
- Kind: model
- Covers beyond: every infinite and NaN input gave the pattern 0x7FC00000 in the exhaustive run of a C transcription of
  the law (row B051; MEASURED, `docs/paper/SYSTEM-GUARANTEES.md` section 5.3)
- Grade: MEASURED
- Proof again: Push B or later: the law states the pattern 0x7FC00000 (row B050); flags never inside this tier, since
  Flocq's operations carry none

### B044 The turns kernel: inputs that are not binary32 numbers
- Claim: `sincos32.SINCOS32_Statement.SINCOS32_ALL`, `sincos32i.SINCOS32_IEEE_Statement.SINCOS32_IEEE`,
  `sincos32z.SINCOS32_IEEE_Zero_Statement.SINCOS32_IEEE_ZERO`, `sincos32n.SINCOS32_NONZERO_Statement.SINCOS32_NONZERO`
- Claimed in: `THEOREMS.md`
- Stop: a finite input that is not a number of the binary32 format (in the model that format has no largest number)
- Kind: input class
- Covers beyond: no finite binary32 value is such an input: widened to binary64, exactly, it is a number of that format
  (`bits32.BITS32_Statement.BITS32`, its part B32_WIDEN)
- Grade: GATED
- Proof again: never: a binary32 caller cannot pass one

### B045 The turns kernel: faithful, not correctly rounded
- Claim: 762 sine and 14,556 cosine results of 4,278,190,080 are faithful but not the nearest
- Claimed in: `README.md`, `kernel/notes/LIMITATIONS.md`, `docs/paper/SYSTEM-GUARANTEES.md`
- Stop: the counts come from a C transcription of the law run beside GNU MPFR, not from the proved shapes, and MPFR
  is trusted
- Kind: trust
- Covers beyond: the exhaustive run, which counted them; they are not among its ten predictions (MEASURED,
  `docs/paper/SYSTEM-GUARANTEES.md` section 5.3)
- Grade: MEASURED
- Proof again: never: correct rounding is not claimed of this kernel; crq, another function, gives the nearest number at
  every finite input, by CRQ_CLEAR, which the long gate proves (rows B119 and B138)

### B050 The turns law on 32-bit patterns: stated, not proven in this tree
- Claim: STATED `sincos32law.SINCOS32_LAW_Statement.SINCOS32_LAW`
- Claimed in: `THEOREMS.md`, `README.md`, `kernel/notes/LIMITATIONS.md`, `docs/paper/SYSTEM-GUARANTEES.md` (G2),
  `docs/GUARANTEES-LEDGER.md`
- Stop: this tree holds the law's name and no proof of it; the statement is withheld until an independent reviewer
  has written a blind formalisation of the same convention and a gated proof shows that the law implies it (ruling TR-1)
- Kind: layer
- Covers beyond: the graph and IEEE layers are gated (`sincos32.SINCOS32_Statement.SINCOS32_ALL`,
  `sincos32i.SINCOS32_IEEE_Statement.SINCOS32_IEEE`, `sincos32z.SINCOS32_IEEE_Zero_Statement.SINCOS32_IEEE_ZERO`,
  `sincos32n.SINCOS32_NONZERO_Statement.SINCOS32_NONZERO`), not the 32-bit pattern layer; the law measured on all
  2^32 inputs through a C transcription (MEASURED, `docs/paper/SYSTEM-GUARANTEES.md` section 5.3)
- Grade: GATED, MEASURED
- Proof again: Push B or later: under ruling TR-1 the law enters the tree only after the reviewer's blind
  formalisation returns and a gated proof shows that the law implies it, in the first push after that

### B051 The turns law's measurement: the transcription and the oracle
- Claim: STATED `sincos32law.SINCOS32_LAW_Statement.SINCOS32_LAW`; G2's grade MEASURED on all 2^32 inputs
- Claimed in: `docs/paper/SYSTEM-GUARANTEES.md`, `README.md`
- Stop: the C transcription was shown equal to Coq's evaluation of the law at 2,096 patterns only; MPFR is trusted;
  the transcription and its consoles are withheld from this tree
- Kind: trust
- Covers beyond: the run's result digests and its counts (MEASURED, `README.md`, `docs/paper/SYSTEM-GUARANTEES.md`
  section 5.3)
- Grade: MEASURED
- Proof again: Push B or later: a gated proof of the law makes the pattern-level claim a theorem (row B050); the C
  transcription stays a measured program until a printer prints it

### B052 The turns law: exception flags
- Claim: STATED `sincos32law.SINCOS32_LAW_Statement.SINCOS32_LAW`
- Claimed in: `kernel/notes/LIMITATIONS.md`
- Stop: exception flags are not specified, on the condition that every exception is masked
- Kind: model
- Covers beyond: nothing measured (`kernel/notes/LIMITATIONS.md` says that the flags are not specified)
- Grade: NOT_MEASURED
- Proof again: never: Flocq's operations carry no flags, so not inside this tier unless a model with flags is adopted

### B053 The turns law: one NaN pattern
- Claim: STATED `sincos32law.SINCOS32_LAW_Statement.SINCOS32_LAW`
- Claimed in: `kernel/notes/LIMITATIONS.md`, `docs/paper/SYSTEM-GUARANTEES.md`
- Stop: NaN payloads and signs are not kept: every infinite or NaN input gives 0x7FC00000, by the owner's ruling
- Kind: model
- Covers beyond: the convention is declared in `kernel/notes/LIMITATIONS.md` and the paper (DECLARED); the programs
  of floor32 and ceil32 keep a NaN's payload, as measured on one x86-64 host through C's (double) and (float)
  conversions and through one integer-bit caller (rows B061 and B075; any other path NOT_MEASURED), so a value's NaN
  depends on the function it went through
- Grade: DECLARED
- Proof again: never: a payload is not kept by design

### B060 floor32 and ceil32: inputs that are not binary32 numbers
- Claim: `floor32.FLOOR32_Statement.FLOOR32`, `ceil32.CEIL32_Statement.CEIL32`, `rti32.RTI32_Statement.RTI32`,
  `order32.ORDER32_Statement.ORDER32`, `bits32.BITS32_Statement.BITS32`
- Claimed in: `THEOREMS.md`, `kernel/notes/LIMITATIONS.md`
- Stop: a finite binary64 input that is not a binary32 number: the branch for magnitudes of 2^23 or more returns it
  unchanged, and it need not be a whole number
- Kind: input class
- Covers beyond: no finite binary32 value is such an input: widened to binary64, exactly, it is a number of the binary32
  format (`bits32.BITS32_Statement.BITS32`, its part B32_WIDEN)
- Grade: GATED
- Proof again: never: a binary32 caller cannot pass one

### B061 floor32 and ceil32: NaN bits
- Claim: `floor32.FLOOR32_Statement.FLOOR32`, `ceil32.CEIL32_Statement.CEIL32`, `rti32.RTI32_Statement.RTI32`,
  `order32.ORDER32_Statement.ORDER32`
- Claimed in: `THEOREMS.md`, `kernel/notes/LIMITATIONS.md`, `docs/GUARANTEES-LEDGER.md`
- Stop: Flocq's BinarySingleNaN has one NaN: payloads, the quiet bit and signalling NaNs are not seen
- Kind: model
- Covers beyond: on one build and one x86-64 processor, through C's (double) and (float) conversions, every
  signalling NaN came back quieted with its payload and every quiet NaN unchanged, on all NaN inputs (MEASURED by a
  research agent of the authors' family; report sha256
  28bf224de7759350f751ef7a1047ec50241ae793a56b05416fff2beb8365dc1c); BITS32 states the bits of its specification
  SPEC32 on every pattern, NaN patterns included, and the modelled programs' result bits on every pattern that is not a
  NaN (GATED, `bits32.BITS32_Statement.BITS32`); the integer-bit caller `kernel/records/ib32/ib32_caller.c` gave the
  bits of SPEC32's C transcription on every pattern, NaN patterns included, on one host (MEASURED, row B075); any other
  caller that converts binary32 on integer bits has not been measured (NOT_MEASURED, row B075)
- Grade: MEASURED, GATED, NOT_MEASURED
- Proof again: never: the programs' model has one NaN, so which NaN a program returns stays measured (row B075);
  BITS32 (row B074) is the proof for every other pattern's bits

### B062 floor32 and ceil32: exception flags
- Claim: `floor32.FLOOR32_Statement.FLOOR32`, `ceil32.CEIL32_Statement.CEIL32`, `rti32.RTI32_Statement.RTI32`,
  `order32.ORDER32_Statement.ORDER32`, `bits32.BITS32_Statement.BITS32`, `fclink.FCLINK_Statement.FCLINK`
- Claimed in: `kernel/notes/LIMITATIONS.md`, `docs/GUARANTEES-LEDGER.md`
- Stop: no flags are stated; x + 1.5 * 2^52 may be inexact where IEEE's round-to-integral raises nothing
- Kind: model
- Covers beyond: nothing measured (`kernel/notes/LIMITATIONS.md` says that no flags are stated)
- Grade: NOT_MEASURED
- Proof again: never: Flocq's operations carry no flags, so not inside this tier unless a model with flags is adopted

### B063 floor32 and ceil32: Flocq's Bnearbyint is IEEE 754's roundToIntegral
- Claim: `floor32.FLOOR32_Statement.FLOOR32`, `ceil32.CEIL32_Statement.CEIL32` (their parts FL_IEEE and CL_IEEE)
- Claimed in: `THEOREMS.md`, `kernel/notes/LIMITATIONS.md`, `kernel/records/INDEX.md`
- Stop: FL_IEEE and CL_IEEE equal the computation to Flocq's Bnearbyint toward minus and plus infinity; that
  Bnearbyint is IEEE 754's roundToIntegralTowardNegative and roundToIntegralTowardPositive is trusted
- Kind: trust
- Covers beyond: a C rendering of the program returned, for all 2^32 binary32 patterns, the bits of the host's floorf
  and ceilf and of an integer reference, NaNs compared as NaNs, on one x86-64 host with one compiler (MEASURED: two
  runs of `kernel/records/floor32/sweep_fc.c`, `kernel/records/floor32/p1-sweep-run1-console.txt` and
  `kernel/records/floor32/p1-sweep-run2-console.txt`); RTI32 proves that the computation meets IEEE 754's
  round-to-integral clauses as transcribed and that Bnearbyint is exactly those clauses (GATED,
  `rti32.RTI32_Statement.RTI32`). Not evidence (dated note of 2026-11-22): the refusal of the plant ieee-other-mode
  shows only that FloorIEEE.v (CeilIEEE.v) does not compile with the planted statement; its text in
  `kernel/coq/floor32/gate.json` and `kernel/coq/ceil32/gate.json`, frozen, reads more into it
- Grade: MEASURED, GATED
- Proof again: now: RTI32 (row B070) holds the computation to IEEE 754's clauses as transcribed and ties Bnearbyint
  to them; the transcription stays a reading (row B071)

### B064 floor32 and ceil32: from the IEEE operations to a program
- Claim: `floor32.FLOOR32_Statement.FLOOR32`, `ceil32.CEIL32_Statement.CEIL32`
- Claimed in: `THEOREMS.md`, `kernel/notes/LIMITATIONS.md`, `docs/paper/SYSTEM-GUARANTEES.md`,
  `kernel/records/INDEX.md`
- Stop: nothing about the widening of a binary32 input to binary64, the store of the result to binary32, or a program
  in any language
- Kind: layer
- Covers beyond: the exhaustive sweep of a C rendering, transcribed from the Coq shape by hand (MEASURED,
  `kernel/records/floor32/p1-sweep-run2-console.txt`; the transcription ARGUED); FCLINK proves that the printer of
  `kernel/coq/fclink/CPrint.v` gives the C text the sweep program `kernel/coq/fclink/sweep_fc2.c` holds (GATED,
  `fclink.FCLINK_Statement.FCLINK`; the quote, row B067); that program's exhaustive sweep held on one host (MEASURED,
  `kernel/records/fclink/sweep-real-r1.txt`) and, in the Linux CI, on GitHub's x86-64 and arm64 runners with GCC and
  clang (MEASURED, `docs/engineering/MATHKERNEL-LINUX-CI.md`); BITS32 models the widening and the result bits (GATED,
  `bits32.BITS32_Statement.BITS32`)
- Grade: MEASURED, ARGUED, GATED
- Proof again: now: FCLINK (rows B076 and B067) carries the proof to the printed C text of both shapes, and BITS32
  (row B074) to the widening and the result bits in its model; what the C text means (row B077), the processor's
  conversions (row B069) and the compiler and the processor (row B006) stay outside it

### B065 floor32 and ceil32: the floating-point state
- Claim: `floor32.FLOOR32_Statement.FLOOR32`, `ceil32.CEIL32_Statement.CEIL32`, `rti32.RTI32_Statement.RTI32`,
  `order32.ORDER32_Statement.ORDER32`, `bits32.BITS32_Statement.BITS32`, `fclink.FCLINK_Statement.FCLINK`
- Claimed in: `THEOREMS.md`, `kernel/notes/LIMITATIONS.md`
- Stop: denormals-are-zero (DAZ) off is a precondition of any program of them that widens its input with the processor's
  conversion: the statements assume IEEE operations
- Kind: trust
- Covers beyond: on all 2^32 inputs in seven MXCSR states (the default; DAZ; flush-to-zero; both; the three directed
  roundings) only DAZ changed the results, on 8,388,607 subnormal inputs per function (MEASURED by a research agent;
  report sha256
  28bf224de7759350f751ef7a1047ec50241ae793a56b05416fff2beb8365dc1c); the all-bits sweep gave the same count with DAZ
  set, and its environment row refused that state (MEASURED, one run on one host,
  `kernel/records/bits32/bits32-sweep-run1-console.txt`); the integer-bit caller gave the right bits with DAZ set (row
  B075); the guard `kernel/runtime/mk_fpenv.c` reports DAZ, and no library calls it (MEASURED,
  `kernel/runtime/README.md`)
- Grade: MEASURED
- Proof again: never: a run-time state is checked at entry, not proved

### B066 The gates of sincos32n, exp32a, floor32 and ceil32
- Claim: `sincos32n.SINCOS32_NONZERO_Statement.SINCOS32_NONZERO`, `exp32a.EXP32_ADJ_Statement.EXP32_ADJ`,
  `floor32.FLOOR32_Statement.FLOOR32`, `ceil32.CEIL32_Statement.CEIL32`: their gates held with --recheck
- Claimed in: `THEOREMS.md`, `README.md`, `docs/GUARANTEES-LEDGER.md`, `kernel/records/INDEX.md`
- Stop: a gate run shows that Coq accepted the proofs in that run (row B003); the minimal harness of row B097 has not
  run on them
- Kind: trust
- Covers beyond: their runs on the authors' host, on copies of `kernel/coq` (MEASURED, `THEOREMS.md` names the
  consoles), their other runs there, the red ones named as red (MEASURED, `kernel/records/INDEX.md`), and the Linux CI's
  runs that held (MEASURED, `docs/engineering/MATHKERNEL-LINUX-CI.md`)
- Grade: MEASURED
- Proof again: never: a gate run is the proof checked on one machine, measured, not proved (row B003)

### B115 SQRT32_CR: the model without overflow
- Claim: `sqrt32cr.SQRT32CR_Statement.SQRT32_CR`
- Claimed in: `THEOREMS.md`, `README.md`, `docs/GUARANTEES-LEDGER.md`, `docs/paper/SYSTEM-GUARANTEES.md`,
  `docs/engineering/SQRT32CR.md`
- Stop: p32's sqrt32 graph over Flocq's FLT model of binary64, in which nothing overflows and the sign of a zero is
  not seen (the sign of a zero: row B014)
- Kind: model
- Covers beyond: the graph and its inputs are SQRT32's, so what row B011 cites holds of it as it stands: the results
  are finite binary32 numbers for 0 <= x <= FMAX32 (`p32r.P32R_Statement.P32R`, its part SQRT32_FINITE); above
  FMAX32, where format32 holds in this model but no binary32 input lies, nothing covers it
- Grade: GATED
- Proof again: now: that statement is gated in this tree

### B116 SQRT32_CR: the IEEE binary64 layer
- Claim: `sqrt32cr.SQRT32CR_Statement.SQRT32_CR`
- Claimed in: `THEOREMS.md`, `docs/engineering/SQRT32CR.md`
- Stop: the statement speaks of the graph, not of IEEE binary64 arithmetic or of a program's text
- Kind: layer
- Covers beyond: Flocq's IEEE binary64 operations, in the graph's order, return a finite value that denotes the
  graph's on SQRT32_CR's inputs up to FMAX32 (`ieee64.IEEE64_Statement.IEEE64`), so that value is the correctly
  rounded square root there, by an argument that no theorem of this tree states (ARGUED,
  `docs/engineering/SQRT32CR.md`); from the IEEE operations to a program's text: row B015
- Grade: GATED, ARGUED
- Proof again: later: a statement that joins IEEE64's sqrt32 part and SQRT32_CR is not drafted

### B117 SQRT32_CR: inputs outside the premises
- Claim: `sqrt32cr.SQRT32CR_Statement.SQRT32_CR`
- Claimed in: `THEOREMS.md`, `docs/engineering/SQRT32CR.md`
- Stop: nothing is stated for negative inputs, where Coq's square root is 0 and a machine's is NaN, for infinite and NaN
  inputs, or for inputs that are not numbers of the binary32 format
- Kind: input class
- Covers beyond: outside this tree, the statement without its premise format32 x failed at 26 inputs that are not
  binary32 numbers, and the one without its premise 0 <= x was proved once, in the model (MEASURED,
  `kernel/records/INDEX.md`); what a machine returns on these inputs (NOT_MEASURED, row B013)
- Grade: MEASURED, NOT_MEASURED
- Proof again: later: no statement of the results outside the premises is drafted

### B118 SQRT32_CR: two libraries pinned from two CI runs of one image
- Claim: `sqrt32cr.SQRT32CR_Statement.SQRT32_CR`
- Claimed in: `THEOREMS.md`, `docs/engineering/MATHKERNEL-LINUX-CI.md`
- Stop: its closure holds two libraries, Flocq's Core.FTZ and Prop.Double_rounding, whose lines in
  `kernel/coq/EXPECTED-CI-LIBRARIES.txt` come from the Gate sqrt32cr jobs of two runs of one commit on one image, not
  from four image builds that agreed, as 309 others do
- Kind: trust
- Covers beyond: the local gate run rechecked them with coqchk, each clean (MEASURED,
  `kernel/records/sqrt32cr/gate1-console.txt`), under the local image's hashes, which differ from CI's for every one of
  the closure's 305 libraries; the lines are the hashes that the two jobs logged, each checked there with coqchk and
  equal in both (MEASURED, runs 47557916976 and 47557933976, saved job logs sha256
  fee51f47f111c023f5eb36124f9a07c93b357214b3ebe2e5c33ca1c4820a7986 and
  30aac2469f993cb3f17c1b1df1dd28f8a4d42c04b3e0d8b3da6ba19ffc88d522; ruling LS-3 (a)); whether a second image build has
  logged them is not recorded (NOT_MEASURED)
- Grade: MEASURED, NOT_MEASURED
- Proof again: never: a library is rechecked and pinned by its hash, not proved

### B119 SINCOS32_CR_OF_CLEAR: the finite check CRQ_CLEAR, outside every folder gate
- Claim: `sincos32c.SINCOS32_CR_Statement.SINCOS32_CR_OF_CLEAR`
- Claimed in: `THEOREMS.md`, `README.md`, `docs/GUARANTEES-LEDGER.md`, `docs/engineering/SINCOS32C.md`,
  `kernel/longgate/sincos32c/README.md`
- Stop: the statement is an implication: SINCOS32_CR holds if the finite check CRQ_CLEAR of
  `kernel/coq/sincos32c/CRQ_Clear.v` holds; no folder's gate checks CRQ_CLEAR, nor does any CI run on a push or a pull
  request
- Kind: trust
- Covers beyond: the long gate of `kernel/longgate/sincos32c/` (ruling CR-L4 (a)) compiles a proof of CRQ_CLEAR in 160
  slices, on the tier's four axioms, and since 2026-12-29 its assembly ends with SINCOS32_CR_proved, SINCOS32_CR with no
  condition (MEASURED on the authors' host, `kernel/longgate/sincos32c/README.md`; the hosted run below is older and
  ended with CRQ_CLEAR); it held on the authors' host and, started by hand, on GitHub's runners in CI's image (MEASURED,
  `kernel/longgate/sincos32c/README.md`, which says where and how often, and
  `kernel/records/sincos32c/hosted-1/verdict.txt`); the files it compiled, but for the assembly and the script that
  compiles it, which took their present form on 2026-12-29, equal by sha256 those that
  `kernel/longgate/sincos32c/make_tree.py` builds from this tree (MEASURED: for the run on the authors' host, console
  sha256 9a3a27b0118de6babc69406f072089f036a96f5053321e1b64b7561fe3bf4a42, not in this tree; for the hosted run,
  `kernel/records/INDEX.md`); Coq's virtual machine computes each slice (row B120), and coqchk's check, by the authors'
  statement without it (row B001), has run on one host only (NOT_MEASURED elsewhere)
- Grade: MEASURED, NOT_MEASURED
- Proof again: later: the long gate checks the slices only when it is started by hand

### B120 CRQ_CLEAR: the virtual machine
- Claim: `sincos32c.SINCOS32_CR_Statement.SINCOS32_CR_OF_CLEAR`
- Claimed in: `THEOREMS.md`, `kernel/longgate/sincos32c/README.md`
- Stop: Coq's virtual machine computes each slice's check, so the long gate's compilation trusts that machine as well as
  Coq's kernel (row B001)
- Kind: trust
- Covers beyond: the long gate's canary: a check closed by the virtual machine is accepted when it says true and refused
  when it says false (MEASURED, `kernel/longgate/sincos32c/README.md`); coqchk, which by the authors' statement does not
  use that machine (row B001), rechecked every slice and every other file of the long gate, as it stood before
  2026-12-29, on one host: all 180 modules held; the present assembly has not been rechecked (MEASURED,
  `kernel/records/sincos32c/a1-strict-1-VERDICT.txt`; the number 180 is the authors' statement, DECLARED,
  `kernel/records/INDEX.md`)
- Grade: MEASURED, DECLARED
- Proof again: never: as for row B001, a checker cannot prove its own soundness inside the project

### B121 SINCOS32_CR: the kernel crq and its two transcriptions
- Claim: `sincos32c.SINCOS32_CR_Statement.SINCOS32_CR_OF_CLEAR`, `sincos32c.CRQ_NoWrap_Statement.CRQ_NOWRAP`,
  `sincos32c.CRQL_Limb_Statement.CRQL_LIMB`
- Claimed in: `THEOREMS.md`, `docs/engineering/SINCOS32C.md`, `kernel/coq/sincos32c/NOTE-crql-2026-12-07.md`
- Stop: SINCOS32_CR is about crq, a Coq function on unbounded integers; CRQ_NOWRAP and CRQL_LIMB are about crqc and
  crqlc, the authors' Coq transcriptions of the C prototype crq.h (128-bit words, not in this tree) and of
  `kernel/coq/sincos32c/crql.h` (16-bit limbs in 32-bit words); no statement is about a C or HLSL text
- Kind: layer
- Covers beyond: at every 32-bit pattern no guarded step of either transcription leaves its word, and each returns
  crq's pair (GATED, `sincos32c.CRQ_NoWrap_Statement.CRQ_NOWRAP` and `sincos32c.CRQL_Limb_Statement.CRQL_LIMB`); some
  steps have no guard, crq.h's signed arithmetic on small exponents among them, and that the table
  `kernel/coq/sincos32c/crql_consts.inc` holds the constants' limbs is measured, not proved (the two statements'
  headers, WHAT IS NOT STATED); that crqc follows crq.h and crqlc follows crql.h line by line is read, not proved
  (ARGUED, the headers of `kernel/coq/sincos32c/CRQ_NoWrap_Statement.v` and
  `kernel/coq/sincos32c/CRQL_Limb_Statement.v`); CRQL_LIMB names crql.h's second version, and the third, in this tree,
  gives the same preprocessed tokens alone and in each of the 12 translation units of the authors' runs that were
  compared (MEASURED, 12 of 12, console sha256 79fd5f99239d24c58fcbf99e8a920c7bd1ee14698986401945bce0234176b9a4)
- Grade: GATED, ARGUED, MEASURED
- Proof again: later: a statement about the C text itself, under a semantics of C in Coq, is not drafted

### B122 CRQL_LIMB: compilers, a shader compiler and devices
- Claim: `sincos32c.CRQL_Limb_Statement.CRQL_LIMB`
- Claimed in: `README.md`, `docs/GUARANTEES-LEDGER.md`, `docs/engineering/SINCOS32C.md`,
  `kernel/coq/sincos32c/NOTE-crql-2026-12-07.md`
- Stop: no statement says that a compiler, a shader compiler, a driver or a device computes what crql.h's text says
  (row B006)
- Kind: trust
- Covers beyond: on one host, each build of crql.h was compared with crq.h's table at all 2^32 inputs and gave the same
  results at every one (MEASURED, consoles not in this tree, by their sha256): of its second version, clang as C
  (0328b49d79c4badfc9a7dda8a98561ecf011a480b108023c45162e416a2169af), and DXC as HLSL on one hardware adapter and on the
  software rasterizer (967c04d98e390d1210dc03aba8c98248630a3fa413399af1d21db834fc0e4b07); of its third version, the one
  in this tree, clang 22.1.8 (d1ede28bee6b7098e37525daf010a69130c18f64ebe489da3fd8740f849c86b4), MSVC 19.44 and clang-cl
  (e7e054ffa3a342e8048d08372c4358593c2ea6c108e2229d2ddfd737e5680ded), and DXC again on the adapter and the rasterizer
  (8a36234c4facce6a70e234d70028049a2e691a6a58613ff088353ce6626d35b7), whose shader blobs equal those named in another
  console of the authors (fadbacb3d6bf9f34fe7895755c3f78da406291aa90e6a5be5ca6794e0f6b7a69); the third version's runs
  read the constants file dbbc355ff815240f52f79468e92191fbf1df270115346cbd41b18d59557fae53, which differs from this
  tree's `crql_consts.inc` only by one comment line wrapped in two (`kernel/coq/sincos32c/NOTE-crql-2026-12-07.md`);
  crq.h's table, the reference, was written and checked by the authors alone; crq.h itself was compared with CORE-MATH
  (`docs/engineering/SINCOS32C.md`, Prior art); no other host, adapter, driver or compiler release (NOT_MEASURED)
- Grade: MEASURED, NOT_MEASURED
- Proof again: never: a compiler and a device are measured, not proved, inside the project (row B006)

### B123 CRQ_VALUE_FLOCQ: the reading of a pattern
- Claim: `sincos32c.CRQ_Value_Statement.CRQ_VALUE_FLOCQ`, `sincos32c.SINCOS32_CR_Statement.SINCOS32_CR_OF_CLEAR`
- Claimed in: `THEOREMS.md`, `docs/engineering/SINCOS32C.md`
- Stop: SINCOS32_CR reads a pattern by its own value32; CRQ_VALUE_FLOCQ ties value32 to Flocq's binary32 decoding
  at finite patterns only, and neither statement joins the two into SINCOS32_CR in Flocq's words
- Kind: trust
- Covers beyond: at every finite pattern value32 is Flocq's B2R of b32_of_bits, the functions through which bits32's
  statement reads a pattern (GATED, `sincos32c.CRQ_Value_Statement.CRQ_VALUE_FLOCQ`); the sign bit, the infinities
  and the NaNs are read in the statement's own words (its negative32, zero32 and biased32: CRQ_ZERO and CRQ_NONFINITE);
  that Flocq's decoding is IEEE 754's is row B112's trust; the joined statement reads crq's results as Flocq's binary32
  floats and states their values, a zero result's sign and the NaN in Flocq's words, if CRQ_CLEAR holds (GATED,
  `sincos32j.SINCOS32_CR_Joined_Statement.SINCOS32_CR_JOINED_OF_CLEAR`)
- Grade: GATED
- Proof again: now: the joined statement of `kernel/coq/sincos32j/` covers it (rows B138 to B140)

## 3. RTI32, ORDER32, BITS32 and FCLINK: what each adds to FLOOR32 and CEIL32, and where it stops

Each says more about the programs of FLOOR32 and CEIL32, so proof picks up again at some of their stops (rows B063 and
B064 say where, and row B061 what BITS32 proves beside its stop); the rows below say where each of the four stops in its
turn. They share rows B001 to B006 and B020 with FLOOR32 and CEIL32, and those of rows B060 to B065 whose Claim names
them.

### B067 FCLINK: the quoted lines of the sweep program
- Claim: `fclink.FCLINK_Statement.FCLINK`
- Claimed in: `THEOREMS.md`, `README.md`, `docs/GUARANTEES-LEDGER.md`, `docs/paper/SYSTEM-GUARANTEES.md`,
  `kernel/notes/FCLINK-TRUSTED-2026-11-22.md`
- Stop: FC_TEXT equates the printed text with the two strings of KernelText.v; that those strings are the two lines
  between the markers of sweep_fc2.c lies outside Coq: no Coq term refers to a file
- Kind: layer
- Covers beyond: the gate runs `kernel/coq/fclink/gen_kernel_text.py` again and compares its output with
  `kernel/coq/fclink/KernelText.v` byte for byte (MEASURED at every gate run), and both freeze lists record the sweep
  program (MEASURED, `kernel/coq/fclink/FROZEN.txt` and `kernel/coq/fclink/FROZEN4.txt`); that the generator quotes each
  line's bytes is ARGUED from its header (it refuses a double quote and every character outside printable ASCII)
- Grade: MEASURED, ARGUED
- Proof again: never: a file is not a Coq object; the quote is checked by a machine row and by reading

### B068 BITS32: the Bits encoding and the quiet bit
- Claim: `bits32.BITS32_Statement.BITS32`
- Claimed in: `THEOREMS.md`, `docs/GUARANTEES-LEDGER.md`, `kernel/notes/LIMITATIONS.md`
- Stop: that Flocq's Bits encoding at 23 and 8 is IEEE 754's binary32 interchange format, that Flocq's Binary B2R,
  Bsign, is_nan and is_finite at 24 and 128 are binary32's value, sign bit and classes, and that bit 22 is the quiet
  bit (IEEE 754's preferred encoding, which Flocq does not name)
- Kind: trust
- Covers beyond: the statement's header names this trust (DECLARED, `kernel/coq/bits32/BITS32_Statement.v`, WHAT IT
  TRUSTS); on one x86-64 processor a signalling NaN came back with bit 22 set and its other bits kept (MEASURED by a
  research agent of the authors' family; report sha256
  28bf224de7759350f751ef7a1047ec50241ae793a56b05416fff2beb8365dc1c)
- Grade: DECLARED, MEASURED
- Proof again: never: that a formalisation is the standard's encoding is a reading of the standard's text

### B069 BITS32: the widening and the store on a processor
- Claim: `bits32.BITS32_Statement.BITS32`
- Claimed in: `THEOREMS.md`, `docs/GUARANTEES-LEDGER.md`, `kernel/notes/LIMITATIONS.md`
- Stop: widen32 models the widening of a binary32 to binary64, and SPEC32_STORE a store that returns a binary32 whose
  widening is the value stored; that a processor's conversions are these is not stated
- Kind: layer
- Covers beyond: the exhaustive sweeps widen every binary32 input and store every result on one host and, for the sweep
  of FCLINK's lines, also on GitHub's x86-64 and arm64 runners (row B064), and compare the stored results bit for bit
  with references wherever no result is a NaN, and a NaN result as NaN-ness only (MEASURED,
  `kernel/records/floor32/p1-sweep-run2-console.txt` and `kernel/records/fclink/sweep-real-r1.txt`); the all-bits record
  sweep widens every pattern with C's (double) conversion and stores with (float), and compares all 32 bits of every
  result, NaN patterns included, with SPEC32 as transcribed (MEASURED, one run on one host,
  `kernel/records/bits32/bits32-sweep-run1-console.txt`; rows B075 and B103); denormals-are-zero changes the widening
  of subnormal inputs (row B065)
- Grade: MEASURED
- Proof again: never: a processor's conversions are measured, not proved, inside the project

### B070 RTI32: its gate
- Claim: `rti32.RTI32_Statement.RTI32`: floor32 and ceil32 meet, on binary32 and non-finite inputs, IEEE 754's
  round-to-integral clauses toward minus and plus infinity as transcribed, and Flocq's Bnearbyint is exactly those
  clauses
- Claimed in: `THEOREMS.md`, `README.md`, `docs/GUARANTEES-LEDGER.md`, `kernel/notes/LIMITATIONS.md`,
  `kernel/records/INDEX.md`
- Stop: a gate run shows that Coq accepted the proof in that run (row B003); the minimal harness of row B097 has not
  run on it
- Kind: trust
- Covers beyond: its run on the authors' host, on a copy of `kernel/coq` (MEASURED, `THEOREMS.md` names the console),
  its other runs there (MEASURED, `kernel/records/INDEX.md`) and the Linux CI's runs that held (MEASURED,
  `docs/engineering/MATHKERNEL-LINUX-CI.md`)
- Grade: MEASURED
- Proof again: never: a gate run is the proof checked on one machine, measured, not proved (row B003)

### B071 RTI32 and ORDER32: the transcribed clauses
- Claim: `rti32.RTI32_Statement.RTI32`, `order32.ORDER32_Statement.ORDER32`
- Claimed in: `THEOREMS.md`, `docs/GUARANTEES-LEDGER.md`, `kernel/notes/LIMITATIONS.md`
- Stop: RTI32's clauses transcribe a paraphrase of IEEE 754-2008 that this project's research read from a copy that
  was not licensed, and no one has set them beside the standard's text (2008 or 2019); ORDER32's fc_total_nn reads
  clauses a) to c) of the 2008 text's 5.10 on values that are not NaN, and ORDER32 takes Flocq's Bleb, Bcompare, Bopp
  and Bsign to be IEEE 754's compareQuietLessEqual, comparison relation, negate and sign bit
- Kind: trust
- Covers beyond: each statement names these readings in its header (DECLARED, `kernel/coq/rti32/RTI32_Statement.v`
  and `kernel/coq/order32/ORDER32_Statement.v`, WHAT IT TRUSTS); RTI_BN proves that the clauses as transcribed allow
  exactly one result for each operand, Flocq's (GATED, `rti32.RTI32_Statement.RTI32`); no one has set the lines
  beside a licensed text (NOT_MEASURED)
- Grade: DECLARED, GATED, NOT_MEASURED
- Proof again: never: a transcription of prose is read, not proved; a reading against a licensed IEEE 754-2019
  (ruling A5 (c)) narrows it

### B072 ORDER32: its gate
- Claim: `order32.ORDER32_Statement.ORDER32`: how floor32's and ceil32's results are ordered on binary32 inputs and
  how the two functions relate
- Claimed in: `THEOREMS.md`, `README.md`, `docs/GUARANTEES-LEDGER.md`, `kernel/notes/LIMITATIONS.md`,
  `kernel/records/INDEX.md`
- Stop: a gate run shows that Coq accepted the proof in that run (row B003); the minimal harness of row B097 has not
  run on it
- Kind: trust
- Covers beyond: its run on the authors' host, on a copy of `kernel/coq` (MEASURED, `THEOREMS.md` names the console),
  its other runs there (MEASURED, `kernel/records/INDEX.md`) and the Linux CI's runs that held (MEASURED,
  `docs/engineering/MATHKERNEL-LINUX-CI.md`)
- Grade: MEASURED
- Proof again: never: a gate run is the proof checked on one machine, measured, not proved (row B003)

### B073 ORDER32: totalOrder where a NaN is compared
- Claim: `order32.ORDER32_Statement.ORDER32`
- Claimed in: `THEOREMS.md`, `docs/GUARANTEES-LEDGER.md`, `kernel/notes/LIMITATIONS.md`
- Stop: nothing a NaN carries; where a signalling NaN comes back quieted with its sign kept, as on the one host
  measured, IEEE 754's totalOrder on bit patterns fails floor32(x) <= x on every positive signalling NaN and x <=
  ceil32(x) on every negative one
- Kind: model
- Covers beyond: measured on all 2^32 patterns on one host by a research agent (MEASURED, report sha256
  20b0c9e787a58f831009dad4aa51dad58aae1904d87aae26f556a58e92beecdc)
- Grade: MEASURED
- Proof again: later: a statement total32 with the signalling-NaN exception written in (ruling S280-7 (a)); it is not in
  this tree; ORDER32 itself stays in a model with one NaN

### B074 BITS32: its gate
- Claim: `bits32.BITS32_Statement.BITS32`: an integer specification of floor32 and ceil32 over all 2^32 binary32
  patterns, and the modelled programs' result bits equal to it on every pattern that is not a NaN
- Claimed in: `THEOREMS.md`, `README.md`, `docs/GUARANTEES-LEDGER.md`, `kernel/notes/LIMITATIONS.md`,
  `kernel/records/INDEX.md`
- Stop: a gate run shows that Coq accepted the proof in that run (row B003); the minimal harness of row B097 has not
  run on it
- Kind: trust
- Covers beyond: its run on the authors' host, on a copy of `kernel/coq` (MEASURED, `THEOREMS.md` names the console),
  its other runs there (MEASURED, `kernel/records/INDEX.md`) and the Linux CI's runs that held (MEASURED,
  `docs/engineering/MATHKERNEL-LINUX-CI.md`)
- Grade: MEASURED
- Proof again: never: a gate run is the proof checked on one machine, measured, not proved (row B003)

### B075 BITS32: the hardware's NaN bits
- Claim: `bits32.BITS32_Statement.BITS32`
- Claimed in: `THEOREMS.md`, `docs/GUARANTEES-LEDGER.md`, `kernel/notes/LIMITATIONS.md`, `kernel/records/INDEX.md`
- Stop: which NaN the program returns for a NaN pattern: SPEC32_NAN and SPEC32_NAN31 speak of the specification only,
  and SPEC32_PROGRAM and SPEC32_STORE exclude NaN patterns; all 32 bits of a NaN result are to be claimed only for
  x86-64 SSE2 on the hosts measured (ruling S280-6 (a))
- Kind: layer
- Covers beyond: on one build and one x86-64 processor every signalling NaN came back quieted with its payload and
  every quiet NaN unchanged (MEASURED by a research agent of the authors' family; report sha256
  28bf224de7759350f751ef7a1047ec50241ae793a56b05416fff2beb8365dc1c); FCLINK's C text, built with clang 22.1.8 for
  x86-64, gave the bits of SPEC32 as transcribed in C (row B103) on all 2^32 patterns, the NaN patterns included, both
  when called through C's (double) and (float) conversions and when called through the integer-bit caller
  `kernel/records/ib32/ib32_caller.c`, which converts with integer operations only; that caller gave the same bits with
  denormals-are-zero and flush-to-zero set; in each sweep five plants gave the counts fixed before the run (MEASURED,
  one run each on one host, `kernel/records/bits32/bits32-sweep-run1-console.txt` and
  `kernel/records/ib32/ib32-sweep-run1-console.txt`); built by clang 22.1.8 with any flag set that
  `kernel/records/INDEX.md` warns of, that caller returned wrong values with its code for a right one (MEASURED on one
  host, console sha256 f8fb3c0b4d3f5b902523112aa87662aa2e60a98b1bb262435fc4268838a9fd18, not in this tree); any other
  integer-bit caller, compiler, flag set, processor or host, flush-to-zero without denormals-are-zero on the path
  through C's conversions, the directed roundings, and that caller's narrowing of results strictly between 0 and 1 in
  magnitude, which floor32 and ceil32 cannot return (NOT_MEASURED)
- Grade: MEASURED, NOT_MEASURED
- Proof again: never: the programs' model has one NaN, and a processor's NaN rule is measured, not proved (ruling
  A4 (a) writes no NaN model of a processor)

### B076 FCLINK: its gate
- Claim: `fclink.FCLINK_Statement.FCLINK`: the printer of kernel/coq/fclink/CPrint.v gives the C text of floor32's and
  ceil32's shapes that kernel/coq/fclink/KernelText.v quotes from the sweep program (the quote: row B067), and every
  relation that the fields keep and that relates the name x to the input relates the printed shapes to the IEEE shapes
- Claimed in: `THEOREMS.md`, `README.md`, `docs/GUARANTEES-LEDGER.md`, `docs/paper/SYSTEM-GUARANTEES.md`,
  `kernel/records/INDEX.md`, `kernel/notes/FCLINK-TRUSTED-2026-11-22.md`
- Stop: a gate run shows that Coq accepted the proof in that run (row B003); the minimal harness of row B097 has not
  run on it
- Kind: trust
- Covers beyond: its run on the authors' host, on a copy of `kernel/coq`, not on this tree (MEASURED, `THEOREMS.md`
  names the console), its other runs there (MEASURED, `kernel/records/INDEX.md`) and the Linux CI's runs that held
  (MEASURED, `docs/engineering/MATHKERNEL-LINUX-CI.md`)
- Grade: MEASURED
- Proof again: never: a gate run is the proof checked on one machine, measured, not proved (row B003)

### B077 FCLINK: what the printed C means
- Claim: `fclink.FCLINK_Statement.FCLINK`
- Claimed in: `THEOREMS.md`, `README.md`, `docs/GUARANTEES-LEDGER.md`, `docs/paper/SYSTEM-GUARANTEES.md`,
  `kernel/notes/LIMITATIONS.md`, `kernel/notes/FCLINK-TRUSTED-2026-11-22.md`
- Stop: the meaning in C of the printed forms (the operations, comparisons and selections, the hexadecimal
  constants, the function line) in their environment (no contraction, rounding to nearest, no excess precision,
  denormals-are-zero and flush-to-zero off): FC_PARAM relates the printed text and the IEEE computation by every
  relation that the fields keep and that relates the name x to the input; that C reads the text as that computation is
  such a relation only by declaration
- Kind: trust
- Covers beyond: the statement's header names this trust (DECLARED, `kernel/coq/fclink/FCLINK_Statement.v`, WHERE
  ITS PROOF STOPS AND WHAT IT TRUSTS); `kernel/notes/FCLINK-TRUSTED-2026-11-22.md` sets out what is declared, brought
  to the state after the proof: the meanings of the printed forms in the two strings and the environment they assume
  (DECLARED, its sections 3.1 and 3.3); the program `kernel/coq/fclink/sweep_fc2.c`, built by clang at -O0 and -O2
  with contraction off and no x87 or FMA instruction in its objects, agreed with the C library's floorf and ceilf, an
  integer reference and a hand transcription on all 2^32 binary32 inputs, NaNs compared as NaNs, and its never-step
  plant gave its predicted counts, on one host (MEASURED, `kernel/records/fclink/sweep-real-r1.txt`, by
  `tools/ci/check_sweep.py`) and on GitHub's runners (row B064)
- Grade: DECLARED, MEASURED
- Proof again: never: what C text means is the C standard's and a compiler's (row B006); a C semantics in Coq would
  move the meaning, not the compiler

### B078 BITS32 and FCLINK: five libraries pinned from one CI run
- Claim: `bits32.BITS32_Statement.BITS32`, `fclink.FCLINK_Statement.FCLINK`; for the two Flocq libraries also
  `dxsqrt32.DXSQRT32_Statement.DXSQRT32`, `sincos32c.CRQ_Value_Statement.CRQ_VALUE_FLOCQ` and
  `sincos32j.SINCOS32_CR_Joined_Statement.SINCOS32_CR_JOINED_OF_CLEAR`
- Claimed in: `THEOREMS.md`, `docs/engineering/MATHKERNEL-LINUX-CI.md`, `kernel/notes/FCLINK-TRUSTED-2026-11-22.md`
- Stop: their closures hold five libraries (Flocq's IEEE754.Binary and IEEE754.Bits; Coq's Strings.Ascii, Strings.Byte
  and Strings.String) whose lines on CI's list come from one CI run, not from four image builds that agreed, as 309
  others did
- Kind: trust
- Covers beyond: each local gate rechecked them with coqchk, each clean (MEASURED, the consoles `THEOREMS.md` names);
  their lines in `kernel/coq/EXPECTED-CI-LIBRARIES.txt` are the hashes that the Gate bits32 and Gate fclink jobs of run
  45096485600 logged (MEASURED, saved job logs sha256 2e2c8ed76491a75eaf53df7ec59384da7ccd7345ab655884e29cbb7e1c1ce016
  and ccf641b18ddfbdd2274dc8739b382764eeb6af7777991323cc732ac7d9aa3beb; rulings A2 (a) and A3 (a)); whether a second
  image build has logged them is not recorded (NOT_MEASURED)
- Grade: MEASURED, NOT_MEASURED
- Proof again: never: a library is rechecked and pinned by its hash, not proved

### B079 FCLINK: the sweep program around the printed lines
- Claim: `fclink.FCLINK_Statement.FCLINK`
- Claimed in: `docs/engineering/MATHKERNEL-LINUX-CI.md`, `docs/GUARANTEES-LEDGER.md`,
  `kernel/notes/FCLINK-TRUSTED-2026-11-22.md`
- Stop: FCLINK speaks of the two printed lines only; the rest of the sweep program (the conversions between binary32
  and binary64, the integer reference, the calls to floorf and ceilf, the counting) is not in it
- Kind: layer
- Covers beyond: the program's comparisons agreed on all 2^32 inputs on one host (MEASURED,
  `kernel/records/fclink/sweep-real-r1.txt`) and on GitHub's runners (row B064); that its integer reference is floor and
  ceiling with IEEE 754's rule for the sign of a zero is ARGUED from reading `kernel/coq/fclink/sweep_fc2.c`
- Grade: MEASURED, ARGUED
- Proof again: never: the sweep program is a test harness, not proved code

### B103 BITS32: the record sweep's specification in C
- Claim: the all-bits record sweep of ruling A4 (a) compares each result with SPEC32 of
  `bits32.BITS32_Statement.BITS32`
- Claimed in: `kernel/records/INDEX.md`, `kernel/records/bits32/TRANSCRIPTION.md`
- Stop: the sweep's spec32 (`kernel/records/bits32/bits32_sweep.c`) is SPEC32 transcribed by hand into C integers;
  that it is SPEC32 is not proved
- Kind: trust
- Covers beyond: each Coq line set beside its C line (ARGUED, `kernel/records/bits32/TRANSCRIPTION.md`); a Python
  transcription of the Coq text agreed with spec32 on 4,096 patterns, for floor and for ceiling, and its two plants were
  caught (MEASURED, `kernel/records/bits32/k2-run1-console.txt`); in run1 spec32 agreed with a second integer
  text on all 2^32 patterns and with the integer reference on every pattern that is not a NaN (MEASURED,
  `kernel/records/bits32/bits32-sweep-run1-console.txt`); Coq's own evaluation of SPEC32 on those patterns has not
  run (NOT_MEASURED)
- Grade: ARGUED, MEASURED, NOT_MEASURED
- Proof again: later: only if Coq prints SPEC32 to C, as FCLINK prints the programs' shapes; no such statement is
  planned

## 4. The DirectX work

A Coq model of two of the four kernels of row B080, K1b and K2b, is the subject of
`dxsqrt32.DXSQRT32_Statement.DXSQRT32`; rows B107 to B113 say where that proof stops, and
`docs/engineering/DXSQRT32.md` is its conclusion. The other two kernels, K1 and K2, are covered by no statement.

### B080 sqrt32 bit-exact on a Direct3D 12 GPU and on WARP
- Claim: four sqrt32 kernels whose output bits only 32-bit integer operations decide returned the frozen reference's
  bits on all 4,294,967,296 inputs on one hardware GPU; all four also did so on Microsoft's WARP (the first integer
  kernel and the first proposal kernel in their build at DXC's -O0); the device's own fp32 square root differed from the
  reference at 330,391,011 of the 2,139,095,039 positive finite inputs
- Claimed in: `docs/engineering/GPU-BIT-EXACTNESS.md`, `docs/engineering/DXSQRT32.md`,
  `demo/dxsqrt32/BLOB-AND-STREAM-SHA256.txt`
- Stop: for K1 and K2, no proof: their logic over Direct3D's integer semantics is not proved in this tree; for K1b and
  K2b, the proof stops at their Coq model (rows B107 to B113)
- Kind: layer
- Covers beyond: the exhaustive runs and their plants (MEASURED, `docs/engineering/GPU-BIT-EXACTNESS.md`)
- Grade: MEASURED
- Proof again: now: K1b's and K2b's Coq model, `dxsqrt32.DXSQRT32_Statement.DXSQRT32`, is gated in this tree (rulings
  ST-1, S280-15 (a) and S280-16 (a)); K1 and K2 are covered by no statement, and a run on a device is measured, never
  proved (row B082)

### B081 Direct3D's integer semantics
- Claim: Direct3D specifies 32-bit integer operations exactly, with no error allowance
- Claimed in: `docs/engineering/GPU-BIT-EXACTNESS.md`
- Stop: the specification itself
- Kind: trust
- Covers beyond: the integer sections of the Direct3D 11.3 specification (22.11 and 22.12), Microsoft's assembly
  reference pages and DXC's DXIL.rst, read by research agents (DECLARED, `docs/engineering/GPU-BIT-EXACTNESS.md`)
- Grade: DECLARED
- Proof again: never: a vendor's specification is declared, not proved

### B082 DXC, the driver's compiler and the GPU
- Claim: the exhaustive GPU runs of row B080
- Claimed in: `docs/engineering/GPU-BIT-EXACTNESS.md`, `docs/engineering/DXSQRT32.md`,
  `demo/dxsqrt32/BLOB-AND-STREAM-SHA256.txt`
- Stop: one DXC release, one driver, one device, and WARP; other vendors and drivers are not measured
- Kind: trust
- Covers beyond: the pinned DXIL operation lists and the exhaustive runs (MEASURED,
  `docs/engineering/GPU-BIT-EXACTNESS.md`); other devices (NOT_MEASURED)
- Grade: MEASURED, NOT_MEASURED
- Proof again: never: a compiler, a driver and a device are measured per run; the check must run again for each

### B083 Faults and tampering
- Claim: the exhaustive GPU runs of row B080
- Claimed in: `docs/engineering/GPU-BIT-EXACTNESS.md`, `docs/engineering/DXSQRT32.md`
- Stop: every result assumes hardware that executes its instructions as specified, in runs no one alters
- Kind: trust
- Covers beyond: a mismatch with the reference shows that a run was wrong, not why (ARGUED,
  `docs/engineering/GPU-BIT-EXACTNESS.md`)
- Grade: ARGUED
- Proof again: never: no proof covers a fault or a person

### B107 DXSQRT32: the model, not the header
- Claim: `dxsqrt32.DXSQRT32_Statement.DXSQRT32`
- Claimed in: `THEOREMS.md`, `docs/GUARANTEES-LEDGER.md`, `CHANGES-AFTER-IMPORT.md`, `docs/engineering/DXSQRT32.md`
- Stop: the statement is about the Coq model `kernel/coq/dxsqrt32/DXSQRT32_Kernel.v`; that the core header
  `kernel/coq/dxsqrt32/dxsqrt32_core.h` has the model's meanings in HLSL or in C is not stated (the statement's
  header, WHAT IS NOT STATED)
- Kind: layer
- Covers beyond: the gate compares both files with what `kernel/coq/dxsqrt32/g1.py` prints, byte for byte
  (MEASURED at every gate run); the generator's rendering table says, row by row, why its Coq and header texts mean the
  same on 32-bit words and, where there is one, under which condition (ARGUED: read, not proved,
  `kernel/coq/dxsqrt32/g1.py`); Coq checks by computation that the model gives the values of the 4,105 tuples stored in
  `kernel/coq/dxsqrt32/DXSQRT32_ModelCheck.v` (MEASURED at every gate run: a sample, C's expansion only);
  `kernel/coq/dxsqrt32/mc_ci.sh` prints that file again from the header compiled as C, on the authors' host with clang
  22.1.8 and with gcc 14.2.0 (MEASURED, consoles sha256 be4e4a911a727b01c76b5fa752b9945120e8807291ece9cd88dc227334b80b3b
  and e981fb648c1651ad2091c8136be221da3286803727bd77d9b607e118de97a6bd, not in this tree) and, with GCC and clang, on
  GitHub's x86-64 and arm64 runners (MEASURED, `docs/engineering/MATHKERNEL-LINUX-CI.md`); an earlier version of it
  refused each of five planted folders (MEASURED, console sha256
  0597765eba84e53955512e2a861ff5c9c2fe62ce6f2ab53844467bc263993952, not in this tree)
- Grade: MEASURED, ARGUED
- Proof again: never: what HLSL or C text means is a compiler's matter (row B006); a printer proved in Coq would
  move the trust to a semantics of those languages, not remove it

### B108 DXSQRT32: the rendering table's conditions
- Claim: `dxsqrt32.DXSQRT32_Statement.DXSQRT32`, as it bears on the core header of kernel/coq/dxsqrt32
- Claimed in: `THEOREMS.md`, `docs/GUARANTEES-LEDGER.md`, `docs/engineering/DXSQRT32.md`
- Stop: the header has the model's meaning only under the table's conditions: in C, an int no wider than 32 bits;
  every shift amount below 32; the argument of firstbithigh not 0 (the C shim uses __builtin_clz); HLSL's select
  evaluating both arms, both total. The statement states the second and third only of four words of the model that stand
  for firstbithigh's argument and for the three shift amounts that depend on the input, on core inputs; that they stand
  for them is read, not stated (the statement's header, DX_CORE_IN_DEFINED_SUBSET); the eighteen amounts written as
  numbers and the loop's 2 i - 24 are read in the text. HLSL's select and C's int width are in no theorem (read in
  the rows 3 to 5 and 15 of `kernel/coq/dxsqrt32/g1.py`)
- Kind: trust
- Covers beyond: `DX_CORE_IN_DEFINED_SUBSET`, a part of `dxsqrt32.DXSQRT32_Statement.DXSQRT32` (GATED); the
  other conditions are read in the rows of `kernel/coq/dxsqrt32/g1.py` (ARGUED)
- Grade: GATED, ARGUED
- Proof again: never: a language's rule is the compiler's (row B006)

### B109 DXSQRT32: the device's own square root
- Claim: `dxsqrt32.DXSQRT32_Statement.DXSQRT32`
- Claimed in: `THEOREMS.md`, `docs/GUARANTEES-LEDGER.md`, `docs/engineering/DXSQRT32.md`
- Stop: the device's 32-bit floating-point square root is not modelled; K2b's proposal is any 32-bit word, and
  how often a device's proposal is accepted is not stated
- Kind: model
- Covers beyond: on every positive finite pattern that is not zero, K2b's output is an answer (the correctly rounded
  root's pattern) for every proposal word, and on every pattern it equals K1b's (`DX_K2B_ANY_PROPOSAL` and
  `DX_INDEPENDENT`, parts of `dxsqrt32.DXSQRT32_Statement.DXSQRT32`: GATED); the rate of acceptance on a device
  is NOT_MEASURED here
- Grade: GATED, NOT_MEASURED
- Proof again: never: the acceptance rate is a device's measurement; the output needs no property of the device's
  square root (`DX_K2B_ANY_PROPOSAL`)

### B110 DXSQRT32: DXC, the driver's compiler and the device
- Claim: `dxsqrt32.DXSQRT32_Statement.DXSQRT32`, as it bears on shaders compiled from the core header of
  kernel/coq/dxsqrt32
- Claimed in: `docs/GUARANTEES-LEDGER.md`, `docs/engineering/DXSQRT32.md`, `demo/dxsqrt32/BLOB-AND-STREAM-SHA256.txt`
- Stop: that DXC compiles the header, and that a GPU driver and a GPU execute the result, with Direct3D's integer
  semantics
- Kind: trust
- Covers beyond: DXC 1.8.2502.11 at -O0 compiles the two kernel shaders over the header to the blobs of the
  recorded runs, and did so again from a clean copy of the shipped files (MEASURED, `docs/engineering/DXSQRT32.md`,
  which names the consoles); those runs returned the frozen reference's bits on all 2^32
  inputs on one GPU and on WARP
  (MEASURED, row B080, `docs/engineering/DXSQRT32.md`); Direct3D's integer semantics (DECLARED, row B081,
  `docs/engineering/GPU-BIT-EXACTNESS.md`); in the earlier study's gate -O0 and -Od gave the same instructions, with
  entry-point flags 16 and 17 (MEASURED, `demo/dxsqrt32/gate2.py`, its header; the report is not in this tree); other
  devices, drivers and DXC releases (NOT_MEASURED)
- Grade: MEASURED, DECLARED, NOT_MEASURED
- Proof again: never: a compiler, a driver and a device are measured per run (row B082)

### B111 DXSQRT32: inputs outside the core
- Claim: `dxsqrt32.DXSQRT32_Statement.DXSQRT32`
- Claimed in: `THEOREMS.md`, `docs/GUARANTEES-LEDGER.md`, `docs/engineering/DXSQRT32.md`
- Stop: IEEE 754's squareRoot outside the positive finite patterns is not stated; the kernels' own convention
  is: +0, -0 and +infinity are returned as they are, and every NaN, -infinity and negative pattern that is not
  zero gives 0x7FC00000, so a NaN's sign and payload are not kept; no exception flag is modelled
- Kind: input class
- Covers beyond: `DX_POLICY_SPEC`, a part of `dxsqrt32.DXSQRT32_Statement.DXSQRT32`, states the output of the Coq
  model on every such pattern (GATED); flags (NOT_MEASURED)
- Grade: GATED, NOT_MEASURED
- Proof again: later: a successor statement could relate the convention to IEEE 754's clauses where they meet

### B112 DXSQRT32: Flocq's reading of binary32
- Claim: `dxsqrt32.DXSQRT32_Statement.DXSQRT32`
- Claimed in: `THEOREMS.md`, `docs/GUARANTEES-LEDGER.md`, `docs/engineering/DXSQRT32.md`
- Stop: that Flocq's `Bits.b32_of_bits` is IEEE 754's binary32 decoding, `Binary.B2R` at 24 and 128 a binary32's
  value, and `round radix2 (FLT_exp (-149) 24) ZnearestE` binary32's rounding to nearest, ties to even, where the
  result does not overflow (the format in the statement has no upper bound)
- Kind: trust
- Covers beyond: the statement's header names this trust (DECLARED, `kernel/coq/dxsqrt32/DXSQRT32_Statement.v`,
  WHAT IT TRUSTS); that the result is a finite pattern, below 0x7F800000, is stated for each positive finite input that
  is not zero (GATED, `dxsqrt32.DXSQRT32_Statement.DXSQRT32`)
- Grade: DECLARED, GATED
- Proof again: never: that a formalisation is the standard's encoding is a reading of the standard's text (as row
  B068)

### B113 DXSQRT32: its gate
- Claim: `dxsqrt32.DXSQRT32_Statement.DXSQRT32`
- Claimed in: `THEOREMS.md`, `docs/GUARANTEES-LEDGER.md`, `kernel/records/INDEX.md`, `docs/engineering/DXSQRT32.md`
- Stop: a gate run shows that Coq accepted the proof in that run (row B003); the minimal harness of row B097 has not
  run on it
- Kind: trust
- Covers beyond: its run on the authors' host under the owner's anchor (MEASURED,
  `kernel/records/dxsqrt32/f-gate1-console.txt`), the folder's other runs there (MEASURED, `kernel/records/INDEX.md`)
  and the Linux CI's runs that held (MEASURED, `docs/engineering/MATHKERNEL-LINUX-CI.md`);
  `kernel/records/dxsqrt32/TOOLCHAIN.txt` records the image, Coq version and libraries of the local runs, and no gate
  checks it yet (DECLARED, ruling NP-13 (b)); its coverage check (MEASURED once, `kernel/records/INDEX.md`)
- Grade: MEASURED, DECLARED
- Proof again: never: a gate run is the proof checked on one machine, measured, not proved (row B003)

### B141 The DXIL gate of crql.h's shader, on one host
- Claim: crql.h compiled as a compute shader passes the rules of the DXIL gate of demo/dxsincos32c, the count of
  each of its operations equals its pinned list, its blob is the recorded one, and fifteen plants are each refused by
  the rule they were made for
- Claimed in: `docs/engineering/SINCOS32C.md`, `README.md`, `CHANGES-AFTER-IMPORT.md`, `demo/dxsincos32c/gate_crql.py`
- Stop: the listing of one compiled blob, from one release of DXC (1.8.2502.11), on one host; the gate
  dispatches nothing, so no device, no driver and no time; its rules read the listing line by line with patterns
  and are not a model of DXIL; it has no rule on compare predicates; a plant shows that a rule can refuse one
  form, not every form, and twelve of the gate's refusals have no plant in its self-test (SINCOS32C.md names them), nor
  have two more: a list other than the pinned one, which the check's rows alone show refused, and a control refused by
  another rule than its own; the gate names crql.h by its sha256 and does not compare it; no CI run compiles a shader
- Kind: layer
- Covers beyond: the gate as first written, with eleven plants and no look at the blob, held 14 of 14 rows of its
  self-test and 6 of 6 of its check (MEASURED, one run of 2026-12-19 UTC; `docs/engineering/SINCOS32C.md` names the
  console and the shader's blob); the present one 18 of 18 and 6 of 6 (MEASURED, as that page says; the gate and its two
  pinned lists are `demo/dxsincos32c/gate_crql.py`, `demo/dxsincos32c/pins/K-O0.txt` and
  `demo/dxsincos32c/pins/ONE-O0.txt`); seven of the twelve refusals without a plant were probed outside this tree in the
  run of 2026-12-19, each probe refused (MEASURED, the same console); the device runs of crql.h are row B122's, and this
  gate adds none; another release of DXC, another host, the driver's compiler and latency on a device (NOT_MEASURED)
- Grade: MEASURED, NOT_MEASURED
- Proof again: never: a compiler's output is measured, not proved, inside the project (row B006)

## 5. The other guarantees and measured sentences

### B090 G3: backends with the proved program's bytes
- Claim: every backend gives the same bytes as the proved program on every input (G3)
- Claimed in: `docs/paper/SYSTEM-GUARANTEES.md`, `docs/GUARANTEES-LEDGER.md`
- Stop: no library of the kernel exists
- Kind: layer
- Covers beyond: nothing (DESIGNED in `docs/paper/SYSTEM-GUARANTEES.md`)
- Grade: NOT_MEASURED
- Proof again: later: the printers are designed, not built; those that exist inside Coq print single programs: the C
  text of floor32 and ceil32 (row B076), that of `sf64c` (row B163) and the four texts of `mulhi128` (row B167)

### B091 G4: the floating-point state checked at entry
- Claim: the admitted floating-point state is checked at entry; conversions on integer bits make the turns kernel
  immune to flush-to-zero and denormals-are-zero (G4)
- Claimed in: `docs/paper/SYSTEM-GUARANTEES.md`, `docs/GUARANTEES-LEDGER.md`, `kernel/notes/LIMITATIONS.md`
- Stop: no kernel library calls the check (there is none, G3); of the entry points DH-4 names, Verdandi's MathKernel
  F32 has no library entry and no unified executable prototype exists (ruling SK4-3 (a)); the immunity is argued from
  measured ranges
- Kind: layer
- Covers beyond: the prototype check, which reads the register first, held its rows on one Windows host, the exception
  plants among them, and, in its version of 2026-12-25, on GitHub's x86-64 and arm64 runners (MEASURED,
  `kernel/runtime/README.md` and `docs/engineering/MATHKERNEL-LINUX-CI.md`; arm64's exception plants: row B092); the
  DirectX host runner `demo/dxsqrt32/s1gpu3.c` calls it first and, as first written, refused with exit 4 each of the
  five conditions and one pair planted on its CPU side on one Windows host (MEASURED once, sixteen rows with
  `demo/dxsqrt32/s1gpu2.c` beside it, console sha256
  2daf0400d9d5f6113789bc9f9bd948bd20183f3d7a1eefec17f4562225c9d63f, not in this tree); the immunity (ARGUED,
  `docs/paper/SYSTEM-GUARANTEES.md`)
- Grade: MEASURED, ARGUED
- Proof again: never: a run-time state is checked at entry, not proved

### B092 What the floating-point prototype cannot see
- Claim: the prototype check refuses or reports the states it lists
- Claimed in: `docs/GUARANTEES-LEDGER.md`, `kernel/runtime/README.md`
- Stop: a part of fast-math the compiler does not announce, contraction or any other optimisation in another translation
  unit, a state changed after the check, the state of another thread (the registers are per thread), any processor other
  than x86 and AArch64 beyond what the probes show, AArch64's FPCR.AH and FPCR.DN, a GPU's floating-point behaviour
  (a separate control); read by the check, but shown by no record here: on AArch64, an enabled trap on a core that keeps
  FPCR's trap-enable bits
- Kind: input class
- Covers beyond: what clang announces for each target (MEASURED, `docs/GUARANTEES-LEDGER.md` section 3); an unmasked
  inexact, underflow or denormal exception reported as traps alone, the register left as planted, since the check
  reads the register first and runs its probes masked (MEASURED on one Windows host, `kernel/runtime/README.md`, and on
  GitHub's x86-64 runners, `docs/engineering/MATHKERNEL-LINUX-CI.md`)
- Grade: MEASURED
- Proof again: never: a check of a running program's state cannot see code compiled elsewhere

### B093 G5: every file accounted for
- Claim: every file of the tree is accounted for against the import's manifests (G5)
- Claimed in: `docs/paper/SYSTEM-GUARANTEES.md`, `docs/GUARANTEES-LEDGER.md`, `PROVENANCE.md`
- Stop: who wrote each file's content; that a listed change was ruled or is right, since the check reads the list of
  changes and does not judge it; files in the folders that the check leaves out: .git, __pycache__, libcache, out4 and
  out5 under kernel/coq, and build, libcache, out4 and out5 in orlog/ and verdandi/
- Kind: trust
- Covers beyond: the manifests check with its plants (MEASURED, `tools/check_manifests.py`); authorship as the files
  say it (DECLARED, `PROVENANCE.md`)
- Grade: MEASURED, DECLARED
- Proof again: never: authorship is declared, not proved

### B094 The checks of tools/ci and the CI judge
- Claim: each checker held on honest inputs and seen to fail on each of its plants; the CI judge bound by MK_ANCHOR_CI
- Claimed in: `docs/engineering/MATHKERNEL-LINUX-CI.md`, `.github/workflows/integrity.yml`
- Stop: a plant shows that a check fails where planted, not that it catches every fault; the judge runs as the judged
  commit's own code (ruling SK-2)
- Kind: trust
- Covers beyond: the tests and their frozen predictions (MEASURED, `tools/ci/tests/run_all.py`); the owner's review
  when they set MK_ANCHOR_CI (ARGUED, `docs/engineering/MATHKERNEL-LINUX-CI.md`); `.github/workflows/integrity.yml` runs
  the read audit on GitHub's Linux runner; that its hook judges there the same starts and reads as on Windows, some
  through other events, and does not see a read relative to a folder's descriptor, which
  shutil.rmtree makes there (ARGUED from the documentation of sys.addaudithook and of the audit events,
  `tools/ci/read_audit.py`)
- Grade: MEASURED, ARGUED
- Proof again: later: a judge taken from a trusted copy waits for a later decision of the owner (ruling SK-2)

### B095 The kernel-checked examples of kernel/hardening
- Claim: 57 examples about sincos32i and sincos32z, 32 of them at and near 2^106 in size, and 45 refutations of planted
  claims, accepted by coqc and coqchk, and one narrowing probe, accepted by coqc
- Claimed in: `THEOREMS.md`, `docs/paper/SYSTEM-GUARANTEES.md`, `AGENTS.md`,
  `kernel/hardening/big106/BIG106-NOTE-2026-11-17.md`
- Stop: each example and refutation is a fact at a named input or constant, and the probe says that two narrowing
  functions are equal; none is a statement of the proved table, and the general lemma the law's proof needs is not in
  this tree
- Kind: input class
- Covers beyond: their consoles (MEASURED, `kernel/hardening/big106/runs/big1-console.txt`,
  `kernel/hardening/examples/runs/ex2-console.txt`, `kernel/hardening/plants/runs/refute4-console.txt`,
  `kernel/hardening/r7-probes/narrow1-console.txt`); all of them compiled again, each held to its claim and its axioms
  (MEASURED on one host, 35 of 35 rows, `kernel/hardening/runs/check_examples-run2-console.txt`), and by the CI job that
  does this on every push, on GitHub at 6733816c (MEASURED,
  `docs/engineering/MATHKERNEL-LINUX-CI.md`); that +2^106 is the only input of size 2^23 or
  more that the kernel's rounding to a whole number changes (MEASURED by the exhaustive run,
  `docs/paper/SYSTEM-GUARANTEES.md` section 5.4)
- Grade: MEASURED
- Proof again: Push B or later: the general lemma comes with the law's proof (row B050)

### B096 Plant labels
- Claim: of the 59 plants of sincos32i and sincos32z, 45 are refuted by a Coq theorem
- Claimed in: `kernel/hardening/plants/PLANT-LABELS.md`, `docs/paper/SYSTEM-GUARANTEES.md`, `THEOREMS.md`
- Stop: a gate's refusal shows that it rejects a file, not that the plant's claim is false; the plants of the other
  folders have no such labels, only the field `what` of their entry in the folder's `gate.json`, where a claim was
  judged (the entries of f32, p32, p32r, exp32 and exp32r have no such field); row B148 says what a reading found of
  the claims of all of them
- Kind: input class
- Covers beyond: the labels and refutations (MEASURED, `kernel/hardening/plants/PLANT-LABELS.md`)
- Grade: MEASURED
- Proof again: later: labels for the other folders' plants are not scheduled

### B147 The printed end and the reason of each planted copy's refusal
- Claim: for each planted copy of each gated folder the tree says what the gate prints when it refuses the copy, and why
  the copy is refused; the log of every gate job in CI is held to the printed ends
- Claimed in: `docs/engineering/MATHKERNEL-LINUX-CI.md`, `kernel/coq/PLANT-REASONS.tsv`
- Stop: a printed end is 170 characters at most of what coqc, or the reader of the assumptions, says, not why the copy
  is refused: of the 269 copies of the first 33 folders that must not compile, 138 show the line of the error, and 114
  show only the end of a long message, without the word Error; no program compares a reason with a printed end, so a
  wrong reason passes; and a refusal shows that the gate rejects a file, not that the copy's claim is false (rows B096
  and B148)
- Kind: trust
- Covers beyond: the printed ends, read from the gate jobs of two public CI runs, 51614447978 for hypot32c's ten and
  50431905892 for the other 349 of the first 33 folders; those of the fourteen folders since are of gate runs on the
  authors' host; 340 of the 349 are in the run 50015149627 too, and are equal there once the random name of the gate's
  folder is written as * (MEASURED, `kernel/coq/PLANT-REASONS.tsv`); the check, seen to fail on each of its plants
  (MEASURED, `tools/ci/tests/test_check_gate_log.py`); the reasons, written by agents of one model family from the
  change that each copy makes and from its printed end, and read again by others (ARGUED,
  `kernel/coq/PLANT-REASONS.tsv`; the second reading: `CHANGES-AFTER-IMPORT.md`)
- Grade: MEASURED, ARGUED
- Proof again: never: a reason explains a refusal and is no statement

### B148 What the planted copies change, and which of their claims are false
- Claim: of the 359 planted copies of the first 33 folders, 246 change what is claimed (227 a statement or a definition
  that it speaks of, 19 a table, a generated text or a generated file), 6 a step of a proof, and 107 rest on something
  unproved, or on a smaller claim under the old name; the changed claim is false for 226 of the 246 and still true for
  20, of which 8 change only a blank or a comment; the printed end of the refusal names or shows the change for 276
  copies, only follows from it for 82, and has another cause for 1
- Claimed in: `README.md`, `THEOREMS.md`, `AGENTS.md`, `CHANGES-AFTER-IMPORT.md`
- Stop: agents of one model family read the copies, and their tables are not in this tree; false means that a program
  found an input, a number or a line of text at which the claim fails, on the definitions written again outside Coq; Coq
  has refuted 44 of the 226 (row B096); false is said of the claim as the copy makes it, which can be that two texts are
  equal, so the function of such a copy need not give a wrong result; that the 20 are still true is argued, not proved
- Kind: trust
- Covers beyond: the tables, one line a copy with its evidence (MEASURED and ARGUED as each line says, on 2026-12-24;
  the list of their seven sha256 has the sha256 1e7c8259ec17ab5c186ee98c33aa87aeaa3669afd4e0f9ffab8c2c8d6a304abd); the
  44 refutations, and a 45th, of a changed step of a proof (MEASURED, `kernel/hardening/plants/PLANT-LABELS.md`)
- Grade: MEASURED, ARGUED
- Proof again: later: refutations in Coq for the other folders' copies are not scheduled

### B149 Five rows of the inventory: what scripts write, and what a statement is read with
- Claim: but for the exceptions that the script lists, each with a reason: under kernel/coq, the gate's own folder
  apart, each script and each file that a script writes is named in a gate.json; no string in a comment holds a comment
  mark; a statement file, and each file it is read with, has its imports first, then its scopes, then its definitions;
  each proposition of the statement files is reached from the statements that its folder's closing theorem
  proves; no name hides another file's or a library's
- Claimed in: `docs/engineering/MATHKERNEL-LINUX-CI.md`, `tools/ci/inventory.py`
- Stop: the rows read text by their script's rules, not by Coq's; a file that a script writes is known by four signs
  only, a library's name by two lists that are not complete; the planted changes that still pass are named in the
  script, among them a plant that a script writes and no gate.json names; the known exceptions stand there with a reason
  each, among them five plants of exp32r, which no gate compares with their script, and one optional statement of
  hypot32c, which a step of the closing theorem's proof gives at once
- Kind: trust
- Covers beyond: the rows, each seen to fail on its plants (MEASURED, `tools/ci/tests/test_inventory.py`); what a file
  says to Coq is checked by the gate that compiles it (row B001)
- Grade: MEASURED
- Proof again: never: a reading of texts is no proof

### B150 gate5.py's own rows: a test on one folder
- Claim: the fifth form of the gate refused each of 25 planted faults of a copy of cubesum7, 23 by exactly the rows
  predicted and two before any row; it held the honest copy, and did not believe a forged line of its library log
- Claimed in: `CHANGES-AFTER-IMPORT.md`, `kernel/hardening/gate5/gate5_selftest.py`
- Stop: one folder without dependencies, one run on one host, in the authors' own image; no CI job runs it; it does not
  show that the gate refuses every fault of these kinds, or that its rows are the right ones; the fourth form has its
  own test, `verdandi/mathkernel/F32/gate/gate4_selftest.py`
- Kind: trust
- Covers beyond: the console of the run (MEASURED, `kernel/hardening/gate5/runs/gate5_selftest-run1-console.txt`); the
  planted copies that each gate refuses in every CI run (MEASURED, `docs/engineering/MATHKERNEL-LINUX-CI.md`)
- Grade: MEASURED
- Proof again: never: a test of a script is no proof of it

### B151 Four rows of the inventory: what gate.json, FROZEN.txt and THEOREMS.md say
- Claim: every key of a gate.json is a known word, and each gate.json names at least one plant; every file that a
  folder's FROZEN.txt lists has the listed sha256 (of the lists beside Verdandi's copies, the statement files and the
  definition files they use); each number of gate rows or of plants that THEOREMS.md gives for a folder, in the forms
  that the script names, is the one its gate.json gives
- Claimed in: `docs/engineering/MATHKERNEL-LINUX-CI.md`, `tools/ci/inventory.py`
- Stop: a number said in other words or by another document is not read; the count is worked out from gate.json, so it
  does not show that a gate ran with it; that a folder without a FROZEN.txt should have none is not noticed, nor a
  statement changed together with its line; that a plant tests something is not looked at
- Kind: trust
- Covers beyond: the rows, each seen to fail on its plants (MEASURED, `tools/ci/tests/test_inventory.py`); the gate jobs
  of CI, which print their counts and are held to them (MEASURED, `docs/engineering/MATHKERNEL-LINUX-CI.md`)
- Grade: MEASURED
- Proof again: never: a reading of texts is no proof

### B097 The minimal harness
- Claim: the harness held 8 of 8 on sincos32i and sincos32z with the owner's anchors
- Claimed in: `THEOREMS.md`, `docs/paper/SYSTEM-GUARANTEES.md`, `docs/GUARANTEES-LEDGER.md`
- Stop: it has run on those two folders only; but for the added comment line's run with version 2
  (`kernel/hardening/harness/PREDICTIONS-harness2.md`), its canaries' expected rows were not written down before their
  runs
- Kind: input class
- Covers beyond: the harness consoles (MEASURED, `kernel/hardening/harness/runs/dev1-sincos32i-console.txt` and
  `kernel/hardening/harness/runs/h2-held-console.txt`); the canaries (ARGUED, `docs/paper/SYSTEM-GUARANTEES.md` section
  5.1)
- Grade: MEASURED, ARGUED
- Proof again: later: a run on the other folders is not scheduled

### B098 Ørlǫg's byte-identical backends
- Claim: Ørlǫg's programs are held to byte-identical results on a reference interpreter and Python, C99 and Rust
  backends (measured on its corpus), and its runtimes to 34,405 vectors in two files; its runtimes make every binary64
  NaN the one pattern 0x7FF8000000000000
- Claimed in: `docs/paper/SYSTEM-GUARANTEES.md`, `README.md`, `AGENTS.md`
- Stop: measured on a corpus and on one host, not proved for every program; Skuldd's checks run none of Ørlǫg's
- Kind: input class
- Covers beyond: Ørlǫg's own brief and record (MEASURED there, `orlog/AGENTS.md`,
  `orlog/evidence/logb-scaleb-checks.txt`); the NaN rule is its specification's (DECLARED, `orlog/RUNTIME-SPEC.md`)
- Grade: MEASURED, DECLARED
- Proof again: later: in Ørlǫg's own repository, not in this tree

### B099 Verðandi's deterministic rendering
- Claim: Verðandi renders deterministically
- Claimed in: `docs/paper/SYSTEM-GUARANTEES.md`, `README.md`, `AGENTS.md`
- Stop: Skuldd's checks run none of Verðandi's gates; its own brief claims no determinism across platforms or browsers
- Kind: trust
- Covers beyond: Verðandi's own brief (DECLARED, `verdandi/AGENTS.md`)
- Grade: DECLARED
- Proof again: later: in Verðandi's own repository, not in this tree

### B100 The orlog/ copy and its original (ruling SY-1)
- Claim: the folder orlog/ is Ørlǫg's tree at the commit that PROVENANCE.md pins
- Claimed in: `PROVENANCE.md`, `CHANGES-AFTER-IMPORT.md`
- Stop: drift from the original's main is measured at a time, against a clone's last fetch
- Kind: trust
- Covers beyond: on 2026-11-22 the pin was 0748adaca1dbb5367f40e7dc5f5906079745b4ba and lay on origin/main c398820
  (2026-11-10), as that clone last fetched it at 2026-11-22T00:00:50Z: 1,288 files the same, none changed on
  Skuldd's side, none ahead on the original's (MEASURED, `tools/ci/drift.py`, console sha256
  d434e85d495a2cd08c935be58807700d97b8537fe4269e68406de3e6923375b9); that measurement is of that pin, and the
  re-pins since are the dated notes in `PROVENANCE.md`; on the pin d1cf4aa the drift check held on GitHub at adb87cec
  and at cc98e14c, on the pin 88755ce at 64ece824, and on the present pin, 34edddc, at 68dcad8a (MEASURED,
  `docs/engineering/MATHKERNEL-LINUX-CI.md`)
- Grade: MEASURED
- Proof again: never: equality with a moving original is measured, not proved; `.github/workflows/drift.yml`
  measures it again on every push and weekly

### B101 The verdandi/ copy and its original (ruling SY-1)
- Claim: the folder verdandi/ is Verðandi's tree at the commit that PROVENANCE.md pins, with
  the changes that CHANGES-AFTER-IMPORT.md lists
- Claimed in: `PROVENANCE.md`, `CHANGES-AFTER-IMPORT.md`
- Stop: drift from the original's main is measured at a time, against a clone's last fetch, which was old
- Kind: trust
- Covers beyond: on 2026-11-22 the pin was 94d7c28a446cb3df7f0b01d59687f716c9ecb8f8, which was origin/main as that
  clone last fetched it at 2026-11-17T18:52:22Z (GitHub itself not read): 733 files the same, 48 differing on
  Skuldd's side, each with its classification row, none ahead on the original's (MEASURED, `tools/ci/drift.py`,
  console sha256 9f6e166cacbd165caa08cc30f0cb45ab9518cc0b400d35bf6617d097b57eee01); that measurement is of that
  pin, and the re-pins since are the dated notes in `PROVENANCE.md`; on the pin 1e25935 the drift check held on GitHub
  at adb87cec and at cc98e14c, and on the present pin, 5dead7f, at 6733816c (MEASURED,
  `docs/engineering/MATHKERNEL-LINUX-CI.md`)
- Grade: MEASURED
- Proof again: never: equality with a moving original is measured, not proved; `.github/workflows/drift.yml`
  measures it again on every push and weekly

### B102 The floor and ceiling sweep job's check
- Claim: the sweep job's check held on one host with clang alone, on both candidate sweeps
- Claimed in: `docs/engineering/MATHKERNEL-LINUX-CI.md`, `kernel/records/INDEX.md`
- Stop: these runs are of one host and one compiler; GitHub's runners have run the check on the candidate fclink with
  GCC and clang (row B064), and no run there on the candidate p1 is recorded
- Kind: trust
- Covers beyond: the two local runs (MEASURED, `kernel/records/fclink/local-fclink-run1.txt` and
  `kernel/records/floor32/local-p1-run1.txt`, by `tools/ci/check_sweep.py`; the run on p1 read the p1 lines of
  `tools/ci/SWEEP-SOURCE.txt` before their freeze-list line was added that day, so it has no freeze list row); a run on
  the p1 lines as shipped, its freeze list row included, held 19 of 19 rows on the same host (MEASURED,
  `kernel/records/floor32/local-p1-run2.txt`); a second run of the candidate fclink, on this tree once
  `kernel/coq/fclink` was in it (MEASURED, `kernel/records/fclink/sweep-real-r1.txt`); on GitHub, the candidate p1
  (NOT_MEASURED)
- Grade: MEASURED, NOT_MEASURED
- Proof again: never: a sweep measures one machine's outputs; the job adds machines, not proof

### B104 The imported parts' commands run in this tree
- Claim: what the tables of AGENTS.md say each command found on the import does when it is run in this tree
- Claimed in: `AGENTS.md`
- Stop: each command was run on the import (2026-11-17), on one host, or on a model of this layout, or only read, as
  its line says; the runs' consoles are not in this tree, and a later change to the tree could change what a command
  does
- Kind: input class
- Covers beyond: the authors' account in the tables (DECLARED, `AGENTS.md`)
- Grade: DECLARED
- Proof again: never: what a command does on a tree is found by running it, not proved

### B105 The corrections note of 2026-11-16: facts about the gates of sincos32i and sincos32z
- Claim: the value of the frozen shape of sincos32i at 2^-149 (item 6); that the gate never reads the statement field
  of gate.json (item 9); how many rows of the two gates concern files that the closing theorem does not load (item 10)
- Claimed in: `kernel/notes/CORRECTIONS-2026-11-16.md`, `THEOREMS.md`
- Stop: each was computed, run or counted once in the authors' workspace; the
  consoles the note names are not in this tree
- Kind: trust
- Covers beyond: the note's own account and grades (DECLARED, `kernel/notes/CORRECTIONS-2026-11-16.md`); item 10's two
  counts, made by agents, are corrected in the note's last section to 124 and 172 (MEASURED from the two gate.json
  files, the table in `THEOREMS.md` under What the gate counts); that no
  script of the gate reads a field named statement, by a search of `kernel/coq/gate/gate4.py` and the scripts beside
  it (ARGUED, `kernel/coq/gate/gate4.py`); item 6's value is also an example that coqc and coqchk accepted (MEASURED,
  `kernel/hardening/examples/runs/ex2-console.txt`; row B095)
- Grade: MEASURED, DECLARED, ARGUED
- Proof again: never: what a script reads and a count of rows are read or counted, not proved; item 6's value is an
  example checked by Coq, by no gate (row B095)

### B106 Run times in the workflows' comments
- Claim: the run times the comments of the workflows Integrity and MathKernel on Linux give for the tests, the read
  audit and the sweep job's runs, from which their time limits are set, and the time the comment of the tests'
  runner gives for its slowest test on the tree of Push A's batch
- Claimed in: `.github/workflows/integrity.yml`, `.github/workflows/mathkernel-linux.yml`, `tools/ci/tests/run_all.py`
- Stop: measured on one Windows host, some runs beside others; no time of a run on GitHub's runners is recorded here
- Kind: input class
- Covers beyond: the sweep times, from three of the four sweep-check records (MEASURED,
  `kernel/records/floor32/local-p1-run1.txt`, `kernel/records/fclink/local-fclink-run1.txt` and
  `kernel/records/fclink/sweep-real-r1.txt`); the times of the tests alone, of the read audit and of the slowest
  test, from the authors' runs on that host on 2026-11-22, each console giving its start and end (MEASURED, records
  kept outside this tree, sha256 6c3937c7d1e1d86c7977f5c662aeacc6951d966db962617a22f1d956e49a2bf5 (the tests alone),
  db5f6b84b209cfa9ccace9f06558a20b412fd3f7966fbca9d35ab57bcc36cf99 (the read audit) and
  2b7e2e2f67b7ce13b63e6e080ab3f70b4aca2005352b1e73f27a25c1908e5f24 (test_inventory, beside other runs)); on GitHub's
  runners (NOT_MEASURED)
- Grade: MEASURED, NOT_MEASURED
- Proof again: never: a run time is measured per machine, not proved

### B114 DXSQRT32: the conclusion's text searches, counts and readings of Print Assumptions
- Claim: the sentences of the conclusion of the DirectX work graded MEASURED that report a text search, a count or a
  line of the files of kernel/coq/dxsqrt32 (in its Prior art: that no file names Flocq's Bsqrt or Fsqrt, or Coq's
  Z.sqrt, Z.sqrtrem or Pos.sqrtrem; the lines cited and the 4,105 tuples of the model check; the files that call
  vm_compute, lia and lra, and that none uses native_compute or primitive integers, floats or arrays; what the decoding
  copy holds), and those that report which axioms Print Assumptions printed for the exports of the folder's proofs in
  runs outside the gate (rows S3 and P5 of its Prior art, and its paragraph on DX_INDEPENDENT), and THEOREMS.md's
  sentence on DX_INDEPENDENT
- Claimed in: `docs/engineering/DXSQRT32.md`, `THEOREMS.md`, `kernel/records/INDEX.md`
- Stop: each search and count was made once, on the folder's files; a text search shows what the files' text holds,
  not what Coq loads, and does not reach the libraries they import; the axioms were read from the consoles of runs
  outside the gate, one of them paired with the order of its run's file, and no gate row checks the axioms of any
  export but those of the closing theorem (row B113)
- Kind: trust
- Covers beyond: the folder's files, which a reader can search again (MEASURED, `kernel/coq/dxsqrt32`); the console
  of the Print Assumptions run of DX_INDEPENDENT's proof (MEASURED, `kernel/records/dxsqrt32/dx8-pa1-console.txt`); an
  earlier run's console and its Print Assumptions file, kept outside this tree (MEASURED, `kernel/records/INDEX.md`
  gives their sha256)
- Grade: MEASURED
- Proof again: never: a text search, a count and the reading of a console are measured on the files and runs as they
  stand, not proved

### B124 RAYLINE7, RAYLINE7S, RL7_CODE: trust in Coq and the image
- Claim: `rayline7.RAYLINE7_Statement.RAYLINE7`, `rayline7s.RAYLINE7S_Statement.RAYLINE7S` and
  `rayline7w.RL7_CODE_Statement.RL7_CODE`, each implied by its proof on no axiom
- Claimed in: `THEOREMS.md`, `docs/engineering/RAYLINE7.md`
- Stop: Coq 8.20.1's kernel and coqchk (row B001), and the image the gates ran in (row B003)
- Kind: trust
- Covers beyond: each gate held on the authors' host under its anchor, its Print Assumptions exactly "Closed under the
  global context", every module rechecked by coqchk -norec (MEASURED, the consoles under `kernel/records/rayline7/`);
  those runs took the outside libraries from the library log, and the pilot with `--recheck` checked all 182 for
  `rayline7` and held (MEASURED, one run, the same folder); the Linux CI's runs of the three gates that held (MEASURED,
  `docs/engineering/MATHKERNEL-LINUX-CI.md`); five functions of `kernel/coq/rayline7/Rayline7.v` equal those of its
  first version, on no axiom (MEASURED, the console kept is that of the probe's third run and no gate repeats it,
  `kernel/records/rayline7/probe/Probe7.v`); the large checks of the three proofs are computed by Coq's virtual machine
  when the proofs are compiled, and checked again by coqchk (row B001)
- Grade: MEASURED
- Proof again: never: a gate run is the proof checked on one machine, measured, not proved (row B003)

### B125 RAYLINE7, RL7_CODE: the layer from Coq to the law and to C
- Claim: the counts 5, 22, 60, 120, 120, 0, as the law and its model print them, and the 120 words, as the law and the
  sweep print them
- Claimed in: `docs/engineering/RAYLINE7.md`, `kernel/records/rayline7/README.md`
- Stop: the law (an Orlog program) and the sweep (a C program) are not Coq's definitions; that their tables are the
  statement's `zero3` and their words the statement's `word_chi` is argued, not proved
- Kind: layer
- Covers beyond: RL7_CODE proves the 120 words in Coq (GATED, `rayline7w.RL7_CODE_Statement.RL7_CODE`); the
  law's 120 words equal the sweep's list and the model's, and its 128 lines equal the model's, on Python,
  C99 and Rust at Ørlǫg's commit d1cf4aa, the pin of `orlog/` until 2026-12-25 (MEASURED,
  `kernel/records/rayline7/`); of the counts per number of things, RL7_CODE states the 120 on eight things and RAYLINE7
  the 0 on nine; those on four to seven things are computed inside the proof of RAYLINE7 but not stated in Coq
- Grade: GATED, MEASURED, ARGUED
- Proof again: later: a statement of the counts on four to seven things would move them across; the programs stay
  measured

### B126 RAYLINE7, RAYLINE7S, RL7_CODE: the input class (the rays of F_7 only)
- Claim: `rayline7.RAYLINE7_Statement.RAYLINE7`, `rayline7s.RAYLINE7S_Statement.RAYLINE7S`,
  `rayline7w.RL7_CODE_Statement.RL7_CODE`
- Claimed in: `THEOREMS.md`, `docs/engineering/RAYLINE7.md`
- Stop: the statements are about F_7 with its cubes divided out, about points in a plane over F_7 or over the field of
  four elements, and about tables in which every pair has one of the three rays; RL7_CODE speaks of eight things and of
  numbers below 3^20 only
- Kind: input class
- Covers beyond: nothing in this tree; over F_13 with its cubes divided out the lift statement is reported false (the
  evidence block of `docs/engineering/RAYLINE7.md`, two scripts outside this tree, not stated in Coq); no other field's
  quotient is stated or measured
- Grade: NOT_MEASURED
- Proof again: never: over F_13 the statement is reported false; any other field needs a new statement

### B127 RAYLINE7, RAYLINE7S, RL7_CODE: the model (a table as a function)
- Claim: the three statements
- Claimed in: `THEOREMS.md`, `docs/engineering/RAYLINE7.md`
- Stop: a table is a function from pairs of natural numbers to rays, read only at a < b < n; the statements say
  nothing of its values elsewhere; RL7_CODE's numbering of the pairs is the statement's own definition
- Kind: model
- Covers beyond: the statement files, read there: `kernel/coq/rayline7/RAYLINE7_Statement.v` and
  `kernel/coq/rayline7s/RAYLINE7S_Statement.v` by their author only; `kernel/coq/rayline7w/RL7_CODE_Statement.v`, whose
  word_chi holds the numbering and the normal form, by its author and one reader of the same model family
- Grade: ARGUED
- Proof again: never: a model is chosen, not proved

### B128 CUBICSIGN: trust in Coq, the image and a computation
- Claim: `cubicsign.CUBICSIGN_Statement.CUBICSIGN`, implied by its proof on no axiom
- Claimed in: `THEOREMS.md`
- Stop: Coq 8.20.1's kernel and coqchk (row B001), and the container image the gate runs in; the proof's last step
  is a computation over the numbers up to 999, which checks every prime p with p mod 3 = 1, run by vm_compute when the
  proof is compiled and checked again by coqchk, by the authors' statement without that machine (DECLARED, row B001)
- Kind: trust
- Covers beyond: the folder's gate (`kernel/coq/cubicsign/gate.json`) requires Print Assumptions to be exactly
  "Closed under the global context", rechecks every module with coqchk -norec, and refuses three plants: two false
  statements and a checker whose hint is a cube, refused where the computation's result is checked (ARGUED: read in that
  file and in `kernel/coq/gate/gate5.py`); that the plants are refused is seen in the runs of the gate (MEASURED,
  `docs/engineering/MATHKERNEL-LINUX-CI.md`)
- Grade: MEASURED, ARGUED
- Proof again: never: a gate run is the proof checked on one machine, measured, not proved (row B003)

### B129 CUBICSIGN: the input class (primes up to 999)
- Claim: `cubicsign.CUBICSIGN_Statement.CUBICSIGN`
- Claimed in: `THEOREMS.md`
- Stop: CUBICSIGN is T 999: it states, for the primes p up to 999 with p mod 3 = 1, when the cubic classes are thin,
  Gauss's count of consecutive cubes, and that the count's L and M exist; it says nothing of a larger prime
- Kind: input class
- Covers beyond: nothing in this tree; for a prime above 999 none of the three is stated or measured
- Grade: NOT_MEASURED
- Proof again: later: a larger bound needs its own computation; every prime needs a proof of the theorems themselves

### B130 CUBESUM7: trust in Coq, the image and a computation
- Claim: `cubesum7.CUBESUM7_Statement.CUBESUM7`, implied by its proof on no axiom
- Claimed in: `THEOREMS.md`
- Stop: Coq 8.20.1's kernel and coqchk (row B001), and the container image the gate runs in; one step of the proof, the
  lemma check_true, is a computation over the 343 triples of remainders mod 7, run by vm_compute when the proof is
  compiled and checked again by coqchk, by the authors' statement without that machine (DECLARED, row B001)
- Kind: trust
- Covers beyond: the folder's gate (`kernel/coq/cubesum7/gate.json`) requires Print Assumptions to be exactly
  "Closed under the global context", rechecks every module with coqchk -norec, and refuses three plants: two false
  statements and a list of remainders without 6, refused where the list is proved to hold every remainder (ARGUED: read
  in that file and in `kernel/coq/gate/gate5.py`); that the plants are refused is seen in the runs of the gate
  (MEASURED, `docs/engineering/MATHKERNEL-LINUX-CI.md`)
- Grade: MEASURED, ARGUED
- Proof again: never: a gate run is the proof checked on one machine, measured, not proved (row B003)

### B131 CUBESUM7: the model (integers, and what is not stated)
- Claim: `cubesum7.CUBESUM7_Statement.CUBESUM7`
- Claimed in: `THEOREMS.md`
- Stop: x, y and z are Coq's integers (Z), unbounded; the statement says nothing of a fixed-width integer type; of
  the equation x^3 + y^3 = z^3 it says only that 7 divides x y z, not that the equation has no solution with x y z
  nonzero (Fermat's theorem for the exponent 3 is not stated here)
- Kind: model
- Covers beyond: the statement file (`kernel/coq/cubesum7/CUBESUM7_Statement.v`), read there by its author only
- Grade: ARGUED
- Proof again: never: a model is chosen, not proved

### B132 CUBICCLASS: trust in Coq, the image and a computation
- Claim: `cubicclass.CUBICCLASS_Statement.CUBICCLASS`, implied by its proof on no axiom
- Claimed in: `THEOREMS.md`
- Stop: Coq 8.20.1's kernel and coqchk (row B001), and the container image the gate runs in; two of the statement's
  four parts, the census and TB 999, are proved by computations over the numbers up to 999, run by vm_compute when
  the proof is compiled and checked again by coqchk
- Kind: trust
- Covers beyond: the folder's gate (`kernel/coq/cubicclass/gate.json`) requires Print Assumptions to be exactly
  "Closed under the global context", rechecks every module with coqchk -norec, and refuses four plants: three false
  statements (a Gauss count, the census, SHIFT), each refused where the proof is typed against the statement or
  where the census's computation is checked, and a checker whose hint for 19 fails rep, refused where the
  computation's result is checked (ARGUED: read in that file and in `kernel/coq/gate/gate5.py`); that the plants are
  refused is seen in the runs of the gate (MEASURED, `docs/engineering/MATHKERNEL-LINUX-CI.md`)
- Grade: MEASURED, ARGUED
- Proof again: never: a gate run is the proof checked on one machine, measured, not proved (row B003)

### B133 CUBICCLASS: the input class (the counts for primes up to 999)
- Claim: `cubicclass.CUBICCLASS_Statement.CUBICCLASS`
- Claimed in: `THEOREMS.md`
- Stop: COVER and SHIFT are stated for every prime p with p mod 3 = 1 and every L and M with 4p = L^2 + 27 M^2 and L mod
  3 = 1; TB 999 (Gauss's nine counts at shift 1, the rule for 2, and that L and M exist) is stated only for those primes
  up to 999, and the census only for 1 to 999; nothing but SHIFT is stated of a larger prime's counts
- Kind: input class
- Covers beyond: nothing in this tree; for a prime above 999 the values of the counts are neither stated nor measured
- Grade: NOT_MEASURED
- Proof again: later: a larger bound needs its own computation; every prime needs a proof of Gauss's counts themselves

### B134 CUBICCLASS: the model (labels fixed by L and M)
- Claim: `cubicclass.CUBICCLASS_Statement.CUBICCLASS`
- Claimed in: `THEOREMS.md`
- Stop: a number's class is the statement's own label cls, fixed by L and M through three tests on u^((p-1)/3), with
  no generator chosen, and 3 for a number that passes none; that label 0 falls exactly on the cubes mod p, and any
  form with a chosen generator, are not stated
- Kind: model
- Covers beyond: the statement file (`kernel/coq/cubicclass/CUBICCLASS_Statement.v`), read there by its author only
- Grade: ARGUED
- Proof again: never: a model is chosen, not proved

### B135 CUBICACF: trust in Coq, the image and a computation
- Claim: `cubicacf.CUBICACF_Statement.CUBICACF`, implied by its proof on no axiom
- Claimed in: `THEOREMS.md`
- Stop: Coq 8.20.1's kernel and coqchk (row B001), and the container image the gate runs in; the proof uses
  CUBICCLASS's proof (row B132), whose TB 999 is proved by a computation
- Kind: trust
- Covers beyond: the folder's gate (`kernel/coq/cubicacf/gate.json`) requires Print Assumptions to be exactly
  "Closed under the global context", compiles and rechecks the folder cubicclass it depends on, rechecks every
  module with coqchk -norec, and refuses one plant: the statement with -1 for -2, refused where the proof is typed
  against the statement (ARGUED: read in that file and in `kernel/coq/gate/gate5.py`); that the plant is refused is seen
  in the runs of the gate (MEASURED, `docs/engineering/MATHKERNEL-LINUX-CI.md`)
- Grade: MEASURED, ARGUED
- Proof again: never: a gate run is the proof checked on one machine, measured, not proved (row B003)

### B136 CUBICACF: the input class (primes up to 999)
- Claim: `cubicacf.CUBICACF_Statement.CUBICACF`
- Claimed in: `THEOREMS.md`
- Stop: CUBICACF is stated for the primes p up to 999 with p mod 3 = 1, where TB 999 gives Gauss's counts; it says
  nothing of a larger prime
- Kind: input class
- Covers beyond: for every prime p with p mod 3 = 1, a known character sum and two boundary terms give 1 and -2 (ARGUED,
  `README.md`, its Prior art row on this folder); for a prime above 999 nothing is measured (NOT_MEASURED)
- Grade: ARGUED, NOT_MEASURED
- Proof again: later: a larger bound needs CUBICCLASS's counts at that bound, if proved this way; a proof for every
  prime is not drafted

### B137 CUBICACF: the model (a formal cube root of unity)
- Claim: `cubicacf.CUBICACF_Statement.CUBICACF`
- Claimed in: `THEOREMS.md`
- Stop: the autocorrelation is a pair (a, b) standing for a + b w with w^2 = -1 - w, a formal cube root of unity,
  not a complex number; the sequence is 0 at the multiples of p by the statement's choice, and its other values are
  CUBICCLASS's labels
- Kind: model
- Covers beyond: the statement file (`kernel/coq/cubicacf/CUBICACF_Statement.v`), read there by its author only
- Grade: ARGUED
- Proof again: never: a model is chosen, not proved

### B138 SINCOS32_CR_JOINED_OF_CLEAR: the finite check CRQ_CLEAR, as for SINCOS32_CR_OF_CLEAR
- Claim: `sincos32j.SINCOS32_CR_Joined_Statement.SINCOS32_CR_JOINED_OF_CLEAR`
- Claimed in: `THEOREMS.md`, `README.md`, `docs/GUARANTEES-LEDGER.md`
- Stop: the statement is an implication: SINCOS32_CR_JOINED holds if the finite check CRQ_CLEAR of
  `kernel/coq/sincos32c/CRQ_Clear.v` holds; its proof passes through `sincos32c`'s SINCOS32_CR_OF_CLEAR, so it
  rests on CRQ_CLEAR exactly as that statement does, and no folder gate checks CRQ_CLEAR
- Kind: trust
- Covers beyond: what covers CRQ_CLEAR is row B119's (MEASURED, `kernel/longgate/sincos32c/README.md`); the folder's
  gate (`kernel/coq/sincos32j/gate.json`) requires Print Assumptions to be exactly the tier's four axioms, so CRQ_CLEAR
  stays a hypothesis and is assumed nowhere (ARGUED: read in that file, which names the tier, and in
  `kernel/coq/gate/gate4.py`)
- Grade: MEASURED, ARGUED
- Proof again: later: as for row B119, no CI run on a push or a pull request gates the slices

### B139 SINCOS32_CR_JOINED: the input class (crq at the patterns of Flocq's binary32 floats)
- Claim: `sincos32j.SINCOS32_CR_Joined_Statement.SINCOS32_CR_JOINED_OF_CLEAR`
- Claimed in: `THEOREMS.md`
- Stop: the statement quantifies over Flocq's binary32 floats x and runs crq, a function on the integers, at
  Bits.bits_of_b32 x only; of crq at any other integer it says nothing, and that Bits.bits_of_b32 reaches every
  32-bit pattern is Flocq's, not stated here; every NaN is one class, whose results it states (the pattern
  7FC00000 twice) whatever the input's payload or sign
- Kind: input class
- Covers beyond: at every 32-bit pattern the transcription crqlc of `kernel/coq/sincos32c/crql.h` returns crq's
  pair (GATED, `sincos32c.CRQL_Limb_Statement.CRQL_LIMB`), so where the statement speaks of crq it speaks of what
  crqlc returns
- Grade: ARGUED, GATED
- Proof again: never: the class is every binary32 input, and an integer outside 32 bits is no binary32 pattern

### B140 SINCOS32_CR_JOINED: the model (crq read through Flocq's encoding, RN32, and no program)
- Claim: `sincos32j.SINCOS32_CR_Joined_Statement.SINCOS32_CR_JOINED_OF_CLEAR`
- Claimed in: `THEOREMS.md`
- Stop: the kernel's two functions are read on Flocq's binary32 floats through Flocq's Bits.bits_of_b32 and
  Bits.b32_of_bits; a result's value is compared with RN32, Flocq's rounding with FLT_exp (-149) 24 and ties to
  even, which has no overflow and no infinity; it names no other rounding mode and no exception flag; and it is
  about crq, a Coq function, not about a C or HLSL text, a compiler, a device or another kernel (the faithful
  kernel of `sincos32` is not raised)
- Kind: model
- Covers beyond: that Flocq's decoding is IEEE 754's is row B112's trust; the statement file
  (`kernel/coq/sincos32j/SINCOS32_CR_Joined_Statement.v`) says how RN32 is read and that J_VALUE states the results
  finite at every finite input, read there by its authors only; that crqlc follows crql.h, and what compilers and
  devices compute from it, are rows B121 and B122
- Grade: ARGUED
- Proof again: never: a model is chosen, not proved

### B142 HYPOT32C_CR: the input class (binary64 values that are binary32 numbers, infinities, NaN)
- Claim: `hypot32c.HYPOT32C_Statement.HYPOT32C_CR`
- Claimed in: `THEOREMS.md`, `README.md`, `docs/GUARANTEES-LEDGER.md`, `docs/engineering/HYPOT32C.md`,
  `demo/nearest/README.md`
- Stop: a finite binary64 input that is no binary32 number, or is above FMAX32 in size, is outside the finite
  clause (beside an infinity or a NaN the other two clauses take it); the NaN is one class (Flocq's
  BinarySingleNaN), so a NaN's payload, sign and quiet bit are neither read nor stated
- Kind: input class
- Covers beyond: every binary32 datum, widened exactly, is in the class (ARGUED: `bits32.BITS32_Statement.BITS32`, its
  part B32_WIDEN, makes a finite one a number of the binary32 format, and `kernel/coq/p32r/P32R_Statement.v` names
  FMAX32 as the largest); nothing covers other pairs of finite binary64 inputs
- Grade: ARGUED
- Proof again: never: the class is the function's domain

### B143 HYPOT32C_CR: the model (RN32 without overflow, the result as a binary64 value)
- Claim: `hypot32c.HYPOT32C_Statement.HYPOT32C_CR`
- Claimed in: `THEOREMS.md`, `README.md`, `docs/GUARANTEES-LEDGER.md`, `docs/engineering/HYPOT32C.md`,
  `demo/nearest/README.md`
- Stop: the function returns a binary64 value. Where the root is below the overflow threshold the statement says that
  this value is a binary32 number, the nearest one; at or above it, that it is the nearest number of the format without
  an upper exponent bound, which is at least 2^128. That storing it as binary32 then gives an infinity is IEEE 754's
  conversion, not stated; no exception flag and no other rounding mode is stated
- Kind: model
- Covers beyond: the convention is `kernel/coq/p32r/P32R_Statement.v`'s (ARGUED); a +0 result and the positive sign of
  every finite result are stated, which row B014 leaves open for the older functions (GATED,
  `hypot32c.HYPOT32C_Statement.HYPOT32C_CR`)
- Grade: ARGUED, GATED
- Proof again: later: a statement on 32-bit patterns, as `bits32` is for floor32, is not in this tree

### B144 HYPOT32C_CR: from the IEEE operations to a program's text
- Claim: `hypot32c.HYPOT32C_Statement.HYPOT32C_CR`
- Claimed in: `THEOREMS.md`, `README.md`, `docs/GUARANTEES-LEDGER.md`, `docs/engineering/HYPOT32C.md`,
  `demo/nearest/README.md`
- Stop: no statement says that a program's text performs these operations, in this order, on these constants
- Kind: layer
- Covers beyond: no theorem, and no C, HLSL or Rust text in this tree; one Python text repeats the function's steps,
  `demo/nearest/try_hypot.py` (MEASURED, row B146); the authors ran a law text of the function through C99 and Rust
  outside this tree (NOT_MEASURED here)
- Grade: MEASURED, NOT_MEASURED
- Proof again: later: the printers of row B015

### B145 The published hypot32: faithful, not always the nearest number
- Claim: hypot32 misses the nearest binary32 number on 3,618,773,080 ordered pairs of finite inputs, and on no others
  (results read as binary32, where 2^128 and more is one infinity); tried on their 1,813,044 base pairs, hypot32c
  misses on none, and without its term lo on 1,080,321
- Claimed in: `README.md`, `kernel/notes/LIMITATIONS.md`, `docs/GUARANTEES-LEDGER.md`, `docs/engineering/HYPOT32C.md`,
  `demo/nearest/README.md`
- Stop: no statement says it of hypot32; programs of the authors, which are not in this tree, counted the pairs as base
  pairs and their images by sign, exchange and a power of two; that there are no others is argued on paper
- Kind: trust
- Covers beyond: the count, the pairs by cause and the trials (MEASURED on 2026-12-24, two consoles kept outside this
  tree, sha256 b333059847c8e19b98b52dc18a748b9d1a51ad9980b762e8ff815ae7ef4ba468 and
  12a2f91b513ee1305d467c0c28df6afa0f09354a45ecf22337120ebf4e0fd1fa); that there are no others (ARGUED outside this
  tree, as `docs/engineering/HYPOT32C.md` says)
- Grade: MEASURED, ARGUED
- Proof again: never: correct rounding is not claimed of hypot32; hypot32c, a new function, has it (rows B142 to B144)

### B146 The steps of hypot32c in Python: a demonstration, on one host
- Claim: the program demo/nearest/try_hypot.py, which repeats the steps of hypot32c in Python, gave the nearest binary32
  number (results read as binary32, where 2^128 and more is one infinity) on each of the 222,075 pairs of its run, where
  the plain binary64 formula and the hypotf of one Windows computer's C library, ucrtbase, each missed it on 11,056: one
  named pair, 11,055 of 22,074 pairs built next to a midpoint or on one, and none of 200,000 random pairs; asked by a
  script outside this tree, its function gave it on each of the 1,813,044 base pairs of row B145 too, where both missed
  it every time
- Claimed in: `README.md`, `demo/nearest/README.md`, `docs/engineering/HYPOT32C.md`
- Stop: one text, run on one host with one version of Python and one C library, on those pairs and not on every pair;
  no statement is about the text, about Python's arithmetic or about a C library
- Kind: layer
- Covers beyond: the run, in about one second; that this hypotf gave the plain formula's answer on each pair, and that
  on the built pairs the wrong neighbour is farther from the length by less than 2 billionths of the gap between the
  two; its self-test, 12 of 12 rows, seven wrong functions and three wrong judges noticed; its three functions beside
  the definitions read from `kernel/coq/hypot32c/HYPOT32C_Statement.v` and `kernel/coq/ieee64/IEEE64_Statement.v`, equal
  operation by operation; its judge beside another that takes no root, equal on 40,340 pairs; the base pairs (MEASURED
  on 2026-12-24, one console, sha256 3bf873214635b362bdb8b836ec9301f3c136a2dc6710a1f8fdabd99cffc1044e, and the scripts
  it names, not in this tree); that the rows of the plain formula and of hypot32c read the same wherever Python computes
  in IEEE 754's binary64 (ARGUED, `demo/nearest/README.md`); Linux, macOS, other C libraries and other versions of
  Python (NOT_MEASURED)
- Grade: MEASURED, ARGUED, NOT_MEASURED
- Proof again: never: a run of a program is measured, not proved, inside the project (row B006); a text printed from the
  Coq function is row B144's

### B152 The plain examples of the statements
- Claim: from 42 of the 56 statement files of the proved table, with the definitions that each imports, and not from its
  proof, Coq derives the facts of its example file, 768 facts in 42 files; the other fourteen have no example of their
  own yet; where a part of the statement is made to say nothing (a part that is only a condition: impossible), or is
  changed in one of the ways that the record's list of plants names, the derivation fails
- Claimed in: `kernel/records/examples/EXAMPLES.md`, `README.md`, `THEOREMS.md`
- Stop: a few numbers for each statement; no program compares the words of `EXAMPLES.md` with the facts; a refusal is
  about the derivation as it is written; the facts of two statements hold only given CRQ_CLEAR
  (row B119), and four facts of RAISE32 only given RAISE32_CLEAR; in four files
  (IEEE64, SINCOS32_IEEE, CRQ_NOWRAP, CRQL_LIMB) Coq also works out one of the two functions that the statement
  compares, and six files have no run that hides a function from Coq
- Kind: input class
- Covers beyond: the record's own check, with its planted faults, in one run on one host, 989 rows (MEASURED,
  `kernel/records/examples/console-4.txt`, its plants in `kernel/records/examples/plants.json`; the consoles 1 to 3
  beside it are earlier runs, without the newest files); the files compiled again with those of row B095, each held to
  its claim and its axioms (MEASURED on the same host with 40 of the 42 files, 39 of 39 rows,
  `kernel/hardening/runs/check_examples-run5-console.txt`); the CI job that does this second check on every push held
  on GitHub at 380d6489 and at 64ece824 with 40 files (MEASURED, `docs/engineering/MATHKERNEL-LINUX-CI.md`); that
  these facts are the ones a reader needs (NOT_MEASURED)
- Grade: MEASURED, NOT_MEASURED
- Proof again: never: examples show what a statement says; the statement's own proof is its folder's

### B153 crql.h in a program of your own: an example, its check sum and a list of 512 blocks
- Claim: the program demo/sincos32c/turn.c, built with crql.h, prints the five lines and the check sum that
  docs/USING-CRQL.md shows, and the program demo/sincos32c/blocks.c finds the sha256 of its blocks equal to those of
  kernel/records/sincos32c/blocks-512.txt
- Claimed in: `docs/USING-CRQL.md`, `README.md`
- Stop: the check sum is taken over 8,388,608 of the 2^32 patterns, spread evenly, and CI compares three of the 512
  blocks, where every answer is 0, 1, -1 or the NaN pattern; that the stored sums belong to right answers rests on rows
  B119 to B122; no statement is about a compiler or a device
- Kind: layer
- Covers beyond: clang 22.1.8 on one Windows host and GCC 14.2.0 under Linux on the same one (MEASURED on 2026-12-25,
  consoles sha256 af90eabdf3d3c97e10b8588e752aa46d9b6ad54da245d09d2057fc575acd7517 and
  713e0aabcb062506ca79963b83a2704d4bf8a4058e5c0a2a9c33078b894f0da7, not in this tree); the job dxmc, which repeats it
  with GCC and clang on x86-64 and arm64 at every change (`demo/sincos32c/check_page.py`) and held on GitHub at 6733816c
  (MEASURED, `docs/engineering/MATHKERNEL-LINUX-CI.md`); of thirteen faults planted in the constants and the text the
  check sum saw twelve, the three blocks saw four, and the thirteenth changed no answer that was tried (MEASURED on that
  host, console sha256 2d8d206c410970b620d5ea971ec9e730c777b4a3c058965711ba7994ed108417, not in this tree); what the
  page says of a C library's sine and cosine (console sha256
  a0ed9dd50a52f7f9ae48b5f39712c198beee09069334727c2feb5fb54503790d), of its floor and ceiling where tiny numbers are
  read as zero (console sha256 6305e79c77fdd41d388e4775bc59d6b96358ff6262afa38c539ef5fe05e088b5), of the compiler's
  options and the time of a call (consoles sha256 59039703d6f7621531f181f781e0a80124cc928481527d6c71aef56485b77ec6 and
  6b448b4ae34c4c9b507284e0719681b55ddaff59f5a78cab6cd6902478add85b) and of an `int` of 16 bits (no console is named) is
  MEASURED on that computer only, outside this tree; the other 509 blocks with GCC or on arm64, and any other compiler
  or processor (NOT_MEASURED)
- Grade: MEASURED, NOT_MEASURED
- Proof again: never: a compiler and a device are measured, not proved, inside the project (row B006)

### B154 RSQRT32_CR: the model without overflow
- Claim: `rsqrt32cr.RSQRT32CR_Statement.RSQRT32_CR`
- Claimed in: `THEOREMS.md`, `README.md`, `docs/GUARANTEES-LEDGER.md`, `docs/paper/SYSTEM-GUARANTEES.md`,
  `docs/engineering/RSQRT32CR.md`
- Stop: p32's rsqrt32 graph over Flocq's FLT model of binary64, in which nothing overflows
- Kind: model
- Covers beyond: the graph and its inputs are RSQRT32's, so what row B011 cites holds of it as it stands: on every input
  of the statement the result is a finite binary32 number (`p32r.P32R_Statement.P32R`, its part RSQRT32_FINITE)
- Grade: GATED
- Proof again: now: that statement is gated in this tree

### B155 RSQRT32_CR: the IEEE binary64 layer
- Claim: `rsqrt32cr.RSQRT32CR_Statement.RSQRT32_CR`
- Claimed in: `THEOREMS.md`, `docs/engineering/RSQRT32CR.md`
- Stop: the statement speaks of the graph, not of IEEE binary64 arithmetic or of a program's text
- Kind: layer
- Covers beyond: Flocq's IEEE binary64 operations, in the graph's order, return a finite value that denotes the
  graph's on every input of RSQRT32_CR (`ieee64.IEEE64_Statement.IEEE64`, its part IEEE_RSQRT32), so that value is the
  nearest number, by an argument that no theorem of this tree states (ARGUED, `docs/engineering/RSQRT32CR.md`); from the
  IEEE operations to a program's text: row B015
- Grade: GATED, ARGUED
- Proof again: later: a statement that joins IEEE64's rsqrt32 part and RSQRT32_CR is not drafted

### B156 RSQRT32_CR: inputs outside the premises
- Claim: `rsqrt32cr.RSQRT32CR_Statement.RSQRT32_CR`
- Claimed in: `THEOREMS.md`, `docs/engineering/RSQRT32CR.md`
- Stop: nothing is stated for 0, negative, infinite and NaN inputs
- Kind: input class
- Covers beyond: as for RSQRT32, nothing is recorded (row B013)
- Grade: NOT_MEASURED
- Proof again: later: no statement of the results outside the premises is drafted

### B157 RSQRT32_CR: trust in a computation
- Claim: `rsqrt32cr.RSQRT32CR_Statement.RSQRT32_CR`
- Claimed in: `THEOREMS.md`, `docs/engineering/RSQRT32CR.md`
- Stop: Coq 8.20.1's kernel and coqchk (row B001); that no point halfway between two binary32 numbers lies too close to
  1/sqrt x is proved by a computation over the 2^23 odd numbers between 2^24 and 2^25, in eight parts, run by
  vm_compute when the proof is compiled and checked again by coqchk
- Kind: trust
- Covers beyond: the folder's gate rechecks every module with coqchk and refuses three plants on the walk: one that
  asks for twice the distance, one part that stops a number early, and a wrong step (MEASURED on 2026-12-25, one console
  kept outside this tree, sha256 8ceb1157705a9acdea288d0e9e0864cfafe163910e5bd75e2a1ed0450ba0fe99); the two least
  distances and the longest run of ones that the page gives are counts in whole numbers (MEASURED outside this tree,
  `docs/engineering/RSQRT32CR.md`), and the proof uses none of them
- Grade: MEASURED
- Proof again: never: a gate run is the proof checked on one machine, measured, not proved (row B003)

### B158 RAISE32: the nearest number only where the value is clear
- Claim: `raise32.RAISE32_Statement.RAISE32`
- Claimed in: `THEOREMS.md`, `README.md`, `docs/GUARANTEES-LEDGER.md`, `docs/engineering/RAISE32.md`
- Stop: that every input of the four ranges is clear is a condition of the statement's last part, RAISE32_CLEAR, not a
  theorem; without it each result is one of the two binary32 numbers beside the true value
- Kind: input class
- Covers beyond: two programs with whole-number arithmetic measured how far the true value lies from the nearest halfway
  point, on every input of the ranges but the smallest ones and x = 1 for ln, where an argument stands in: each is clear
  (MEASURED outside this tree, 2026-12-23, and ARGUED, `docs/engineering/RAISE32.md`, which gives the four closest)
- Grade: MEASURED, ARGUED
- Proof again: later: a theorem for every input needs a walk over the numbers halfway; none is drafted for these four

### B159 RAISE32: inputs outside the ranges
- Claim: `raise32.RAISE32_Statement.RAISE32`
- Claimed in: `THEOREMS.md`, `README.md`, `docs/GUARANTEES-LEDGER.md`, `docs/engineering/RAISE32.md`
- Stop: nothing is stated of the four functions for inputs outside the ranges, infinities or NaN, nor of the sign of a
  zero result; the expressions test no range, and outside it the result can be wrong
- Kind: input class
- Covers beyond: for exp, every binary32 number above the range has its true value past the overflow threshold and every
  one below it under half of the smallest binary32 number, so the nearest answers are an infinity and 0 (GATED,
  `raise32.RAISE32_Statement.RAISE32`, its part RAISE32_ENDS); that `exp32d` gives them is not stated
- Grade: GATED
- Proof again: later: a statement on 32-bit patterns, with a range test, is not drafted

### B160 RAISE32: from the IEEE operations to a program's text
- Claim: `raise32.RAISE32_Statement.RAISE32`
- Claimed in: `THEOREMS.md`, `docs/engineering/RAISE32.md`
- Stop: no statement says that a program's text performs these operations, in this order, on these constants
- Kind: layer
- Covers beyond: no theorem, and no program text of the four functions in this tree; the authors ran texts of them
  through C99 and Rust outside it (NOT_MEASURED here)
- Grade: NOT_MEASURED
- Proof again: later: the printers of row B015

### B161 RAISE32: trust in computations
- Claim: `raise32.RAISE32_Statement.RAISE32`
- Claimed in: `THEOREMS.md`, `docs/engineering/RAISE32.md`
- Stop: Coq 8.20.1's kernel and coqchk (row B001); the lists of constants and the polynomials' errors are proved by
  computations in whole numbers, run by vm_compute when the proof is compiled and checked again by coqchk
- Kind: trust
- Covers beyond: the folder's gate rechecks every module with coqchk and refuses sixteen plants, two of them with one
  number of a list changed (MEASURED on 2026-12-24, one console kept outside this tree, sha256
  74295097edb868d42900cde8837c40f897b380ce6c38cb1c36953ee3e1853d92)
- Grade: MEASURED
- Proof again: never: a gate run is the proof checked on one machine, measured, not proved (row B003)

### B162 The published exp32, log32, sin32 and cos32: faithful, not always the nearest number
- Claim: on their ranges exp32 misses the nearest binary32 number on 1,714 inputs, log32 on 383, sin32 on 144 and cos32
  on 15,688, and on no others
- Claimed in: `kernel/notes/LIMITATIONS.md`, `docs/engineering/RAISE32.md`
- Stop: no statement says it; programs of the authors, which are not in this tree, compared the functions with two
  integer judges on every input of the ranges
- Kind: trust
- Covers beyond: the counts (MEASURED on 2026-12-23; four consoles of that day and the next, kept outside this tree,
  sha256 392754855182d4052be55e85e2722843b95cc014d9306d03f3bbf51d6cf56828,
  f99b78fa0c9ebb6f8007d7787c9069e5e3b87e42d9a5d19e9e1c9c89a4b10db2,
  a395eb6d2846998dd27c9f201616432016d137feeea0d068c0e7b6415205c437 and
  ec8546d0cf4484333959dc783a77eda0a56d1b4cb9e51dda02032991522327b3); that the judges' bounds on
  their own errors are right (ARGUED outside this tree)
- Grade: MEASURED, ARGUED
- Proof again: never: correct rounding is not claimed of these four; the functions of raise32 stand beside them

### B163 SF64: from the printed C text to a compiler and a processor
- Claim: `sf64c.SFX_Statement.SFX_ALL`, `sf64c.SFX_IEEE_Statement.SFX_PRINTED`, `sf64c.SFX_IEEE_Statement.SFX_IEEE`
- Claimed in: `THEOREMS.md`, `README.md`, `docs/GUARANTEES-LEDGER.md`, `docs/engineering/SF64.md`
- Stop: the meaning of C written down in `kernel/coq/sf64c/SFX_C.v`; no statement says that the C standard, a shader
  language, a compiler or a processor gives the text that meaning, nor that the text parses as the program it was
  printed from; the meaning is C's only where int and unsigned int have 32 bits, and for the text under five names
  that its caller defines, as `demo/printed/sfx64.c` does
- Kind: layer
- Covers beyond: the printed text, built with clang on Windows and with GCC and clang in a Linux container, at two
  settings, gave the bits of the computer's own 64-bit arithmetic on 2,000,000 and 200,000 pseudo-random inputs for
  each of ten functions (MEASURED on 2026-12-28 on one host, `demo/printed/check_printed.py`), and so it did with GCC
  and clang on GitHub's x86-64 and arm64 runners at 64ece824 (MEASURED,
  `docs/engineering/MATHKERNEL-LINUX-CI.md`); the reading of `kernel/coq/sf64c/SFX_C.v` against the C standard
  (ARGUED, by its authors)
- Grade: MEASURED, ARGUED
- Proof again: later: a proof against a formal meaning of C made by others is not drafted

### B164 SF64: what the results leave out
- Claim: `sf64.SFW_Statement.SFW_CLZ`, `sf64.SFW_Statement.SFW_RANGE`, `sf64.SFW_Statement.SFW_ADD`,
  `sf64.SFW_Join_Statement.SFW_ADD_32`, `sf64.SFW_Join_Statement.SFW_ADD_64`, `sf64.SFS_Statement.SFS_SUB`,
  `sf64.SFS_Statement.SFS_NEG`, `sf64.SFS_Statement.SFS_ABS`, `sf64.SFS_Statement.SFS_CMP`,
  `sf64.SFS_Statement.SFS_ASK`, `sf64.SFS_Statement.SFS_WIDEN`, `sf64.SFS_Statement.SFS_NARROW`,
  `sf64.SFS_Statement.SFS_64`, `sf64.SFS_Statement.SFS_RANGE`, `sf64.SFM_Statement.SFM_MUL32`,
  `sf64.SFM_Statement.SFM_MUL64`, `sf64.SFM_Statement.SFM_MUL`, `sf64.SFM_Statement.SFM_MUL_64`,
  `sf64.SFM_Statement.SFM_RANGE`, `sf64.SFQ_Statement.SFQ_DIV`, `sf64.SFQ_Statement.SFQ_ROOT`,
  `sf64.SFQ_Statement.SFQ_64`, `sf64.SFQ_Statement.SFQ_RANGE`, `sf64c.SFX_IEEE_Statement.SFX_IEEE`
- Claimed in: `THEOREMS.md`, `README.md`, `docs/GUARANTEES-LEDGER.md`, `docs/engineering/SF64.md`
- Stop: rounding to nearest, ties to even, only; no exception flag; where the arithmetic, the square root or a
  conversion gives no number, the result is one quiet NaN, so a NaN's own bits are lost; which NaN a change of sign or
  an absolute value of a NaN gives is not stated; no fused multiply-add and no conversion to whole numbers
- Kind: input class
- Covers beyond: nothing in this tree
- Grade: NOT_MEASURED
- Proof again: later: other rounding modes and flags are not drafted

### B165 SF64F: the nine functions on whole-number steps
- Claim: `sf64f.SFC_Statement.SFC_CARRY`, `sf64f.SFC_Statement.SFC_TEXT`, `sf64f.SFC_Statement.SFC_ROUND`,
  `sf64f.SFC_Statement.SFC_MATCH`, `sf64f.SFC_Statement.SFC_TMATCH`, `sf64f.SFC_Statement.SFC_NINE`,
  `sf64f.SFC_Statement.SFC_PATH`
- Claimed in: `THEOREMS.md`, `README.md`, `docs/engineering/SF64.md`
- Stop: the functions are the shapes of `ieee64`, `sincos32i`, `floor32` and `ceil32`, run on models of the steps in
  Coq; how close each function is to the true value is what its own statement says; no statement ties the nine to a
  program text
- Kind: model
- Covers beyond: the steps themselves are printed as C (GATED, `sf64c.SFX_IEEE_Statement.SFX_IEEE`); no program of the
  nine on these steps is in this tree
- Grade: GATED
- Proof again: later: a printed text of a whole function is not drafted

### B166 SF64, SF64F, SF64C: trust in Coq and in what the statements name
- Claim: `sf64.SFW_Statement.SFW_CLZ`, `sf64.SFW_Statement.SFW_RANGE`, `sf64.SFW_Statement.SFW_ADD`,
  `sf64.SFW_Join_Statement.SFW_ADD_32`, `sf64.SFW_Join_Statement.SFW_ADD_64`, `sf64.SFS_Statement.SFS_SUB`,
  `sf64.SFS_Statement.SFS_NEG`, `sf64.SFS_Statement.SFS_ABS`, `sf64.SFS_Statement.SFS_CMP`,
  `sf64.SFS_Statement.SFS_ASK`, `sf64.SFS_Statement.SFS_WIDEN`, `sf64.SFS_Statement.SFS_NARROW`,
  `sf64.SFS_Statement.SFS_64`, `sf64.SFS_Statement.SFS_RANGE`, `sf64.SFM_Statement.SFM_MUL32`,
  `sf64.SFM_Statement.SFM_MUL64`, `sf64.SFM_Statement.SFM_MUL`, `sf64.SFM_Statement.SFM_MUL_64`,
  `sf64.SFM_Statement.SFM_RANGE`, `sf64.SFQ_Statement.SFQ_DIV`, `sf64.SFQ_Statement.SFQ_ROOT`,
  `sf64.SFQ_Statement.SFQ_64`, `sf64.SFQ_Statement.SFQ_RANGE`, `sf64f.SFC_Statement.SFC_CARRY`,
  `sf64f.SFC_Statement.SFC_TEXT`, `sf64f.SFC_Statement.SFC_ROUND`, `sf64f.SFC_Statement.SFC_MATCH`,
  `sf64f.SFC_Statement.SFC_TMATCH`, `sf64f.SFC_Statement.SFC_NINE`, `sf64f.SFC_Statement.SFC_PATH`,
  `sf64c.SFX_Statement.SFX_ALL`, `sf64c.SFX_IEEE_Statement.SFX_PRINTED`, `sf64c.SFX_IEEE_Statement.SFX_IEEE`
- Claimed in: `THEOREMS.md`, `docs/engineering/SF64.md`
- Stop: Coq 8.20.1's kernel and coqchk (row B001), the four axioms (row B002), and Flocq's operations as what IEEE 754
  means (row B005); the statements' comments name a header, `sf64.h`, that is not in this tree and that no statement
  is about
- Kind: trust
- Covers beyond: the three folders' gates recheck every module with coqchk and refuse 14, 10 and 14 planted copies
  (MEASURED on 2026-12-28, three consoles kept outside this tree, sha256
  302b283bc5dae79951b853f11a01bde73dcdbb5bc2fd4449b407612db75f8512,
  164f8feb6f052217cf0b66db7ea6ad9c693ecd8ef7ce245c3b5e30f23171e022 and
  69f1fcc3b086a33a7b3f44ea95a3117450720fdafccfff839b1e7993d00def13)
- Grade: MEASURED
- Proof again: never: a gate run is the proof checked on one machine, measured, not proved (row B003)

### B167 MULHI128: from the four printed texts to a compiler, an interpreter and a processor
- Claim: `mulhi128.MULHI128_Statement.MULHI128`
- Claimed in: `THEOREMS.md`, `README.md`, `docs/GUARANTEES-LEDGER.md`, `docs/engineering/MULHI128.md`
- Stop: the meanings of C, Rust, Python and Ørlǫg written down in `kernel/coq/mulhi128/PC_Read_C.v`, `PC_Read_RP.v`
  and `PC_Read_L.v`; no statement says that a language's own document, a compiler, an interpreter or a processor gives
  a text that meaning, nor that the language's grammar reads the text as the tree the statement names; of the Ørlǫg
  text only the procedure is spoken of
- Kind: layer
- Covers beyond: the C, Rust and Python texts, built and run, gave the right eight numbers on 20,202 rows, the low 16
  bits of each input counted (MEASURED on 2026-12-28 on one host, on Windows and in a Linux container,
  `demo/printed/check_printed.py`), and the C and Python texts did so on GitHub's x86-64 and arm64 runners at 64ece824
  (MEASURED, `docs/engineering/MATHKERNEL-LINUX-CI.md`); the reading of the meanings (ARGUED, by their authors)
- Grade: MEASURED, ARGUED
- Proof again: later: a proof against a formal meaning of C made by others is not drafted

### B168 MULHI128: the input class, crql.h, and time
- Claim: `mulhi128.MULHI128_Statement.MULHI128`
- Claimed in: `THEOREMS.md`, `docs/engineering/MULHI128.md`
- Stop: that the results are the high half of the product is stated for inputs below 2^16 each; that the steps are
  those of the C text `crql.h` is a reading, as for `sincos32c`; nothing is stated about the time a text takes or
  about secrets
- Kind: input class
- Covers beyond: on every sixteen 32-bit words each printed text gives what the program gives (GATED,
  `mulhi128.MULHI128_Statement.MULHI128`, its part 4)
- Grade: GATED
- Proof again: later: a proof about the bytes of `crql.h` is not drafted

### B169 MULHI128: trust in Coq, the image and computations
- Claim: `mulhi128.MULHI128_Statement.MULHI128`
- Claimed in: `THEOREMS.md`, `docs/engineering/MULHI128.md`
- Stop: Coq 8.20.1's kernel and coqchk (row B001); that the printers give the files' bytes, and that the program's
  formulas are those of the steps, are computations run by Coq's virtual machine when the proof is compiled and
  checked again by coqchk
- Kind: trust
- Covers beyond: the folder's gate finds no axiom, rechecks every module with coqchk and refuses fifteen planted
  copies (MEASURED on 2026-12-28 with OCaml's stack capped at 8 MB, one console kept outside this tree, sha256
  6a85ce99321ac30fcad2f672d303853a1754e2e40900ccd0e3181d78109a7ca6)
- Grade: MEASURED
- Proof again: never: a gate run is the proof checked on one machine, measured, not proved (row B003)

### B170 SFX_IEEE and MULHI128: two libraries, each pinned from two CI runs of one image
- Claim: `sf64c.SFX_IEEE_Statement.SFX_IEEE`, `mulhi128.MULHI128_Statement.MULHI128`
- Claimed in: `THEOREMS.md`, `docs/engineering/MATHKERNEL-LINUX-CI.md`
- Stop: their closures hold one library each, Coq's Numbers.DecimalString and Vectors.Fin, whose line in
  `kernel/coq/EXPECTED-CI-LIBRARIES.txt` comes from two runs of one commit on one image, not from four image builds
  that agreed, as 309 others do
- Kind: trust
- Covers beyond: the local gate runs rechecked them with coqchk, each clean (MEASURED on 2026-12-28, two consoles kept
  outside this tree, rows B166 and B169), under the local image's hashes, which are others; the lines are the hashes
  that the jobs Gate sf64c and Gate mulhi128 logged, each checked there with coqchk and equal in both runs (MEASURED;
  `sf64c`: runs 52388541321 and 52388547548, saved job logs sha256
  5fd4e13f30f70a73deb26737b2cd4362a8cfab73c94aceb00abcc3b8e3ea6255 and
  89564e13aee7f05e9a8c6e6b7ad2e3814697fca12143aa9aafd6002571f833bc; `mulhi128`: runs 52401997149 and 52402006093,
  saved job logs sha256 7e6db7add1a4068a766e7952bc3341e93cb7dfd908b4549d36775cea6b90044d and
  02fa32155c4ba9af0f58a2ee12f7f7ada683ecfa6f509c53923bce8e2518559c; one image; rulings SV-6 (a) and SV-7 (a));
  `mulhi128` ran there in its form before ruling SV-10 (a), whose closure has the same outside libraries; no second
  image build has logged them (NOT_MEASURED)
- Grade: MEASURED, NOT_MEASURED
- Proof again: never: a library is rechecked and pinned by its hash, not proved

### B171 WALK64: from the formulas to Verðandi's Rust texts, a compiler and a processor
- Claim: `walk64.WALK64_Statement.WALK64`
- Claimed in: `THEOREMS.md`, `README.md`, `docs/GUARANTEES-LEDGER.md`, `docs/engineering/WALK64.md`
- Stop: the formulas of `verdandi/kernel/bearing.rs` and `verdandi/kernel/bearingfast.rs` were copied into the statement
  by hand; no statement says that a Rust text computes them, nor that a compiler or a processor gives an instruction of
  the word language of `kernel/coq/walk64/PC_W64_Contract.v` its meaning there
- Kind: layer
- Covers beyond: the reading of the two texts beside the statement (ARGUED, by its author, `docs/engineering/WALK64.md`)
- Grade: ARGUED
- Proof again: later: a printer from the program to a text, as `mulhi128` has one (row B167), is not drafted

### B172 WALK64: the input class (cameras and divisors), and time
- Claim: `walk64.WALK64_Statement.WALK64`
- Claimed in: `THEOREMS.md`, `docs/GUARANTEES-LEDGER.md`, `docs/engineering/WALK64.md`
- Stop: the parts about the camera hold for a picture of 1920 by 1080, an eye at one height inside a level of at most 48
  by 48 cells, and headings and depths as the fast text checks them; the step on words holds for positive divisors up
  to 2^63; the widths are stated for the numbers of the walker's set-up and steps, not for the others of the fast text;
  nothing is stated about the ray that finds a wall, about the column in its tile, about colours or about time
- Kind: input class
- Covers beyond: the walker over the whole numbers holds for every step and every positive divisor (GATED,
  `walk64.WALK64_Statement.WALK64`, its part WALK_EXACT)
- Grade: GATED
- Proof again: later: another picture size or level needs its own bounds; none is drafted

### B173 WALK64: trust in Coq and the image
- Claim: `walk64.WALK64_Statement.WALK64`, implied by its proof on no axiom
- Claimed in: `THEOREMS.md`, `docs/engineering/WALK64.md`
- Stop: Coq 8.20.1's kernel and coqchk (row B001), and the image the gate ran in (row B003)
- Kind: trust
- Covers beyond: the folder's gate finds no axiom, rechecks every module with coqchk and refuses fifteen planted copies
  (MEASURED on 2026-12-30, one console kept outside this tree, sha256
  5e9f1c00025ecc637445dca25e97da329b999c69921dbd7eeea7239a48a32050)
- Grade: MEASURED
- Proof again: never: a gate run is the proof checked on one machine, measured, not proved (row B003)

### B174 SIGHTLINE, ONEWALL: from the definitions to a program
- Claim: `sightline.SIGHTLINE_Statement.SIGHTLINE`, `onewall.ONEWALL_Statement.ONEWALL`
- Claimed in: `THEOREMS.md`, `README.md`, `docs/GUARANTEES-LEDGER.md`, `docs/engineering/SIGHTLINE.md`
- Stop: both statements are about definitions in Coq on whole numbers without a limit; none is about a program in C,
  Rust or Python, about the width of its numbers, or about the time it takes; `sees` tries every line through two
  corners and is not a fast program
- Kind: layer
- Covers beyond: programs of the authors that use these rules were compared with them outside this tree (NOT_MEASURED
  here)
- Grade: NOT_MEASURED
- Proof again: later: a text tied to these definitions is not drafted

### B175 SIGHTLINE, ONEWALL: the input class (boxes in the plane)
- Claim: `sightline.SIGHTLINE_Statement.SIGHTLINE`, `onewall.ONEWALL_Statement.ONEWALL`
- Claimed in: `THEOREMS.md`, `docs/GUARANTEES-LEDGER.md`, `docs/engineering/SIGHTLINE.md`
- Stop: boxes and walls lie in the plane, their sides parallel to the axes and on whole numbers (in `onewall`, middles
  and half widths may be halves); walls that end at a height are not covered; where `onewall` gives neither answer,
  nothing is said
- Kind: input class
- Covers beyond: where one wall gets neither answer, and for any list of walls, `sees` decides whether a free line is
  left between boxes with whole-number sides (GATED, `sightline.SIGHTLINE_Statement.SIGHTLINE`)
- Grade: GATED
- Proof again: later: walls with a height are not drafted

### B176 SIGHTLINE, ONEWALL: trust in Coq, two axioms and the image
- Claim: `sightline.SIGHTLINE_Statement.SIGHTLINE`, `onewall.ONEWALL_Statement.ONEWALL`
- Claimed in: `THEOREMS.md`, `docs/engineering/SIGHTLINE.md`
- Stop: Coq 8.20.1's kernel and coqchk (row B001), the image (row B003), and the consistency of
  `ClassicalDedekindReals.sig_forall_dec` and functional extensionality, two of the four axioms of row B002
- Kind: trust
- Covers beyond: Print Assumptions lists exactly these two in both gates (MEASURED, against
  `kernel/coq/gate/expected-pa-reals2.txt`), which recheck every module with coqchk and refuse fourteen planted copies
  each (MEASURED, two consoles kept outside this tree: that of `sightline` on 2026-12-30, sha256
  0f068cdac0257d221ddca0d7aaa816400ba1897a2738d31a81179d747bbc2630, and that of `onewall` on 2026-12-29, sha256
  1eeaf6cd98e66f21b984af647c154dbb30d232c4453b1f0dfdd8416940aedac9)
- Grade: MEASURED
- Proof again: never: a gate run is the proof checked on one machine, measured, not proved (row B003)

### B177 EVERY32: exp, ln, sine and cosine are nearest only where the value is clear
- Claim: `every32.EVERY32_Statement.EVERY32`
- Claimed in: `THEOREMS.md`, `README.md`, `docs/GUARANTEES-LEDGER.md`, `docs/engineering/EVERY32.md`
- Stop: that the true value of every input is clear of a halfway point is a condition of one part of the statement, not
  a theorem; without it each of the four results is one of the two binary32 numbers beside the true value; `sin32c` and
  `cos32c` answer an input outside their ranges with the NaN
- Kind: input class
- Covers beyond: the four closest inputs were measured outside this tree, for the smallest inputs an argument stands in
  (MEASURED and ARGUED, `docs/engineering/RAISE32.md`; row B158)
- Grade: MEASURED, ARGUED
- Proof again: later: a theorem for every input needs a walk over the numbers halfway; none is drafted for these four

### B178 EVERY32, SIDE32: from whole-number steps in Coq to a program
- Claim: `every32.EVERY32_Statement.EVERY32`, `side32.SIDE32_Statement.SIDE32`
- Claimed in: `THEOREMS.md`, `docs/engineering/EVERY32.md`, `docs/engineering/SIDE32.md`
- Stop: the statements are about definitions in Coq on 32-bit whole numbers; no statement says that a text in C, HLSL or
  another language performs these steps, and no such text of these functions is in this tree
- Kind: layer
- Covers beyond: nothing in this tree
- Grade: NOT_MEASURED
- Proof again: later: a printer such as that of `sf64c` (row B015)

### B179 DOT32: from the model to the C text dot32.h
- Claim: `every32.DOT32_Statement.DOT32`
- Claimed in: `THEOREMS.md`, `README.md`, `docs/engineering/EVERY32.md`, `kernel/coq/every32/NOTE-dot32-2026-12-30.md`
- Stop: `DOT_Model.v` was written by hand after the C text `dot32.h`; no theorem ties the two, and nothing is stated
  about a compiler, a shader, a machine, or threads that add to shared words
- Kind: layer
- Covers beyond: the model's author read the two side by side (ARGUED, `docs/engineering/EVERY32.md`); the folder's gate
  holds `kernel/coq/every32/dot32.h` to the sha256 that the model names (MEASURED, `kernel/coq/every32/gate.json`)
- Grade: MEASURED, ARGUED
- Proof again: later: a text that Coq prints from the model, or a meaning of C as in `sf64c`

### B180 DOT32: how many terms, and infinities
- Claim: `every32.DOT32_Statement.DOT32`
- Claimed in: `THEOREMS.md`, `docs/engineering/EVERY32.md`
- Stop: nothing is stated about the result of more than 65,535 terms, all parts of a split sum counted together, and the
  C text cannot see that count and can then give a wrong answer without a sign of it; an infinity among the inputs
  gives the NaN, where IEEE 754 can give an infinity
- Kind: input class
- Covers beyond: nothing in this tree
- Grade: NOT_MEASURED
- Proof again: later: a sum of more terms needs a carry in between; none is drafted

### B181 SIDE32: the side is open where the true value is not apart from the answer
- Claim: `side32.SIDE32_Statement.SIDE32`
- Claimed in: `THEOREMS.md`, `README.md`, `docs/GUARANTEES-LEDGER.md`, `docs/engineering/SIDE32.md`
- Stop: for exp, ln, sine and cosine the second word is proved right only where the answer is a plain one or the true
  value is farther from it than a stated part of its size; that this is so at every input is not a theorem; the three
  roots have no such condition
- Kind: input class
- Covers beyond: every binary32 input of the four functions was measured outside this tree on one computer: each is
  apart, by a factor of at least 2.3, or its answer is a plain one (MEASURED, `docs/engineering/SIDE32.md`)
- Grade: MEASURED
- Proof again: later: a theorem for every input needs a walk over the numbers near an answer; none is drafted

### B182 CRQF_FAST: from the Coq copy to the C text crqf.c
- Claim: `sincos32c_fast.CRQF_Fast_Statement.CRQF_FAST`
- Claimed in: `THEOREMS.md`, `README.md`, `docs/engineering/SINCOS32C-FAST.md`
- Stop: `crqfc` is a copy in Coq, made by hand, of the C function `crqf_sincos`; no theorem ties the two; the function
  for many inputs, `crqf_sincos_batch`, is not in the copy; nothing is stated about a compiler or a machine
- Kind: layer
- Covers beyond: a program made from the copy by a script gave the tier and the results of the compiled C text on
  1,145,056 patterns, and the C text gave crq's results at all 2^32 inputs, with two compilers (MEASURED outside this
  tree, `docs/engineering/SINCOS32C-FAST.md`); the gate holds the C text and its table to the sha256 that the statement
  names (MEASURED, `kernel/coq/sincos32c_fast/print_fast.py`)
- Grade: MEASURED
- Proof again: later: a text that Coq prints from the copy, or a meaning of C as in `sf64c`

### B183 CRQF_FAST: the same bits, not the nearest number
- Claim: `sincos32c_fast.CRQF_Fast_Statement.CRQF_FAST`
- Claimed in: `THEOREMS.md`, `README.md`, `docs/engineering/SINCOS32C-FAST.md`
- Stop: the statement says that the faster text gives the two results of crq; it does not say that these are the
  binary32 numbers nearest to sin(2 pi x) and cos(2 pi x)
- Kind: model
- Covers beyond: the statement `sincos32c.SINCOS32_CR_Statement.SINCOS32_CR_OF_CLEAR` says it of crq, given the check
  CRQ_CLEAR, which the long gate proves (GATED, and row B119); that the two together give it for the faster text is one
  step of reasoning, which no theorem of this tree states (ARGUED, `docs/engineering/SINCOS32C-FAST.md`)
- Grade: GATED, ARGUED
- Proof again: later: a statement that joins the two in the long gate is not drafted

### B184 EVERY32: what IEEE 754 asks for the special inputs
- Claim: `every32.EVERY32_Statement.EVERY32`
- Claimed in: `docs/engineering/EVERY32.md`
- Stop: the statement fixes one answer for each zero, infinity, NaN and input past a range; that those for zeros,
  infinities, NaNs and numbers below zero are the answers of IEEE 754-2019 is not proved, no clause of the standard is
  written down in Coq for them, and its text was not read; past the range of `sin32c` or `cos32c` the answer is the NaN,
  which is not what IEEE 754 gives
- Kind: model
- Covers beyond: the page names a public reference that gives the same for six of the functions (ARGUED,
  `docs/engineering/EVERY32.md`); for `floor32` and `ceil32` the
  standard's clauses are transcribed in the folder `rti32` (row B071)
- Grade: ARGUED
- Proof again: never: what a standard asks is no theorem

### B185 EVERY32, DOT32, SIDE32, CRQF_FAST: trust in Coq, in computations and in the image
- Claim: `every32.EVERY32_Statement.EVERY32`, `every32.DOT32_Statement.DOT32`, `side32.SIDE32_Statement.SIDE32`,
  `sincos32c_fast.CRQF_Fast_Statement.CRQF_FAST`
- Claimed in: `THEOREMS.md`, `docs/engineering/EVERY32.md`, `docs/engineering/SIDE32.md`,
  `docs/engineering/SINCOS32C-FAST.md`
- Stop: Coq 8.20.1's kernel and coqchk (row B001), the four axioms (row B002) and the image (row B003); tables and lists
  are proved by computations in whole numbers, run by vm_compute when a proof is compiled and checked again by coqchk
- Kind: trust
- Covers beyond: the gates recheck every module with coqchk and refuse 15, 14 and 11 planted copies (MEASURED, three
  consoles kept outside this tree: that of `every32`, sha256
  df1f9a1dd3de1ee576db14b6ff443812d1be105c0571c94d7fb699d9adfd2a25, that of `side32`, sha256
  c90228ec0f7130e4b7c58592a93767bf4c75bcf8eb02a05d3b3224465f2c9208, and that of `sincos32c_fast`, sha256
  1b377f29f89ccb45713818cff63cf00b6145676ea754965f6b02460f4624a638)
- Grade: MEASURED
- Proof again: never: a gate run is the proof checked on one machine, measured, not proved (row B003)

### B186 EVERY32 and DOT32: three libraries, each pinned from two CI runs of one commit
- Claim: `every32.EVERY32_Statement.EVERY32`, `every32.DOT32_Statement.DOT32`
- Claimed in: `THEOREMS.md`, `docs/engineering/MATHKERNEL-LINUX-CI.md`
- Stop: the closure of `every32` holds three libraries of Coq, Lists.ListDec, Logic.FinFun and Sorting.Permutation,
  whose lines in `kernel/coq/EXPECTED-CI-LIBRARIES.txt` come from two runs of one commit on one image, not from four
  image builds that agreed, as 309 others do
- Kind: trust
- Covers beyond: the local gate run rechecked the three with coqchk, each clean (MEASURED, the console of `every32`
  that row B185 names, sha256 df1f9a1dd3de1ee576db14b6ff443812d1be105c0571c94d7fb699d9adfd2a25), under the local
  image's hashes, which are others; the lines are the hashes that the job Gate every32 logged, each checked there with
  coqchk and equal in both runs (MEASURED, runs 52852670877 and 52852681743 of commit 633e6a7c, saved job logs sha256
  10efff3a2743641924ccd87457281c8370e06ed9ded78368cd89bd82175a33dc and
  1251bfe0cb1f44c32cc599fcba823ea76e4d1f1b1ccf118e9c90e297e093f13b; ruling SV-28 (a)); at 68dcad8a, the
  commit that added the lines, both runs logged the same hashes again (MEASURED,
  `docs/engineering/MATHKERNEL-LINUX-CI.md`)
- Grade: MEASURED
- Proof again: never: a library is rechecked and pinned by its hash, not proved

### B187 XMUL64: from the formulas to Ørlǫg's four texts, a compiler and a processor
- Claim: `xmul64.XMUL64_Statement.XMUL64`
- Claimed in: `THEOREMS.md`, `README.md`, `docs/GUARANTEES-LEDGER.md`, `docs/engineering/XMUL64.md`
- Stop: the formulas of `orlog/src/orlog/numeric_ref.py`, `orlog/src/orlog/rt_py.py`, `orlog/rt_c/orlog_rt.h` and
  `orlog/rt_rs/orlog_rt.rs` were copied into the statement by hand; no statement says that a text computes them, that
  the Rust text's product fits in its 128 bits, or that a compiler or a processor gives an instruction of the word
  language of `kernel/coq/walk64/PC_W64_Contract.v` its meaning there
- Kind: layer
- Covers beyond: the reading of the four texts beside the statement by its author and by two more agents of the same
  model family (ARGUED, `docs/engineering/XMUL64.md`); 244 million pairs with Ørlǫg's own C text, about 4 million with
  its Rust text and 334,000 with its Python texts, none of them wrong (MEASURED outside this tree on one host, the same
  page)
- Grade: MEASURED, ARGUED
- Proof again: later: a text that Coq prints from the program, as `mulhi128` has one (row B167), is not drafted

### B188 XMUL64: one operation, and the refusal without its name
- Claim: `xmul64.XMUL64_Statement.XMUL64`
- Claimed in: `THEOREMS.md`, `docs/GUARANTEES-LEDGER.md`, `docs/engineering/XMUL64.md`
- Stop: the statement is about the product of two Fix numbers only, not their sum, quotient or root, nor a conversion;
  it says when a product is refused, not under which name, nor which clause of an Ørlǫg program is named with it;
  nothing is stated about time
- Kind: input class
- Covers beyond: Ørlǫg's own stored cases test the other operations in C and in Rust (DECLARED, `orlog/README.md`);
  nothing in this tree is proved of them
- Grade: DECLARED
- Proof again: later: the whole-number product and the rounding of a Fix use the same pieces; none is drafted

### B189 XMUL64: trust in Coq and the image
- Claim: `xmul64.XMUL64_Statement.XMUL64`, implied by its proof on no axiom
- Claimed in: `THEOREMS.md`, `docs/engineering/XMUL64.md`
- Stop: Coq 8.20.1's kernel and coqchk (row B001), and the image the gate ran in (row B003)
- Kind: trust
- Covers beyond: the folder's gate finds no axiom, rechecks every module with coqchk and refuses 22 planted copies
  (MEASURED on 2026-12-31, one console kept outside this tree, sha256
  e5a67b10cfcfa3e15c841da7d913c0a08abf47b0265c0d9e93683bbff4d47493)
- Grade: MEASURED
- Proof again: never: a gate run is the proof checked on one machine, measured, not proved (row B003)

### B190 BASIC32: from the steps to a text, a compiler and a processor
- Claim: `basic32.BASIC32_Statement.BASIC32`
- Claimed in: `THEOREMS.md`, `README.md`, `docs/GUARANTEES-LEDGER.md`, `docs/engineering/BASIC32.md`
- Stop: the statement is about whole-number steps written in Coq, those of `kernel/coq/sf64` and `kernel/coq/sf64f` at
  32 bits; no statement of this folder names a C, HLSL, Rust or Python text that takes them, and none says that a
  processor's own operation gives these 32 bits
- Kind: layer
- Covers beyond: none in this tree
- Grade: NOT_MEASURED
- Proof again: later: a printed text for the comparison and one for plus are drafted outside this tree, not proved

### B191 BASIC32: what is said of the rest, and the readings
- Claim: `basic32.BASIC32_Statement.BASIC32`
- Claimed in: `THEOREMS.md`, `README.md`, `docs/engineering/BASIC32.md`
- Stop: `BA_PAIR` says that a finite binary32 number exists which is the rest of an operation, not that only one pattern
  will do, and not how it is computed; it says so where the numbers that go in and the answer are finite, which leaves
  out a divisor that is zero or infinite and the root of a number below zero; and for times, divide and the root only
  where the product, the first number or the number under the root is zero or at least 2^-102 in size; that the
  operations are those of IEEE 754, and that 7FC00000 is a NaN that the standard allows here, is a reading
- Kind: input class
- Covers beyond: that the border is high enough is proved; that it cannot be lower is worked out in whole numbers, not
  in Coq (`docs/engineering/BASIC32.md`): for the root it cannot be lower, because the last number below 2^-102 leaves a
  rest that is no binary32 number; for times and divide a border of 2^-103 would be too low
- Grade: MEASURED, ARGUED
- Proof again: later: the rest computed by a few steps on 64 bits, with no border, is stated outside this tree, not
  proved

### B192 BASIC32: trust in Coq and the image
- Claim: `basic32.BASIC32_Statement.BASIC32`, implied by its proof on four axioms
- Claimed in: `THEOREMS.md`, `docs/engineering/BASIC32.md`
- Stop: Coq 8.20.1's kernel and coqchk (row B001), the four axioms (row B002) and the image the gate ran in (row B003)
- Kind: trust
- Covers beyond: the folder's gate rechecks every module with coqchk and refuses 42 planted copies (MEASURED on
  2026-12-31, one console kept outside this tree, sha256
  fa3aa82fc439640b8d2e7388003d78139380977fa9f2f9123ca29069283d0eb2)
- Grade: MEASURED
- Proof again: never: a gate run is the proof checked on one machine, measured, not proved (row B003)
