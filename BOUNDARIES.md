<!-- SPDX-License-Identifier: AGPL-3.0-only -->
# Boundaries: where each proof stops, what covers beyond it, and where proof picks up again

This is the tree's boundary map, kept under the owner's ruling BM-2 (a) of 2026-11-21 (adopted by their
representation). It was written by the assistant on 2026-11-22 with the Push A batch. [THEOREMS.md](THEOREMS.md) says
what is proved; [kernel/notes/LIMITATIONS.md](kernel/notes/LIMITATIONS.md) says what is not; this file says, for each
claim of a result, where its proof stops, what covers the part beyond, and whether proof picks up again.

**What it covers.** Every statement of THEOREMS.md's proved table; the turns law, which THEOREMS.md names and does not
prove (its statement is withheld from this tree); the guarantee tables of `docs/paper/SYSTEM-GUARANTEES.md` (G1 to G6)
and `docs/GUARANTEES-LEDGER.md`; and the sentences of Skuldd's own documents that state a proved or measured result
(`README.md`, `AGENTS.md`, `PROVENANCE.md`, `CHANGES-AFTER-IMPORT.md`, `kernel/notes/LIMITATIONS.md`,
`kernel/notes/FCLINK-TRUSTED-2026-11-22.md`, `kernel/notes/CORRECTIONS-2026-11-16.md`, the paper, the ledger,
`docs/engineering/GPU-BIT-EXACTNESS.md`, `docs/engineering/DXSQRT32.md`, `docs/engineering/SQRT32CR.md`,
`docs/engineering/SINCOS32C.md`, `docs/engineering/HYPOT32C.md`, `kernel/longgate/sincos32c/README.md`,
`kernel/coq/sincos32c/NOTE-crql-2026-12-07.md`,
`docs/engineering/MATHKERNEL-LINUX-CI.md`, `kernel/runtime/README.md`, `kernel/records/INDEX.md`,
`demo/dxsqrt32/` (its comments and hash lists), `demo/dxsincos32c/` (its comments),
`demo/nearest/` (its page and its program's text),
`kernel/records/dxsqrt32/TOOLCHAIN.txt`'s header, `kernel/records/bits32/TRANSCRIPTION.md`,
`kernel/hardening/plants/PLANT-LABELS.md`, `kernel/hardening/big106/BIG106-NOTE-2026-11-17.md`, and the comments of
`.github/workflows/`). One row stands for one
stop of one claim, or of a group of claims that share it. As THEOREMS.md says, the imported documents of `orlog/` and
`verdandi/` and the comments inside frozen files keep their own words: their claims have no rows here, except where
Skuldd's own documents cite them. Sentences graded ARGUED or DESIGNED that claim no result (the paper's section 6)
have no rows.

**How a row reads.** Each row has seven fields:

- Claim: what is claimed. Statements are named in backticks as in the proved table. A Claim that starts with PENDING
  names a statement proved and gated outside this tree, not yet part of it; one that starts with STATED names a
  statement its authors have written and this tree does not prove (the turns law, whose statement is withheld from
  this tree).
- Claimed in: the files that make the claim.
- Stop: where the proof stops.
- Kind: one of input class (inputs it does not cover), model (what its model abstracts), layer (a layer it does not
  reach) and trust (what it rests on).
- Covers beyond: what covers the part beyond the stop, with its file: a path of this tree, or the sha256 of a record
  kept outside it.
- Grade: GATED (a gated theorem of the proved table, named in Covers beyond), MEASURED, ARGUED or DECLARED (evidence,
  its file named), or NOT_MEASURED; several are written ", " apart.
- Proof again: the stage at which proof picks up again (now: a gated theorem of this tree already covers it; Push A;
  Push B; Push B or later; later: a stage not yet set), or never, with why.

`tools/ci/check_boundaries.py` refuses the tree when a statement of the proved table has no row, a row lacks a field,
a grade is outside the list above, a Kind or a stage is not one of those listed, graded evidence names no file, a path
named is not in this tree, or a PENDING or STATED row names a statement the proved table holds. It does not judge that
a row is true, nor that every sentence of the documents listed above that states a result has its row: for those
sentences, coverage is the authors' reading. A row changes only in a push that carries the evidence for the change.

## 1. Stops that every statement of the proved table shares

### B001 Coq's kernel and checker
- Claim: each statement file of the proved table is implied by its proof (G1)
- Claimed in: `THEOREMS.md`, `README.md`, `docs/paper/SYSTEM-GUARANTEES.md`, `docs/GUARANTEES-LEDGER.md`
- Stop: Coq 8.20.1's kernel accepting each proof term, and coqchk 8.20.1, which shares the kernel's code, rechecking it
- Kind: trust
- Covers beyond: each gate rechecks the compiled files with coqchk (MEASURED: the gate consoles, for example
  `verdandi/mathkernel/F32/f32/gate4-run1-console.txt`), which re-checks the virtual machine's conversions by the
  kernel's own conversion, without the virtual machine, by the authors' statement (DECLARED,
  `kernel/hardening/features/feature_row3.py` and `kernel/coq/fclink/Link.v`; no record of this tree measures it,
  `kernel/notes/FCLINK-TRUSTED-2026-11-22.md` section 3.4); the source rows refuse the constructs behind most entries of
  Coq's list of critical bugs (MEASURED, `kernel/hardening/features/PREDICTIONS-row3-2026-11-17.md`); the reading of
  that list, entry by entry, by agents of the authors' family (ARGUED, reported in `docs/paper/SYSTEM-GUARANTEES.md`
  section 5.5); 15 entries reachable only through library code stay open, and so do three guard-checker bugs published
  on 2026-10-26 (CVE-2026-72703, -72704 and -72705, as their advisories report), whose triggers need a recursive
  definition, which no Coq source file of the tier outside its plants holds (MEASURED, a text search of 2026-12-07,
  `docs/paper/SYSTEM-GUARANTEES.md` section 5.5)
- Grade: MEASURED, ARGUED, DECLARED
- Proof again: never: a checker cannot prove its own soundness inside the project; a second, later Coq release
  (proposed under ruling A6, not run) or an independent checker would narrow this, not close it

### B002 The four axioms
- Claim: each closing theorem of the flocq4 tier rests on exactly four axioms of Coq's standard library; those of
  the noaxiom tier rest on none (rows B124, B128, B130, B132 and B135)
- Claimed in: `THEOREMS.md`, `README.md`, `docs/paper/SYSTEM-GUARANTEES.md`
- Stop: the consistency of `ClassicalDedekindReals.sig_not_dec`, `sig_forall_dec`, functional extensionality and
  `classic`
- Kind: trust
- Covers beyond: Print Assumptions lists exactly these four in every gate run of the `flocq4` tier (MEASURED, against
  `kernel/coq/gate/expected-pa-flocq4.txt`); their consistency is a known result outside the project (ARGUED)
- Grade: MEASURED, ARGUED
- Proof again: never: the statements are about Coq's classical real numbers, which rest on these axioms

### B003 The builds of Coq and Flocq, the image, and the hosts that ran the gates
- Claim: the gate verdicts of the proved table (every row held on one host; the first thirteen also held on
  GitHub-hosted runners on 2026-11-18, in run 44211905832, and on 2026-12-05 the gate of sqrt32cr printed
  HELD 50 of 50 on GitHub-hosted runners, in runs 47557916976 and 47557933976, its job refused at the gate-log
  row for the two libraries of row B118; this row does not read the other gates' jobs of those two runs)
- Claimed in: `THEOREMS.md`, `README.md`, `docs/GUARANTEES-LEDGER.md`, `docs/engineering/MATHKERNEL-LINUX-CI.md`
- Stop: Coq 8.20.1 and Flocq 4.2.1 as built in the pinned container image, and on GitHub's runners as built from opam
- Kind: trust
- Covers beyond: each gate rechecks with coqchk every outside library of its folder's closure, each named by the sha256
  of its file (MEASURED, the gate consoles: 295 for `f32`, `verdandi/mathkernel/F32/f32/gate4-run1-console.txt`, 303 for
  `p32`, `p32r`, `exp32` and `exp32r` in their consoles there, up to 312 for `fclink`, row B078, and for `dxsqrt32` 304,
  whose console `THEOREMS.md` names by its sha256 and whose local runs' image, Coq version and libraries
  `kernel/records/dxsqrt32/TOOLCHAIN.txt` records, a record no gate checks yet (ruling NP-13 (b)); for `sqrt32cr` 305,
  whose console `THEOREMS.md` names by its sha256; in CI each library's sha256 must equal its line of
  `kernel/coq/EXPECTED-CI-LIBRARIES.txt`, which lists 316, the 5 of `bits32` and `fclink` from one CI run (row B078)
  and the 2 of `sqrt32cr` from two CI runs of one image (row B118); a second build chain held the gates of the first
  thirteen folders on 2026-11-18, run 44211905832 (MEASURED, `docs/engineering/MATHKERNEL-LINUX-CI.md`); on
  2026-12-05, in runs 47557916976 and 47557933976, the gate of `sqrt32cr` printed `SQRT32CR GATE4 HELD: 50 of 50`
  on GitHub-hosted runners and its job was refused at the gate-log row for the two libraries of row B118
  (MEASURED, their job logs, which row B118 names; the note of 2026-12-05 in that document); no second Coq
  release has run any gate (NOT_MEASURED)
- Grade: MEASURED, NOT_MEASURED
- Proof again: never: a build of a prover is checked by running it, not proved; a second Coq release would narrow it

### B004 That a statement says what its owner meant
- Claim: the statements are the right ones (G1's and G6's question); the twenty-one statements are approved as stated:
  proved, and read by the owner, who confirms that each says what they meant and is as designed (2026-11-30); and
  dxsqrt32's, sqrt32cr's, sincos32c's four, sincos32j's, hypot32c's and the noaxiom tier's seven are candidates:
  proved, and not yet read by the owner as approved
- Claimed in: `THEOREMS.md`, `README.md`, `docs/paper/SYSTEM-GUARANTEES.md`, `docs/GUARANTEES-LEDGER.md`,
  `kernel/notes/LIMITATIONS.md`
- Stop: whether a statement's text says what its owner meant
- Kind: trust
- Covers beyond: one model outside the authors' family read the first thirteen statement files on 2026-11-17, as the
  owner reports (DECLARED, `docs/GUARANTEES-LEDGER.md`, section Outside reading); no reader outside the family has read
  the eight added later, dxsqrt32's, sqrt32cr's, sincos32c's, sincos32j's, hypot32c's or the noaxiom tier's seven,
  and no human outside the authors has read any (NOT_MEASURED)
- Grade: DECLARED, NOT_MEASURED
- Proof again: never: whether a text means what its owner meant is a reading, not a theorem; the owner's adoption and
  outside reviews narrow it

### B005 The definitions a statement is about
- Claim: every statement of the proved table, read as a statement about binary32, binary64 and the real functions
- Claimed in: `THEOREMS.md`
- Stop: that Flocq's FLT formats and roundings are binary32's and binary64's numbers and roundings, and that the
  standard library's sin, cos, exp, ln, sqrt and PI are the real functions
- Kind: trust
- Covers beyond: the definitions are read, not proved; each statement file names them in its header (ARGUED, for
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
- Covers beyond: the sweeps compare compiled programs' outputs with references, one host and one compiler per program
  (MEASURED, `verdandi/mathkernel/F32/CLAIMS.md`, `docs/paper/SYSTEM-GUARANTEES.md` section 5.3); the floating-point
  guard's prototype (MEASURED, `kernel/runtime/README.md`); no other machine for the programs (NOT_MEASURED)
- Grade: MEASURED, NOT_MEASURED
- Proof again: never: a compiler and a processor are measured, not proved, inside the project; a verified compiler
  route would move the compiler, never the processor

## 2. The statements of the proved table

### B010 F32_REL: the model of binary32
- Claim: `f32.F32_Statement.F32_REL`
- Claimed in: `THEOREMS.md`, `README.md`
- Stop: Flocq's FLT(-149, 24) without an upper exponent bound: no overflow, one zero
- Kind: model
- Covers beyond: FAITHFUL_FINITE makes a faithful rounding of a value in binary32's finite range a finite binary32
  number (`p32r.P32R_Statement.P32R`)
- Grade: GATED
- Proof again: now: `p32r.P32R_Statement.P32R` is gated in this tree

### B011 The five older functions: the model without overflow
- Claim: `p32.P32_Statement.T32`, `SQRT32`, `RSQRT32`, `HYPOT32`, `exp32.EXP32_Statement.EXP32`
- Claimed in: `THEOREMS.md`, `README.md`, `docs/GUARANTEES-LEDGER.md`
- Stop: graphs over Flocq's FLT model of binary64, in which nothing overflows: "format32" holds of 2^128 and beyond,
  so a faithful result need not be a finite binary32 number (the sign of a zero and NaN: rows B013 and B014)
- Kind: model
- Covers beyond: the results are finite binary32 numbers on the stated domains, and the limits are sharp
  (`p32r.P32R_Statement.P32R`, `exp32r.RANGE_Statement.EXP32_RANGE`, `exp32r.RANGE_Statement.EXP32_SHARP`)
- Grade: GATED
- Proof again: now: those statements are gated in this tree

### B012 The five older functions: the IEEE binary64 layer
- Claim: `p32.P32_Statement.T32`, `SQRT32`, `RSQRT32`, `HYPOT32`, `exp32.EXP32_Statement.EXP32`,
  `p32r.P32R_Statement.P32R`, `exp32r.RANGE_Statement.EXP32_RANGE`
- Claimed in: `THEOREMS.md`, `docs/GUARANTEES-LEDGER.md`
- Stop: the statements speak of the graphs, not of IEEE binary64 arithmetic
- Kind: layer
- Covers beyond: Flocq's IEEE binary64 operations, in each graph's order, return a finite value that denotes the
  graph's (`ieee64.IEEE64_Statement.IEEE64`), and that value is a finite binary32 number and a faithful rounding of
  the exact result (`compose.COMPOSE_Statement.COMPOSE`)
- Grade: GATED
- Proof again: now: both are gated in this tree

### B013 The five older functions: inputs outside the premises
- Claim: `p32.P32_Statement.T32`, `SQRT32`, `RSQRT32`, `HYPOT32`, `exp32.EXP32_Statement.EXP32`,
  `p32r.P32R_Statement.P32R`, `exp32r.RANGE_Statement.EXP32_RANGE`, `ieee64.IEEE64_Statement.IEEE64`,
  `compose.COMPOSE_Statement.COMPOSE`
- Claimed in: `THEOREMS.md`, `kernel/notes/LIMITATIONS.md`
- Stop: nothing is stated outside each premise: negative inputs of sqrt32, inputs of rsqrt32 at or below 0, hypot32
  with an exact result above FMAX32, narrow at or above OVF32, infinite and NaN inputs
- Kind: input class
- Covers beyond: the exhaustive sweeps skip every input whose exponent field is all ones
  (`kernel/notes/LIMITATIONS.md`); what the programs return outside the premises is not recorded in this tree
- Grade: NOT_MEASURED
- Proof again: later: no statement of the results outside the premises is drafted

### B014 The five older functions: the sign of a zero, NaN payloads and flags
- Claim: `ieee64.IEEE64_Statement.IEEE64`, `compose.COMPOSE_Statement.COMPOSE`
- Claimed in: `THEOREMS.md`, `docs/GUARANTEES-LEDGER.md`, `kernel/notes/LIMITATIONS.md`
- Stop: Flocq's BinarySingleNaN gives one real number to +0 and -0, has one NaN and no exception flags; which zero a
  result is, is not stated
- Kind: model
- Covers beyond: nothing in this tree; the omission of the sign of a zero is the owner's decision E (a) of
  2026-11-15, written in `kernel/coq/compose/COMPOSE_Statement.v`
- Grade: NOT_MEASURED
- Proof again: later: a sign-of-zero statement needs the owner's separate word (decision E (a)); flags never, since
  Flocq's operations carry none

### B015 The five older functions: from the IEEE operations to a program's text
- Claim: `ieee64.IEEE64_Statement.IEEE64`, `compose.COMPOSE_Statement.COMPOSE`; the C sweep programs and corpus laws
  under verdandi/mathkernel/F32/orl (the ledger, section 2)
- Claimed in: `docs/GUARANTEES-LEDGER.md`, `docs/paper/SYSTEM-GUARANTEES.md`, `AGENTS.md` (the sweeps of narrow,
  sqrt32, rsqrt32 and exp32)
- Stop: no statement says a program's text performs these operations, in this order, on these constants
- Kind: layer
- Covers beyond: generated programs compared with the graphs, and compiled programs swept against references, each
  with its own scope (hypot32 sampled only) (MEASURED, `verdandi/mathkernel/F32/CLAIMS.md`, sections 5 to 7)
- Grade: MEASURED
- Proof again: later: the printers that would print each language's program from the proved shapes (G3) are designed,
  not built

### B016 The values in between and the value a selection does not return
- Claim: `ieee64.IEEE64_Statement.IEEE64`, `compose.COMPOSE_Statement.COMPOSE`
- Claimed in: `docs/GUARANTEES-LEDGER.md`
- Stop: only the returned value is said to be finite; the intermediate operations and an unreturned branch are not
- Kind: layer
- Covers beyond: nothing in this tree for the five older functions (`docs/GUARANTEES-LEDGER.md`, section 1: "NOT
  stated")
- Grade: NOT_MEASURED
- Proof again: later: a successor statement is proposed in the ledger, none drafted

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
- Covers beyond: nothing in this tree
- Grade: NOT_MEASURED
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
- Stop: that Flocq's Bplus, Bminus, Bmult, Bdiv and Bsqrt at mode_NE, Babs, Bopp, Bleb, Bltb, Bcompare, Bsign and
  B754_zero are IEEE 754's operations, comparison, sign bit and signed zero
- Kind: trust
- Covers beyond: compiled programs that perform these operations agree with independent references on the inputs
  swept (MEASURED, `verdandi/mathkernel/F32/CLAIMS.md`, `docs/paper/SYSTEM-GUARANTEES.md` section 5.3, and the
  floor and ceiling sweep, console sha256 cbf77adde05a3a791ec11a3ccbe0f874feef662f642ec997faa7d80a20eea025); the
  standard's text has not been read against them (NOT_MEASURED)
- Grade: MEASURED, NOT_MEASURED
- Proof again: never: that a formalisation is a standard is a reading of the standard's text; a reading against a
  licensed copy narrows it

### B021 The store of a result to binary32
- Claim: `compose.COMPOSE_Statement.COMPOSE`
- Claimed in: `THEOREMS.md`
- Stop: COMPOSE says the real number of the result is a binary32 number, not that a conversion to the binary32 format
  returns it
- Kind: layer
- Covers beyond: a conversion of a representable value returns it, by IEEE 754's rule (ARGUED,
  `kernel/coq/compose/COMPOSE_Statement.v`)
- Grade: ARGUED
- Proof again: never: the conversion is done by a compiler and a processor (row B006)

### B030 sin32, cos32 and log32: their domains
- Claim: `sin32.SIN32_Statement.SIN32_ALL`, `cos32.COS32_Statement.COS32_ALL`, `log32.LOG32_Statement.LOG32_ALL`
- Claimed in: `THEOREMS.md`, `kernel/notes/LIMITATIONS.md`
- Stop: SIN32 covers |x| <= SMAX and COS32 |x| <= CMAX, in radians, with no reduction of the argument; LOG32 covers
  0 < x < 2^128
- Kind: input class
- Covers beyond: no measurement of these functions exists (`kernel/notes/LIMITATIONS.md`); sine and cosine in turns
  are a different function, with their own rows
- Grade: NOT_MEASURED
- Proof again: later: no wider statement is drafted

### B031 sin32, cos32 and log32: no IEEE layer, program or sweep
- Claim: `sin32.SIN32_Statement.SIN32_ALL`, `cos32.COS32_Statement.COS32_ALL`, `log32.LOG32_Statement.LOG32_ALL`
- Claimed in: `THEOREMS.md`, `kernel/notes/LIMITATIONS.md`, `docs/GUARANTEES-LEDGER.md`
- Stop: proved about Coq graphs only: no IEEE-level statement, native program, exhaustive sweep or backend
- Kind: layer
- Covers beyond: nothing (`kernel/notes/LIMITATIONS.md`, `docs/GUARANTEES-LEDGER.md` section 1)
- Grade: NOT_MEASURED
- Proof again: later: IEEE correspondences for the three are proposed in the ledger, none drafted

### B032 sin32, cos32 and log32: the model
- Claim: `sin32.SIN32_Statement.SIN32_ALL`, `cos32.COS32_Statement.COS32_ALL`, `log32.LOG32_Statement.LOG32_ALL`
- Claimed in: `THEOREMS.md`, `kernel/notes/LIMITATIONS.md`
- Stop: no overflow, one zero, no NaN or infinity; no operation of the graphs is said not to overflow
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
  (`sincos32i.SINCOS32_IEEE_Statement.SINCOS32_IEEE`); the sign of each exact zero and NaN for every non-finite input
  (`sincos32z.SINCOS32_IEEE_Zero_Statement.SINCOS32_IEEE_ZERO`)
- Grade: GATED
- Proof again: now: both are gated in this tree

### B041 The turns kernel: zero results away from the exact points
- Claim: `sincos32.SINCOS32_Statement.SINCOS32_ALL`, `sincos32n.SINCOS32_NONZERO_Statement.SINCOS32_NONZERO`
- Claimed in: `THEOREMS.md`, `docs/GUARANTEES-LEDGER.md`, `docs/paper/SYSTEM-GUARANTEES.md`
- Stop: SINCOS32_ALL allows a zero result below 2^-149; SINCOS32_NONZERO excludes it for the graphs only, not at the
  IEEE level
- Kind: layer
- Covers beyond: the graphs' results are not zero where the function is not
  (`sincos32n.SINCOS32_NONZERO_Statement.SINCOS32_NONZERO`); at the IEEE level it follows with Z_SIN_VALUE and
  Z_COS_VALUE (ARGUED,
  `kernel/coq/sincos32n/SINCOS32_NONZERO_Statement.v`); the exhaustive run found zero results exactly where the
  functions are zero (MEASURED, `docs/paper/SYSTEM-GUARANTEES.md` section 5.3)
- Grade: GATED, ARGUED, MEASURED
- Proof again: Push B or later: the law's zero clauses state it on 32-bit patterns (row B050)

### B042 The turns kernel at the IEEE level: zeros and non-finite inputs
- Claim: `sincos32i.SINCOS32_IEEE_Statement.SINCOS32_IEEE`
- Claimed in: `THEOREMS.md`, `kernel/notes/CORRECTIONS-2026-11-16.md` (its item 12, the values in between on sampled
  inputs)
- Stop: nothing about the sign of a zero result, an infinite or NaN input, the values in between or the value a
  selection does not return
- Kind: model
- Covers beyond: the sign of a zero where the function is exactly zero, and NaN for every non-finite input
  (`sincos32z.SINCOS32_IEEE_Zero_Statement.SINCOS32_IEEE_ZERO`); every intermediate value finite and moderate on all
  finite inputs (MEASURED, `docs/paper/SYSTEM-GUARANTEES.md` section 5.3)
- Grade: GATED, MEASURED
- Proof again: now: SINCOS32_IEEE_ZERO for the zeros and non-finite inputs; Push B or later for the intermediate
  values, a clause of the law (row B050)

### B043 The turns kernel at the IEEE level: which NaN, and flags
- Claim: `sincos32z.SINCOS32_IEEE_Zero_Statement.SINCOS32_IEEE_ZERO`
- Claimed in: `THEOREMS.md`, `docs/GUARANTEES-LEDGER.md`
- Stop: Flocq's BinarySingleNaN has one NaN and no flags: which NaN, and any flag, are not stated
- Kind: model
- Covers beyond: every infinite and NaN input gave the pattern 0x7FC00000 in the exhaustive run (MEASURED,
  `docs/paper/SYSTEM-GUARANTEES.md` section 5.3)
- Grade: MEASURED
- Proof again: Push B or later: the law states the pattern 0x7FC00000 (row B050); flags never inside this tier, since
  Flocq's operations carry none

### B044 The turns kernel's IEEE statements: inputs that are not binary32 numbers
- Claim: `sincos32i.SINCOS32_IEEE_Statement.SINCOS32_IEEE`,
  `sincos32z.SINCOS32_IEEE_Zero_Statement.SINCOS32_IEEE_ZERO`
- Claimed in: `THEOREMS.md`
- Stop: a finite binary64 input that is not a binary32 number
- Kind: input class
- Covers beyond: no binary32 datum is such an input (ARGUED, `kernel/coq/sincos32i/SINCOS32_IEEE_Statement.v`)
- Grade: ARGUED
- Proof again: never: a binary32 caller cannot pass one

### B045 The turns kernel: faithful, not correctly rounded
- Claim: 762 sine and 14,556 cosine results of 4,278,190,080 are faithful but not the nearest
- Claimed in: `kernel/notes/LIMITATIONS.md`, `docs/paper/SYSTEM-GUARANTEES.md`
- Stop: the counts come from a C transcription of the law run beside GNU MPFR, not from the proved shapes, and MPFR
  is trusted
- Kind: trust
- Covers beyond: the exhaustive run with ten predictions written before it (MEASURED,
  `docs/paper/SYSTEM-GUARANTEES.md` section 5.3)
- Grade: MEASURED
- Proof again: never: correct rounding is not claimed; a correctly rounded variant would be a new function, which needs
  the owner's word

### B050 The turns law on 32-bit patterns: stated, not proven in this tree
- Claim: STATED `sincos32law.SINCOS32_LAW_Statement.SINCOS32_LAW`
- Claimed in: `THEOREMS.md`, `README.md`, `kernel/notes/LIMITATIONS.md`, `docs/paper/SYSTEM-GUARANTEES.md` (G2),
  `docs/GUARANTEES-LEDGER.md`
- Stop: this tree holds the law's name and no proof of it; the statement is withheld until an independent reviewer
  has written a blind formalisation of the same convention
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
- Covers beyond: nothing measured (`kernel/notes/LIMITATIONS.md`)
- Grade: NOT_MEASURED
- Proof again: never: Flocq's operations carry no flags, so not inside this tier unless a model with flags is adopted

### B053 The turns law: one NaN pattern
- Claim: STATED `sincos32law.SINCOS32_LAW_Statement.SINCOS32_LAW`
- Claimed in: `kernel/notes/LIMITATIONS.md`, `docs/paper/SYSTEM-GUARANTEES.md`
- Stop: NaN payloads and signs are not kept: every infinite or NaN input gives 0x7FC00000, by the owner's ruling
- Kind: model
- Covers beyond: the convention is declared in `kernel/notes/LIMITATIONS.md` and the paper (DECLARED); the programs
  of floor32 and ceil32, as measured through C's (double) and (float) conversions on one x86-64 host, keep a NaN's
  payload (row B061; another path NOT_MEASURED, row B075), so a value's NaN depends on the function it went through
- Grade: DECLARED
- Proof again: never: a payload is not kept by design

### B060 floor32 and ceil32: inputs that are not binary32 numbers
- Claim: `floor32.FLOOR32_Statement.FLOOR32`, `ceil32.CEIL32_Statement.CEIL32`, `rti32.RTI32_Statement.RTI32`,
  `order32.ORDER32_Statement.ORDER32`, `bits32.BITS32_Statement.BITS32`
- Claimed in: `THEOREMS.md`, `kernel/notes/LIMITATIONS.md`
- Stop: a finite binary64 input that is not a binary32 number: the branch for magnitudes of 2^23 or more returns it
  unchanged, and it need not be a whole number
- Kind: input class
- Covers beyond: no binary32 datum is such an input (ARGUED, `kernel/notes/LIMITATIONS.md`)
- Grade: ARGUED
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
  SPEC32 on every pattern, NaN patterns included, and the programs' result bits on every pattern that is not a NaN
  (GATED, `bits32.BITS32_Statement.BITS32`); the integer-bit caller `kernel/records/ib32/ib32_caller.c` gave
  SPEC32's bits on every pattern, NaN patterns included, on one host (MEASURED, row B075); any other caller that
  converts binary32 on integer bits has not been measured (NOT_MEASURED, row B075)
- Grade: MEASURED, GATED, NOT_MEASURED
- Proof again: never: the programs' model has one NaN, so which NaN a program returns stays measured (row B075);
  BITS32 (row B074) is the proof for every other pattern's bits

### B062 floor32 and ceil32: exception flags
- Claim: `floor32.FLOOR32_Statement.FLOOR32`, `ceil32.CEIL32_Statement.CEIL32`, `rti32.RTI32_Statement.RTI32`,
  `order32.ORDER32_Statement.ORDER32`, `bits32.BITS32_Statement.BITS32`, `fclink.FCLINK_Statement.FCLINK`
- Claimed in: `kernel/notes/LIMITATIONS.md`, `docs/GUARANTEES-LEDGER.md`
- Stop: no flags are stated; x + 1.5 * 2^52 may be inexact where IEEE's round-to-integral raises nothing
- Kind: model
- Covers beyond: nothing measured (`kernel/notes/LIMITATIONS.md`)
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
  runs, `kernel/records/floor32/p1-sweep-run1-console.txt` and `kernel/records/floor32/p1-sweep-run2-console.txt`,
  sha256 a7eb1695ce042700ade2d0395c5e8d98085fb265c5d7ea08ebc321bba5a33a9a and
  cbf77adde05a3a791ec11a3ccbe0f874feef662f642ec997faa7d80a20eea025; the program `kernel/records/floor32/sweep_fc.c`,
  sha256 c0b4b71092f841621eefd9ae65677afb5ec198785772bce2a22de67efaafdc92); RTI32 proves that the computation meets IEEE
  754's round-to-integral clauses as transcribed and that Bnearbyint is exactly those clauses (GATED,
  `rti32.RTI32_Statement.RTI32`). Not evidence (dated note of 2026-11-22): the
  "what" text of the plant ieee-other-mode in `kernel/coq/floor32/gate.json` and `kernel/coq/ceil32/gate.json`,
  frozen and unchanged, reads more into its refusal than it shows; the refusal shows only that FloorIEEE.v
  (CeilIEEE.v) does not compile with the planted statement, nothing about Bnearbyint or IEEE 754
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
  `kernel/records/floor32/p1-sweep-run2-console.txt`, sha256
  cbf77adde05a3a791ec11a3ccbe0f874feef662f642ec997faa7d80a20eea025; the transcription ARGUED); FCLINK proves
  that Coq's printer gives the C text the sweep program `kernel/coq/fclink/sweep_fc2.c` holds (GATED,
  `fclink.FCLINK_Statement.FCLINK`; the quote, row B067), and that program's exhaustive sweep held on one host
  (MEASURED, `kernel/records/fclink/sweep-real-r1.txt`, sha256
  804868367781649c199df4e8c2e982b696dfe5e17c30c91ca920a77b9f74340a); BITS32 models
  the widening and the result bits (GATED, `bits32.BITS32_Statement.BITS32`); the sweep job of
  `tools/ci/check_sweep.py` has run on GitHub's hosted runners and succeeded on both of its legs (ubuntu-24.04 and
  ubuntu-24.04-arm) for main f9eb0ab4 and for the head of pull request #19, 16fd2b50 (MEASURED, a read of those
  commits' check runs on 2026-12-16 and 2026-12-17 (UTC))
- Grade: MEASURED, ARGUED, GATED
- Proof again: now: FCLINK (rows B076 and B067) carries the proof to the printed C text of both shapes, and BITS32
  (row B074) to the widening and the result bits in its model; what the C text means (row B077), the processor's
  conversions (row B069) and the compiler and the processor (row B006) stay outside it

### B065 floor32 and ceil32: the floating-point state
- Claim: `floor32.FLOOR32_Statement.FLOOR32`, `ceil32.CEIL32_Statement.CEIL32`, `rti32.RTI32_Statement.RTI32`,
  `order32.ORDER32_Statement.ORDER32`, `bits32.BITS32_Statement.BITS32`, `fclink.FCLINK_Statement.FCLINK`
- Claimed in: `THEOREMS.md`, `kernel/notes/LIMITATIONS.md`
- Stop: denormals-are-zero (DAZ) off is a precondition of any program of them: the statements assume IEEE operations
- Kind: trust
- Covers beyond: on all 2^32 inputs in seven MXCSR states only DAZ changed the results, on 8,388,607 subnormal inputs
  per function (MEASURED by a research agent; report sha256
  28bf224de7759350f751ef7a1047ec50241ae793a56b05416fff2beb8365dc1c); in the all-bits record sweep of ruling A4 (a),
  the build run with DAZ set changed the results on 8,388,607 finite patterns of each function, and the record's
  environment row refused that state (MEASURED, one run on one host,
  `kernel/records/bits32/bits32-sweep-run1-console.txt`, sha256
  eb7edf274117264bcebd07533287a657080143bd092fa7ccddc134c915dd81c1); the guard `kernel/runtime/mk_fpenv.c` reports
  DAZ, and no library calls it (MEASURED, `kernel/runtime/README.md`)
- Grade: MEASURED
- Proof again: never: a run-time state is checked at entry, not proved

### B066 The gates of sincos32n, exp32a, floor32 and ceil32
- Claim: `sincos32n.SINCOS32_NONZERO_Statement.SINCOS32_NONZERO`, `exp32a.EXP32_ADJ_Statement.EXP32_ADJ`,
  `floor32.FLOOR32_Statement.FLOOR32`, `ceil32.CEIL32_Statement.CEIL32`: their gates held with --recheck
- Claimed in: `THEOREMS.md`, `README.md`, `docs/GUARANTEES-LEDGER.md`, `kernel/records/INDEX.md`
- Stop: one host, on a copy of `kernel/coq`; their consoles hold details of that host and are not in this tree;
  the harness has not run on them
- Kind: trust
- Covers beyond: CI runs them with
  `--recheck` on every push and pull request (on main at cc98e14c all 31 gate jobs held; MEASURED, run 49961931942,
  `docs/engineering/MATHKERNEL-LINUX-CI.md`);
  the four consoles, each named by its sha256 in `THEOREMS.md` (MEASURED); each folder's earlier gate
  runs on the same host, red ones named as red, by name and sha256 in `kernel/records/INDEX.md` (MEASURED)
- Grade: MEASURED
- Proof again: never: a gate run is the proof checked on one machine, measured, not proved (row B003); the branch run
  of ruling S280-9 (b) adds GitHub's runners before the final head, which narrows it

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
- Stop: nothing is stated for negative inputs, where Coq's square root is 0 and a machine's is NaN, or for infinite
  and NaN inputs
- Kind: input class
- Covers beyond: as for SQRT32 (row B013), what the programs return outside the premises is not recorded in this
  tree
- Grade: NOT_MEASURED
- Proof again: later: no statement of the results outside the premises is drafted

### B118 SQRT32_CR: two libraries pinned from two CI runs of one image
- Claim: `sqrt32cr.SQRT32CR_Statement.SQRT32_CR`
- Claimed in: `THEOREMS.md`, `docs/engineering/MATHKERNEL-LINUX-CI.md`
- Stop: its closure holds two libraries that `kernel/coq/EXPECTED-CI-LIBRARIES.txt` did not list before this row,
  Flocq's Core.FTZ and Prop.Double_rounding, whose lines there come from the Gate sqrt32cr jobs of two runs of one
  commit on one image, not from four image builds that agreed as 309 others did
- Kind: trust
- Covers beyond: the local anchored gate run rechecked them with coqchk, each clean (MEASURED,
  `kernel/records/sqrt32cr/gate1-console.txt`), under the local image's hashes, which differ from CI's for every one
  of the closure's 305 libraries; their lines in `kernel/coq/EXPECTED-CI-LIBRARIES.txt` are the hashes the Gate
  sqrt32cr jobs of GD-2's branch run 47557916976 and its pull request's run 47557933976 logged, each checked in that
  run with coqchk, exit 0 clean, equal in the two runs, whose image was the same (MEASURED, job logs 145792574708 and
  145792594647, saved copies sha256 fee51f47f111c023f5eb36124f9a07c93b357214b3ebe2e5c33ca1c4820a7986 and
  30aac2469f993cb3f17c1b1df1dd28f8a4d42c04b3e0d8b3da6ba19ffc88d522; ruling LS-3 (a)); no second image build has
  logged them (NOT_MEASURED)
- Grade: MEASURED, NOT_MEASURED
- Proof again: never: a library is rechecked and pinned by its hash, not proved

### B119 SINCOS32_CR_OF_CLEAR: the finite check CRQ_CLEAR, outside every folder gate
- Claim: `sincos32c.SINCOS32_CR_Statement.SINCOS32_CR_OF_CLEAR`
- Claimed in: `THEOREMS.md`, `docs/engineering/SINCOS32C.md`, `kernel/longgate/sincos32c/README.md`
- Stop: the statement is an implication: SINCOS32_CR holds if the finite check CRQ_CLEAR of
  `kernel/coq/sincos32c/CRQ_Clear.v` holds; no folder gate checks CRQ_CLEAR, and no CI run on a push or a pull
  request: only the long gate does, started by hand
- Kind: trust
- Covers beyond: the long gate of `kernel/longgate/sincos32c/` (ruling CR-L4 (a)) regenerates the 161 slice files,
  compares them with `kernel/longgate/sincos32c/SLICES-SHA256.txt` and compiles them with the 19 sources in the
  pinned image; its run lg2-long-1 of 2026-11-29 held 14 of 14 on one host, the assembly's Print Assumptions naming
  the tier's four axioms and nothing else (MEASURED, console sha256
  08075a9408e4616f2c8efdf2fb03b2a2f6b67a53bfbe8c84d253302ba6dd6f0e); the tree it compiled equals, in all 185 files,
  the tree that `kernel/longgate/sincos32c/make_tree.py` builds from this tree, with the same 180 logical names
  (MEASURED, 2026-12-07, by sha256, console sha256 9a3a27b0118de6babc69406f072089f036a96f5053321e1b64b7561fe3bf4a42,
  not in this tree); the hosted long gate, `.github/workflows/longgate-sincos32c.yml` (rulings HT-1 (a), HL-1 (a)
  and HL-2 (a)), started by hand on main, compiled the same check on GitHub's hosted runners in CI's image: its run
  49503315928 on main dabd37fa of 2026-12-15 compiled the 19 sources and the 160 slices in 20 parts and the
  assembly in a fresh tree, its Print Assumptions naming the same four axioms, and held "LONG GATE SPLIT HELD: 13 of
  13 rows" over the 21 consoles and "TOOLCHAIN HELD: 9 of 9 rows" (MEASURED,
  `kernel/records/sincos32c/hosted-1/verdict.txt`, with the assembly's console and toolchain record beside it; the
  20 parts' consoles are not in this tree); the 185 files of that assembly's tree that are not compiled slices equal
  by sha256 those `kernel/longgate/sincos32c/make_tree.py` builds from this tree (MEASURED, 2026-12-15, console
  sha256 23073c917f05f809393a28edaa8f1066c700499f0313131a1ead1f33689dc3f8, not in this tree); each slice's check is
  closed by Coq's virtual machine (row B120), and coqchk's strict check of the slices has run on one host only, not
  on a hosted runner or in CI's image (NOT_MEASURED)
- Grade: MEASURED, NOT_MEASURED
- Proof again: later: the hosted long gate runs only when started by hand on main; no CI run on a push or a pull
  request gates the slices

### B120 CRQ_CLEAR: the virtual machine
- Claim: `sincos32c.SINCOS32_CR_Statement.SINCOS32_CR_OF_CLEAR`
- Claimed in: `THEOREMS.md`, `kernel/longgate/sincos32c/README.md`
- Stop: each slice's check is closed by `vm_compute`, so the long gate's compilation trusts Coq's virtual machine as
  well as its kernel (row B001)
- Kind: trust
- Covers beyond: the long gate's canary shows a check closed by the virtual machine accepted when it says true and
  refused when it says false (MEASURED, console sha256
  08075a9408e4616f2c8efdf2fb03b2a2f6b67a53bfbe8c84d253302ba6dd6f0e); coqchk, which re-checks the virtual machine's
  conversions without it by the authors' statement (row B001), over every slice and every other file of the long
  gate (rulings LG-1 (c), LG-3 (a) and SC-2 (a)): held on one host in the strict series a1-strict-1 of
  2026-12-07 to 2026-12-09 UTC, 180 modules each exiting 0 with no timeout, its files tied to the long gate's tree (1089
  files) (MEASURED, "STRICT-SERIES PASS 5 of 5", `kernel/records/sincos32c/a1-strict-1-VERDICT.txt`, sha256
  9a1db93d3c2f1030fce06a9b61962fe25ff68fa2ca287febf6d7c033f9950717)
- Grade: MEASURED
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
  crq's pair (GATED, `sincos32c.CRQ_NoWrap_Statement.CRQ_NOWRAP` and `sincos32c.CRQL_Limb_Statement.CRQL_LIMB`);
  that crqc follows crq.h and crqlc follows crql.h line by line is read, not proved (ARGUED, the headers of
  `kernel/coq/sincos32c/CRQ_NoWrap_Statement.v` and `kernel/coq/sincos32c/CRQL_Limb_Statement.v`); CRQL_LIMB names
  crql.h's second version, and the third, in this tree, gives the same preprocessed tokens alone and in each of the 12
  translation units of the authors' runs that were compared (MEASURED, 12 of 12, console sha256
  79fd5f99239d24c58fcbf99e8a920c7bd1ee14698986401945bce0234176b9a4)
- Grade: GATED, ARGUED, MEASURED
- Proof again: later: a statement about the C text itself, under a semantics of C in Coq, is not drafted

### B122 CRQL_LIMB: compilers, a shader compiler and devices
- Claim: `sincos32c.CRQL_Limb_Statement.CRQL_LIMB`
- Claimed in: `docs/engineering/SINCOS32C.md`, `kernel/coq/sincos32c/NOTE-crql-2026-12-07.md`
- Stop: no statement says that a compiler, a shader compiler, a driver or a device computes what crql.h's text says
  (row B006)
- Kind: trust
- Covers beyond: on one host, builds of crql.h's second version were compared with crq.h's table at all 2^32 inputs:
  clang as C, 0 results differing and 512 of 512 chunk hashes equal (MEASURED, console sha256
  0328b49d79c4badfc9a7dda8a98561ecf011a480b108023c45162e416a2169af), and DXC as HLSL on one hardware adapter and on
  the software rasterizer, equal at every input (MEASURED, console sha256
  967c04d98e390d1210dc03aba8c98248630a3fa413399af1d21db834fc0e4b07); on the third version, the C run again (clang
  22.1.8), PASS 17 of 17 (MEASURED, console sha256 d1ede28bee6b7098e37525daf010a69130c18f64ebe489da3fd8740f849c86b4),
  two more builds, MSVC 19.44 and clang-cl (the same clang release through its MSVC-compatible driver), 512 of 512
  chunks each (MEASURED, console sha256 e7e054ffa3a342e8048d08372c4358593c2ea6c108e2229d2ddfd737e5680ded), the
  device gate's shader blobs, each equal to the device run's (MEASURED, console sha256
  fadbacb3d6bf9f34fe7895755c3f78da406291aa90e6a5be5ca6794e0f6b7a69), and the device run itself, DXC as HLSL on the
  hardware adapter and on the software rasterizer, equal at every input, PASS 15 of 15 (MEASURED, console sha256
  8a36234c4facce6a70e234d70028049a2e691a6a58613ff088353ce6626d35b7); the third version's runs read the constants
  file dbbc355ff815240f52f79468e92191fbf1df270115346cbd41b18d59557fae53, which differs from this tree's
  `crql_consts.inc` only by one comment line wrapped in two (`kernel/coq/sincos32c/NOTE-crql-2026-12-07.md`);
  crq.h's table, the reference, was written and checked by
  the authors alone; no other host, adapter, driver or compiler release (NOT_MEASURED)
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
  and the NaNs are read in value32's own words (CRQ_ZERO and CRQ_NONFINITE); that Flocq's decoding is IEEE 754's is
  row B005's trust; the joined statement reads crq's results as Flocq's binary32 floats and states their values,
  a zero result's sign and the NaN in Flocq's words, if CRQ_CLEAR holds (GATED,
  `sincos32j.SINCOS32_CR_Joined_Statement.SINCOS32_CR_JOINED_OF_CLEAR`)
- Grade: GATED
- Proof again: now: the joined statement of `kernel/coq/sincos32j/` covers it (rows B138 to B140)

## 3. RTI32, ORDER32, BITS32 and FCLINK: what each adds to FLOOR32 and CEIL32, and where it stops

Each landed in this tree with Push A's batch on 2026-11-22: its statement frozen by the owner's own sha256 under
ruling R1 before its proof (the folder's `FROZEN.txt`), and its gate held with `--recheck` under the owner's anchor,
one run on one host (`THEOREMS.md` names the consoles). Each says more about the programs of FLOOR32 and CEIL32, so
proof picks up again at some of their stops (rows B061, B063 and B064 say where); the rows below say where each of the
four stops in its turn. They share rows B001 to B006, B020 and B060 to B065 with FLOOR32 and CEIL32.

### B067 FCLINK: the quoted lines of the sweep program
- Claim: `fclink.FCLINK_Statement.FCLINK`
- Claimed in: `THEOREMS.md`, `README.md`, `docs/GUARANTEES-LEDGER.md`, `docs/paper/SYSTEM-GUARANTEES.md`,
  `kernel/notes/FCLINK-TRUSTED-2026-11-22.md`
- Stop: FC_TEXT equates the printed text with the two strings of KernelText.v; that those strings are the two lines
  between the markers of sweep_fc2.c lies outside Coq: no Coq term refers to a file
- Kind: layer
- Covers beyond: the gate runs `kernel/coq/fclink/gen_kernel_text.py` again and compares its output with
  `kernel/coq/fclink/KernelText.v` byte for byte (MEASURED, gate console sha256
  3ef62dbc315449497dd8b6d54037b28645e6af1af815b665489ab1eef1b9371e), and both freeze lists record the sweep program
  (MEASURED, `kernel/coq/fclink/FROZEN.txt` and `kernel/coq/fclink/FROZEN4.txt`); that the generator quotes each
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
- Covers beyond: the exhaustive sweeps widen every binary32 input and store every result on one host, and compare the
  stored results bit for bit with references wherever no result is a NaN, and a NaN result as NaN-ness only
  (MEASURED, `kernel/records/floor32/p1-sweep-run2-console.txt` and
  `kernel/records/fclink/sweep-real-r1.txt`, sha256
  cbf77adde05a3a791ec11a3ccbe0f874feef662f642ec997faa7d80a20eea025 and
  804868367781649c199df4e8c2e982b696dfe5e17c30c91ca920a77b9f74340a); the all-bits record sweep widens every pattern
  with C's (double) conversion and stores with (float), and compares all 32 bits of every result, NaN patterns
  included, with SPEC32 as transcribed (MEASURED, one run on one host,
  `kernel/records/bits32/bits32-sweep-run1-console.txt`; rows B075 and B103); denormals-are-zero changes the widening
  of subnormal inputs (row B065)
- Grade: MEASURED
- Proof again: never: a processor's conversions are measured, not proved, inside the project

### B070 RTI32: its gate, on one host
- Claim: `rti32.RTI32_Statement.RTI32`: floor32 and ceil32 meet IEEE 754's round-to-integral clauses toward minus and
  plus infinity as transcribed, and Flocq's Bnearbyint is exactly those clauses
- Claimed in: `THEOREMS.md`, `README.md`, `docs/GUARANTEES-LEDGER.md`, `kernel/notes/LIMITATIONS.md`,
  `kernel/records/INDEX.md`
- Stop: its gate ran on one host only, three times (a rehearsal and a recheck under the value the authors computed,
  then the run under the owner's anchor, the same value), each on a copy of `kernel/coq`; its consoles hold details of
  that host and are not in this tree; the harness has not run on it
- Kind: trust
- Covers beyond: CI runs it with
  `--recheck` on every push and pull request (on main at cc98e14c all 31 gate jobs held; MEASURED, run 49961931942,
  `docs/engineering/MATHKERNEL-LINUX-CI.md`);
  the gate held 296 of 296 under the owner's anchor, its Print Assumptions exactly the four axioms
  (MEASURED, console sha256 162a298f2e3dcf13d38d95f8fae9ec2c1100ba0fc8a65b5a18697f8997cd130c); a rehearsal and a
  recheck from a fresh copy by a second agent of the same family held 296 of 296 on the same host under the same
  value as the authors computed it (MEASURED, console sha256
  ea218096cf03a20b65a6368922331a7a9d65f3ef4e0bf57e41ad41fdc16aba3a and
  634c3b80ff52709663afe1650d8dbf2e559c6e07dec8a5e23ea03785d75043c6, listed in `kernel/records/INDEX.md`)
- Grade: MEASURED
- Proof again: never: a gate run is the proof checked on one machine, measured, not proved (row B003); the branch run
  of ruling S280-9 (b) adds GitHub's runners before the final head, which narrows it

### B071 RTI32 and ORDER32: the transcribed clauses
- Claim: `rti32.RTI32_Statement.RTI32`, `order32.ORDER32_Statement.ORDER32`
- Claimed in: `THEOREMS.md`, `docs/GUARANTEES-LEDGER.md`, `kernel/notes/LIMITATIONS.md`
- Stop: RTI32's clauses transcribe a paraphrase of IEEE 754-2008 that this project's research read from a copy that
  was not licensed, and no one has set them beside the standard's text (2008 or 2019); ORDER32's fc_total_nn reads
  clauses a) to c) of the 2008 text's 5.10 on values that are not NaN, and takes Flocq's Bleb, Bcompare, Bopp and
  Bsign to be IEEE 754's compareQuietLessEqual, comparison relation, negate and sign bit
- Kind: trust
- Covers beyond: each statement names these readings in its header (DECLARED, `kernel/coq/rti32/RTI32_Statement.v`
  and `kernel/coq/order32/ORDER32_Statement.v`, WHAT IT TRUSTS); RTI_BN proves that the clauses as transcribed allow
  exactly one result for each operand, Flocq's (GATED, `rti32.RTI32_Statement.RTI32`); no one has set the lines
  beside a licensed text (NOT_MEASURED)
- Grade: DECLARED, GATED, NOT_MEASURED
- Proof again: never: a transcription of prose is read, not proved; a reading against a licensed IEEE 754-2019
  (ruling A5 (c)) narrows it

### B072 ORDER32: its gate, on one host
- Claim: `order32.ORDER32_Statement.ORDER32`: how floor32's and ceil32's results are ordered on binary32 inputs and
  how the two functions relate
- Claimed in: `THEOREMS.md`, `README.md`, `docs/GUARANTEES-LEDGER.md`, `kernel/notes/LIMITATIONS.md`,
  `kernel/records/INDEX.md`
- Stop: its gate ran on one host only, three times (a rehearsal and a recheck under the value the authors computed,
  then the run under the owner's anchor, the same value), each on a copy of `kernel/coq`; its consoles hold details of
  that host and are not in this tree; the harness has not run on it
- Kind: trust
- Covers beyond: CI runs it with
  `--recheck` on every push and pull request (on main at cc98e14c all 31 gate jobs held; MEASURED, run 49961931942,
  `docs/engineering/MATHKERNEL-LINUX-CI.md`);
  the gate held 296 of 296 under the owner's anchor, its Print Assumptions exactly the four axioms
  (MEASURED, console sha256 0188ae9d2ec58f187ec4e16c8f563fc55be338532b2a33d65fdc47caa436fc51); a rehearsal and a
  recheck from a fresh copy by a second agent of the same family held 296 of 296 on the same host under the same
  value as the authors computed it (MEASURED, console sha256
  6b336d0b000661be33ea428d921629683b39cac431bb2d519c4829379396fd77 and
  8339986d4c80d7a8a369ce17b04d46ea0c77183a8c779124d707bac5c8d35971, listed in `kernel/records/INDEX.md`)
- Grade: MEASURED
- Proof again: never: a gate run is the proof checked on one machine, measured, not proved (row B003); the branch run
  of ruling S280-9 (b) adds GitHub's runners before the final head, which narrows it

### B073 ORDER32: totalOrder where a NaN is compared
- Claim: `order32.ORDER32_Statement.ORDER32`
- Claimed in: `THEOREMS.md`, `docs/GUARANTEES-LEDGER.md`, `kernel/notes/LIMITATIONS.md`
- Stop: nothing a NaN carries; on bit patterns IEEE 754's totalOrder fails floor32(x) <= x on every positive
  signalling NaN and x <= ceil32(x) on every negative one, since the result comes back quieted
- Kind: model
- Covers beyond: measured on all 2^32 patterns by a research agent (MEASURED, report sha256
  20b0c9e787a58f831009dad4aa51dad58aae1904d87aae26f556a58e92beecdc)
- Grade: MEASURED
- Proof again: later: a statement total32 with the signalling-NaN exception written in (ruling S280-7 (a)), in Push A
  only if proved and reviewed by its restatement, otherwise a later push; ORDER32 itself stays in a model with one NaN

### B074 BITS32: its gate, on one host
- Claim: `bits32.BITS32_Statement.BITS32`: an integer specification of floor32 and ceil32 over all 2^32 binary32
  patterns, and the programs' result bits equal to it on every pattern that is not a NaN
- Claimed in: `THEOREMS.md`, `README.md`, `docs/GUARANTEES-LEDGER.md`, `kernel/notes/LIMITATIONS.md`,
  `kernel/records/INDEX.md`
- Stop: its gate ran on one host only, three times (a rehearsal and a recheck under the value the authors computed,
  then the run under the owner's anchor, the same value), each on a copy of `kernel/coq`; its consoles hold details of
  that host and are not in this tree; the harness has not run on it
- Kind: trust
- Covers beyond: CI runs it with
  `--recheck` on every push and pull request (on main at cc98e14c all 31 gate jobs held; MEASURED, run 49961931942,
  `docs/engineering/MATHKERNEL-LINUX-CI.md`);
  the gate held 296 of 296 under the owner's anchor, its Print Assumptions exactly the four axioms
  (MEASURED, console sha256 aaa537712ed9b44562fa0005dd8189cea8b520cd419f5eefcabd71e639bca71e); a rehearsal and a
  recheck from a fresh copy by a second agent of the same family held 296 of 296 on the same host under the same
  value as the authors computed it (MEASURED, console sha256
  bb6ce7d580446a4948623f69f6c48fc566fda5c753bece7745800db3594976cb and
  b506eabd69962f44759f8fb095cb1bd83f4c60f92b8c47073d00ae1f8498d5c2, listed in `kernel/records/INDEX.md`)
- Grade: MEASURED
- Proof again: never: a gate run is the proof checked on one machine, measured, not proved (row B003); the branch run
  of ruling S280-9 (b) adds GitHub's runners before the final head, which narrows it

### B075 BITS32: the hardware's NaN bits
- Claim: `bits32.BITS32_Statement.BITS32`
- Claimed in: `THEOREMS.md`, `docs/GUARANTEES-LEDGER.md`, `kernel/notes/LIMITATIONS.md`, `kernel/records/INDEX.md`
- Stop: which NaN the program returns for a NaN pattern: SPEC32_NAN and SPEC32_NAN31 speak of the specification only,
  and SPEC32_PROGRAM and SPEC32_STORE exclude NaN patterns; all 32 bits of a NaN result are to be claimed only for
  x86-64 SSE2 on the hosts measured (ruling S280-6 (a))
- Kind: layer
- Covers beyond: on one build and one x86-64 processor every signalling NaN came back quieted with its payload and
  every quiet NaN unchanged (MEASURED by a research agent of the authors' family; report sha256
  28bf224de7759350f751ef7a1047ec50241ae793a56b05416fff2beb8365dc1c); the all-bits record sweep of ruling A4 (a), run
  run1: FCLINK's C text, called through C's (double) and (float) conversions and built with clang 22.1.8 -O2
  -ffp-contract=off for x86-64, gave the bits of SPEC32 transcribed in C integers on all 2^32 patterns of floor32
  and ceil32, the 16,777,214 NaN patterns included, with five plants and a build with denormals-are-zero set at
  counts fixed before the run (MEASURED, one run on one host, `kernel/records/bits32/bits32-sweep-run1-console.txt`,
  sha256 eb7edf274117264bcebd07533287a657080143bd092fa7ccddc134c915dd81c1; its program
  `kernel/records/bits32/bits32_sweep.c`; the transcription, row B103); the all-bits sweep of ruling IB-1 (a), run
  run1: the same C text, called through the integer-bit caller `kernel/records/ib32/ib32_caller.c`, which widens
  binary32 to binary64 and narrows back with integer operations on the bits (no float type; no conversion,
  single-precision, x87 or FMA instruction in its assembly), built with clang 22.1.8 -std=c99 -O2 -ffp-contract=off
  for x86-64, gave the bits of the same transcription of SPEC32 on all 2^32 patterns of both functions, the
  16,777,214 NaN patterns included, with no refusal of the caller, also with denormals-are-zero and flush-to-zero
  set, and with five plants at counts fixed before the run (MEASURED, one run on one host,
  `kernel/records/ib32/ib32-sweep-run1-console.txt`, sha256
  700f5d9999ff890b8441f5aaeba364e023a53a6794483b24c7c6c6e3f7fa5215; its programs `kernel/records/ib32/ib32_caller.c`
  and `kernel/records/ib32/ib32_sweep.c`); any other integer-bit caller, this caller compiled into other code, its
  narrowing of results strictly between 0 and 1 in magnitude (which floor32 and ceil32 cannot return), other
  compilers, flags, processors and hosts, flush-to-zero on the path through C's conversions, and the directed
  roundings are not measured by these records (NOT_MEASURED)
- Grade: MEASURED, NOT_MEASURED
- Proof again: never: the programs' model has one NaN, and a processor's NaN rule is measured, not proved (ruling
  A4 (a) writes no NaN model of a processor)

### B076 FCLINK: its gate, on one host
- Claim: `fclink.FCLINK_Statement.FCLINK`: Coq's printer gives the C text of floor32's and ceil32's shapes that the
  sweep program holds, and the printed shapes and the IEEE shapes are related by every relation the fields keep
- Claimed in: `THEOREMS.md`, `README.md`, `docs/GUARANTEES-LEDGER.md`, `docs/paper/SYSTEM-GUARANTEES.md`,
  `kernel/records/INDEX.md`, `kernel/notes/FCLINK-TRUSTED-2026-11-22.md`
- Stop: its gate ran on one host only, three times (a rehearsal and a recheck under the value the authors computed,
  then the run under the owner's anchor, the same value), each on a copy of `kernel/coq`; its consoles hold details of
  that host and are not in this tree; the harness has not run on it
- Kind: trust
- Covers beyond: CI runs it with
  `--recheck` on every push and pull request (on main at cc98e14c all 31 gate jobs held; MEASURED, run 49961931942,
  `docs/engineering/MATHKERNEL-LINUX-CI.md`);
  the gate held 294 of 294 under the owner's anchor, its Print Assumptions exactly the four axioms
  (MEASURED, console sha256 3ef62dbc315449497dd8b6d54037b28645e6af1af815b665489ab1eef1b9371e); a rehearsal and a
  recheck from a fresh copy by a second agent of the same family held 294 of 294 on the same host under the same
  value as the authors computed it (MEASURED, console sha256
  aed0e7dafab8698518c5fb2c821a8c49ded63e922627f5536fbbc802e7a2b50e and
  3766103d1bb9442ba64948e639604ee90a7f072907ebede8d5f5a18112e16bf4, listed in `kernel/records/INDEX.md`)
- Grade: MEASURED
- Proof again: never: a gate run is the proof checked on one machine, measured, not proved (row B003); the branch run
  of ruling S280-9 (b) adds GitHub's runners before the final head, which narrows it

### B077 FCLINK: what the printed C means
- Claim: `fclink.FCLINK_Statement.FCLINK`
- Claimed in: `THEOREMS.md`, `README.md`, `docs/GUARANTEES-LEDGER.md`, `docs/paper/SYSTEM-GUARANTEES.md`,
  `kernel/notes/LIMITATIONS.md`, `kernel/notes/FCLINK-TRUSTED-2026-11-22.md`
- Stop: the meaning in C of the printed forms (the operations, comparisons and selections, the hexadecimal
  constants, the function line) in their environment (no contraction, rounding to nearest, no excess precision,
  denormals-are-zero and flush-to-zero off): FC_PARAM relates the printed text and the IEEE computation by every
  relation the fields keep, and that C reads the text as that computation is such a relation only by declaration
- Kind: trust
- Covers beyond: the statement's header names this trust (DECLARED, `kernel/coq/fclink/FCLINK_Statement.v`, WHERE
  ITS PROOF STOPS AND WHAT IT TRUSTS); `kernel/notes/FCLINK-TRUSTED-2026-11-22.md` sets out what is declared, brought
  to the state after the proof: the meanings of the printed forms in the two strings and the environment they assume
  (DECLARED, its sections 3.1 and 3.3); the program `kernel/coq/fclink/sweep_fc2.c`, built by clang at -O0 and -O2
  with contraction off and no x87 or FMA instruction in its objects, agreed with the C library's floorf and ceilf, an
  integer reference and a hand transcription on all 2^32 binary32 inputs, NaNs compared as NaNs, and its never-step
  plant gave its predicted counts, on one host (MEASURED, `kernel/records/fclink/sweep-real-r1.txt`, sha256
  804868367781649c199df4e8c2e982b696dfe5e17c30c91ca920a77b9f74340a, by `tools/ci/check_sweep.py`)
- Grade: DECLARED, MEASURED
- Proof again: never: what C text means is the C standard's and a compiler's (row B006); a C semantics in Coq would
  move the meaning, not the compiler

### B078 BITS32 and FCLINK: five libraries pinned from one CI run
- Claim: `bits32.BITS32_Statement.BITS32`, `fclink.FCLINK_Statement.FCLINK`
- Claimed in: `THEOREMS.md`, `docs/engineering/MATHKERNEL-LINUX-CI.md`, `kernel/notes/FCLINK-TRUSTED-2026-11-22.md`
- Stop: their closures hold five libraries the first thirteen folders' closures do not, Flocq's IEEE754.Binary and
  IEEE754.Bits (BITS32), Coq's Strings.Ascii, Strings.Byte and Strings.String (FCLINK), whose lines on CI's list
  come from one CI run, not from four image builds that agreed as the other 309 did
- Kind: trust
- Covers beyond: each local gate rechecked them with coqchk, each clean (MEASURED, console sha256
  aaa537712ed9b44562fa0005dd8189cea8b520cd419f5eefcabd71e639bca71e and
  3ef62dbc315449497dd8b6d54037b28645e6af1af815b665489ab1eef1b9371e); their lines in
  `kernel/coq/EXPECTED-CI-LIBRARIES.txt` are the hashes the Gate bits32 and Gate fclink jobs of Push A's branch run
  45096485600 logged (MEASURED, job logs 137440490816 and 137440490797, saved copies sha256
  2e2c8ed76491a75eaf53df7ec59384da7ccd7345ab655884e29cbb7e1c1ce016 and
  ccf641b18ddfbdd2274dc8739b382764eeb6af7777991323cc732ac7d9aa3beb; rulings A2 (a) and A3 (a)); no second image
  build has logged them (NOT_MEASURED)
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
  `kernel/records/fclink/sweep-real-r1.txt`, sha256
  804868367781649c199df4e8c2e982b696dfe5e17c30c91ca920a77b9f74340a); that its integer reference is floor and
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
  transcription of the Coq text agreed with spec32 on 4,096 patterns in both directions, and its two plants were
  caught (MEASURED, `kernel/records/bits32/k2-run1-console.txt`, sha256
  29d389f70195eff8de9a2d6876829dc6ea9639eff163294d71712ea87cb00a6e); in run1 spec32 agreed with a second integer
  text on all 2^32 patterns and with the integer reference on every pattern that is not a NaN (MEASURED,
  `kernel/records/bits32/bits32-sweep-run1-console.txt`); Coq's own evaluation of SPEC32 on those patterns has not
  run (NOT_MEASURED)
- Grade: ARGUED, MEASURED, NOT_MEASURED
- Proof again: later: only if Coq prints SPEC32 to C, as FCLINK prints the programs' shapes; no such statement is
  planned

## 4. The DirectX work

A Coq model of two of the four kernels of row B080, K1b and K2b, is the subject of
`dxsqrt32.DXSQRT32_Statement.DXSQRT32`, proved by `dxsqrt32.DXSQRT32_Closed.DXSQRT32_proved` (landed with Push
B2 on 2026-12-01, a candidate statement); rows B107 to B113 say where that proof stops, and
`docs/engineering/DXSQRT32.md` is its conclusion. The other two kernels, K1 and K2, are covered by no statement.

### B080 sqrt32 bit-exact on a Direct3D 12 GPU and on WARP
- Claim: four sqrt32 kernels whose output bits only 32-bit integer operations decide returned the frozen reference's
  bits on all 4,294,967,296 inputs on one hardware GPU; all four also did so on Microsoft's WARP (the first integer
  kernel and the first proposal kernel in their build at DXC's -O0)
- Claimed in: `docs/engineering/GPU-BIT-EXACTNESS.md`, `docs/paper/SYSTEM-GUARANTEES.md`,
  `docs/engineering/DXSQRT32.md`, `demo/dxsqrt32/BLOB-AND-STREAM-SHA256.txt`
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
- Stop: the specification itself; its integer chapter was not read
- Kind: trust
- Covers beyond: Microsoft's assembly reference pages and DXC's DXIL.rst, read by research agents (DECLARED,
  `docs/engineering/GPU-BIT-EXACTNESS.md`)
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
  (MEASURED, gate console sha256 b99e4ba345e2f0828200a0da6317d5b05235e10125ac2dd5fcb46b0415544c21, listed in
  `kernel/records/INDEX.md`); the generator's
  rendering table gives, row by row, the condition under which its Coq and header texts mean the same on 32-bit
  words (ARGUED: read, not proved, `kernel/coq/dxsqrt32/g1.py`); Coq checks by computation that the model gives the
  values of the 4,105 tuples stored in `kernel/coq/dxsqrt32/DXSQRT32_ModelCheck.v` (MEASURED at every gate run: a
  sample, C's expansion only), and the CI step prints that file again from the header compiled as C (MEASURED on one
  host: `kernel/coq/dxsqrt32/mc_ci.sh` version 2 with clang and version 1 with gcc 14.2.0 in the pinned image, consoles
  sha256 0597765eba84e53955512e2a861ff5c9c2fe62ce6f2ab53844467bc263993952 and
  9165970e6423f3fb71e57ba7165328b2dd33dd07282896f3c25e077633220c65, not in this tree, and version 3 with clang 22.1.8 on
  2026-12-01 (console sha256 be4e4a911a727b01c76b5fa752b9945120e8807291ece9cd88dc227334b80b3b) and, in the NP-18 dry run
  on the same bytes, with gcc 14.2.0 in the pinned image (console sha256
  e981fb648c1651ad2091c8136be221da3286803727bd77d9b607e118de97a6bd), not in this tree; on
  GitHub's runners, where `.github/workflows/mathkernel-linux.yml` runs it with GCC and clang, NOT_MEASURED before this
  push's first run)
- Grade: MEASURED, ARGUED, NOT_MEASURED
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
- Covers beyond: K2b's output is an answer for every proposal word and equals K1b's (`DX_K2B_ANY_PROPOSAL` and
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
  recorded runs (MEASURED, check console sha256 3eb99fdaed36613bffc1bc83684d7a90643fa9957eb59102aa2c9a37c3b373b9;
  the rebuild of ruling NP-11 (a): on 2026-12-01 a clean copy of the shipped files gave K1b's and K2b's blobs again,
  byte for byte, and the control's and the plants' blobs equal the earlier study's, console sha256
  6c2aa77067874f6bf177ecf33f0a373f78a94f115282356ff16eba68de06aa0e, not in this tree); those runs returned the frozen
  reference's bits on all 2^32
  inputs on one GPU and on WARP
  (MEASURED, row B080, `docs/engineering/DXSQRT32.md`); Direct3D's integer semantics (DECLARED, row B081,
  `docs/engineering/GPU-BIT-EXACTNESS.md`); the -O0/-Od flag comparison of the earlier study's gate (MEASURED, its
  report not in this tree); other devices, drivers and DXC releases (NOT_MEASURED)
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
  WHAT IT TRUSTS); that each result is a finite pattern, below 0x7F800000, is stated (GATED,
  `dxsqrt32.DXSQRT32_Statement.DXSQRT32`)
- Grade: DECLARED, GATED
- Proof again: never: that a formalisation is the standard's encoding is a reading of the standard's text (as row
  B068)

### B113 DXSQRT32: its gate, on one host
- Claim: `dxsqrt32.DXSQRT32_Statement.DXSQRT32`
- Claimed in: `THEOREMS.md`, `docs/GUARANTEES-LEDGER.md`, `kernel/records/INDEX.md`, `docs/engineering/DXSQRT32.md`
- Stop: its gate ran on one host only, under the owner's anchor, with --recheck, on a copy of `kernel/coq`
  (one run, on 2026-12-01 UTC, whose console this tree holds; the four earlier runs listed in `kernel/records/INDEX.md`
  had neither the anchor nor --recheck); the harness has not run on it
- Kind: trust
- Covers beyond: the gate held 55 of 55, its Print Assumptions exactly the four axioms (MEASURED, its
  console in this tree, sha256 b99e4ba345e2f0828200a0da6317d5b05235e10125ac2dd5fcb46b0415544c21, listed in
  `kernel/records/INDEX.md`); the local runs' image,
  Coq version and libraries are recorded in `kernel/records/dxsqrt32/TOOLCHAIN.txt`, which no gate checks yet
  (DECLARED, ruling NP-13 (b)); the coverage check that `kernel/records/dxsqrt32/TOOLCHAIN.txt`'s header reports
  (MEASURED once, dx-tc1cover2-run1, console sha256 56763fb94239acf25cd1bdcbbc4ddf1643cc0b7b679dfc49d95491e706a80448,
  not in this tree)
- Grade: MEASURED, DECLARED
- Proof again: never: a gate run is the proof checked on one machine, measured, not proved (row B003)

### B141 The DXIL gate of crql.h's shader, on one host
- Claim: crql.h compiled as a compute shader passes the rules of the DXIL gate of demo/dxsincos32c, the count of
  each of its operations equals its pinned list, and eleven plants are each refused by the rule they were made for
- Claimed in: `docs/engineering/SINCOS32C.md`, `README.md`, `CHANGES-AFTER-IMPORT.md`, `demo/dxsincos32c/gate_crql.py`
- Stop: the listing of one compiled blob, from one release of DXC (1.8.2502.11), on one host, in one run; the gate
  dispatches nothing, so no device, no driver and no time; its rules read the listing line by line with patterns
  and are not a model of DXIL; it has no rule on compare predicates; a plant shows that a rule can refuse one
  form, not every form, and twelve of the gate's refusals have no plant in its self-test (SINCOS32C.md names them);
  it names crql.h by its sha256 and does not compare it; no CI run compiles a shader
- Kind: layer
- Covers beyond: the gate's self-test held 14 of 14 rows and its check 6 of 6 rows, PASS, with the kernel shader's
  blob of sha256 ac3049fe2b9e7876e13a41566e0c77a2839592f78565c119d912a4f177b2a464 (MEASURED, one run of 2026-12-19
  UTC, console sha256 2723499d3b55ad6d54b486b53f58d3d18900bfeeb0be708ebc2961ff2119404a, not in this tree; the gate
  and its pinned lists are `demo/dxsincos32c/gate_crql.py` and `demo/dxsincos32c/pins/K-O0.txt`); seven of the
  twelve refusals without a plant were probed outside this tree in the same run, each probe refused (MEASURED,
  the same console); the device runs of crql.h are row B122's, and this gate adds none; another release of DXC,
  another host, the driver's compiler and latency on a device (NOT_MEASURED)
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
- Proof again: later: the printers are designed, not built

### B091 G4: the floating-point state checked at entry
- Claim: the admitted floating-point state is checked at entry; conversions on integer bits make the turns kernel
  immune to flush-to-zero and denormals-are-zero (G4)
- Claimed in: `docs/paper/SYSTEM-GUARANTEES.md`, `docs/GUARANTEES-LEDGER.md`, `kernel/notes/LIMITATIONS.md`
- Stop: no kernel library calls the check (there is none, G3); of the entry points DH-4 names, Verdandi's MathKernel
  F32 has no library entry and no unified executable prototype exists (ruling SK4-3 (a)); the immunity is argued from
  measured ranges
- Kind: layer
- Covers beyond: the prototype check held its rows on one Windows host and on GitHub's x86-64 and arm64 runners, and
  its version that reads the register first held its rows, the exception plants among them, on one Windows host
  (MEASURED, `kernel/runtime/README.md`); the DirectX host runner `demo/dxsqrt32/s1gpu3.c` calls it first and refused
  with exit 4 each of the five conditions and one pair planted on its CPU side on one Windows host (MEASURED once,
  sixteen rows with `demo/dxsqrt32/s1gpu2.c` beside it, console sha256
  2daf0400d9d5f6113789bc9f9bd948bd20183f3d7a1eefec17f4562225c9d63f, not in this tree); the immunity (ARGUED,
  `docs/paper/SYSTEM-GUARANTEES.md`)
- Grade: MEASURED, ARGUED
- Proof again: never: a run-time state is checked at entry, not proved

### B092 What the floating-point prototype cannot see
- Claim: the prototype check refuses or reports the states it lists
- Claimed in: `docs/GUARANTEES-LEDGER.md`, `kernel/runtime/README.md`
- Stop: a part of fast-math the compiler does not announce, contraction in another translation unit, a state changed
  after the check, AArch64's FPCR.AH and FPCR.DN, a GPU's floating-point behaviour (a separate control); on AArch64,
  an enabled trap of an exception the probes raise, on a core that keeps FPCR's trap-enable bits (none has run it)
- Kind: input class
- Covers beyond: what clang announces for each target (MEASURED, `docs/GUARANTEES-LEDGER.md` section 3); an unmasked
  inexact, underflow or denormal exception reported as traps alone, the register left as planted, since the check
  reads the register first and runs its probes masked (MEASURED on one Windows host, `kernel/runtime/README.md`)
- Grade: MEASURED
- Proof again: never: a check of a running program's state cannot see code compiled elsewhere

### B093 G5: every file accounted for
- Claim: every file of the tree is accounted for against the import's manifests (G5)
- Claimed in: `docs/paper/SYSTEM-GUARANTEES.md`, `docs/GUARANTEES-LEDGER.md`, `PROVENANCE.md`
- Stop: who wrote each file's content
- Kind: trust
- Covers beyond: the manifests check with its plants (MEASURED, `tools/check_manifests.py`); authorship as the files
  say it (DECLARED, `PROVENANCE.md`)
- Grade: MEASURED, DECLARED
- Proof again: never: authorship is declared, not proved

### B094 The checks of tools/ci and the CI judge
- Claim: each checker held on honest inputs and seen to fail on each of its plants; the CI judge bound by MK_ANCHOR_CI
- Claimed in: `docs/engineering/MATHKERNEL-LINUX-CI.md`, `.github/workflows/integrity.yml`
- Stop: a plant shows that a check fails where planted, not that it catches every fault; the judge runs as the judged
  commit's own code (ruling SK-2); the read audit's hook has run on Windows with CPython 3.14 only, not on the
  runner's Linux CPython 3.12
- Kind: trust
- Covers beyond: the tests and their frozen predictions (MEASURED, `tools/ci/tests/run_all.py`); the owner's review
  when they set MK_ANCHOR_CI (ARGUED, `docs/engineering/MATHKERNEL-LINUX-CI.md`); that on Linux the hook judges the
  same starts and reads, some through other events, and does not see a read relative to a folder's descriptor, which
  shutil.rmtree makes there (ARGUED from the documentation of sys.addaudithook and of the audit events,
  `tools/ci/read_audit.py`)
- Grade: MEASURED, ARGUED
- Proof again: later: a judge taken from a trusted copy is on a later sheet (ruling SK-2)

### B095 The kernel-checked examples of kernel/hardening
- Claim: 32 examples near 2^106, 25 examples about sincos32i and sincos32z, 45 refutations of planted claims and one
  narrowing probe, accepted by coqc and coqchk
- Claimed in: `THEOREMS.md`, `README.md`, `docs/paper/SYSTEM-GUARANTEES.md`, `AGENTS.md`,
  `kernel/hardening/big106/BIG106-NOTE-2026-11-17.md`
- Stop: each is a fact at named inputs; none is one of the statements approved as stated, and the general lemma the
  law's proof needs is not in this tree
- Kind: input class
- Covers beyond: their consoles (MEASURED, `kernel/hardening/big106/runs/big1-console.txt`,
  `kernel/hardening/examples/runs/ex2-console.txt`, `kernel/hardening/plants/runs/refute4-console.txt`,
  `kernel/hardening/r7-probes/narrow1-console.txt`); that +2^106 is the only such input (MEASURED by the exhaustive
  run, `docs/paper/SYSTEM-GUARANTEES.md` section 5.4)
- Grade: MEASURED
- Proof again: Push B or later: the general lemma comes with the law's proof (row B050)

### B096 Plant labels
- Claim: of the 59 plants of sincos32i and sincos32z, 45 are refuted by a Coq theorem
- Claimed in: `kernel/hardening/plants/PLANT-LABELS.md`, `README.md`, `docs/paper/SYSTEM-GUARANTEES.md`, `THEOREMS.md`,
  `AGENTS.md`, `kernel/notes/CORRECTIONS-2026-11-16.md` (its item 11)
- Stop: a gate's refusal shows that it rejects a file, not that the plant's claim is false; the 99 plants of the eight
  folders added later have no labels (32 of `sincos32n`, `exp32a`, `floor32` and `ceil32`; 67 of `rti32`, `order32`,
  `bits32` and `fclink`)
- Kind: input class
- Covers beyond: the labels and refutations (MEASURED, `kernel/hardening/plants/PLANT-LABELS.md`)
- Grade: MEASURED
- Proof again: later: labels for the other folders' plants are not scheduled

### B097 The minimal harness
- Claim: the harness held 8 of 8 on sincos32i and sincos32z with the owner's anchors
- Claimed in: `README.md`, `docs/paper/SYSTEM-GUARANTEES.md`, `THEOREMS.md`, `AGENTS.md`
- Stop: it has run on those two folders only; its canaries' expected rows were not written down before their runs
- Kind: input class
- Covers beyond: the harness consoles (MEASURED, `kernel/hardening/harness/runs/h2-held-console.txt`); the canaries
  (ARGUED, `docs/paper/SYSTEM-GUARANTEES.md` section 5.1)
- Grade: MEASURED, ARGUED
- Proof again: later: a run on the other folders is not scheduled

### B098 Ørlǫg's byte-identical backends
- Claim: Ørlǫg's programs are held to byte-identical results on a reference interpreter and Python, C99 and Rust
  backends (measured on its corpus), and its runtimes to 20,015 vectors
- Claimed in: `docs/paper/SYSTEM-GUARANTEES.md`
- Stop: measured on a corpus, not proved for every program; Skuldd's checks run none of Ørlǫg's
- Kind: input class
- Covers beyond: Ørlǫg's own brief (MEASURED there, `orlog/AGENTS.md`)
- Grade: MEASURED
- Proof again: later: in Ørlǫg's own repository, not in this tree

### B099 Verðandi's deterministic rendering
- Claim: Verðandi renders deterministically
- Claimed in: `docs/paper/SYSTEM-GUARANTEES.md`
- Stop: Skuldd's checks run none of Verðandi's gates
- Kind: trust
- Covers beyond: Verðandi's own brief (DECLARED, `verdandi/AGENTS.md`)
- Grade: DECLARED
- Proof again: later: in Verðandi's own repository, not in this tree

### B100 The orlog/ copy and its original (ruling SY-1)
- Claim: the folder orlog/ is Ørlǫg's tree at its pinned commit d1cf4aa8ab5c81cb0fcf7679fa8b7268e2b861a6
- Claimed in: `PROVENANCE.md`, `CHANGES-AFTER-IMPORT.md`
- Stop: drift from the original's main is measured at a time, against a clone's last fetch
- Kind: trust
- Covers beyond: on 2026-11-22 the pin was 0748adaca1dbb5367f40e7dc5f5906079745b4ba and lay on origin/main c398820
  (2026-11-10), as that clone last fetched it at 2026-11-22T00:00:50Z: 1,288 files the same, none changed on
  Skuldd's side, none ahead on the original's (MEASURED, `tools/ci/drift.py`, console sha256
  d434e85d495a2cd08c935be58807700d97b8537fe4269e68406de3e6923375b9); that measurement is of that pin, and the
  re-pins since are the dated notes in `PROVENANCE.md`
- Grade: MEASURED
- Proof again: never: equality with a moving original is measured, not proved; `.github/workflows/drift.yml`
  measures it again on every push and weekly

### B101 The verdandi/ copy and its original (ruling SY-1)
- Claim: the folder verdandi/ is Verðandi's tree at its pinned commit 1e25935f473090e7e200d92772d472537e90bbe5, with
  the changes that CHANGES-AFTER-IMPORT.md lists
- Claimed in: `PROVENANCE.md`, `CHANGES-AFTER-IMPORT.md`
- Stop: drift from the original's main is measured at a time, against a clone's last fetch, which was old
- Kind: trust
- Covers beyond: on 2026-11-22 the pin was 94d7c28a446cb3df7f0b01d59687f716c9ecb8f8, which was origin/main as that
  clone last fetched it at 2026-11-17T18:52:22Z (GitHub itself not read): 733 files the same, 48 differing on
  Skuldd's side, each with its classification row, none ahead on the original's (MEASURED, `tools/ci/drift.py`,
  console sha256 9f6e166cacbd165caa08cc30f0cb45ab9518cc0b400d35bf6617d097b57eee01); that measurement is of that
  pin, and the re-pin since is the dated note in `PROVENANCE.md`
- Grade: MEASURED
- Proof again: never: equality with a moving original is measured, not proved; `.github/workflows/drift.yml`
  measures it again on every push and weekly

### B102 The floor and ceiling sweep job's check
- Claim: the sweep job's check held on one host with clang alone, on both candidate sweeps
- Claimed in: `docs/engineering/MATHKERNEL-LINUX-CI.md`, `kernel/records/INDEX.md`
- Stop: GCC, Linux, arm64 and GitHub's runners have not run it
- Kind: trust
- Covers beyond: the two local runs (MEASURED, `kernel/records/fclink/local-fclink-run1.txt` and
  `kernel/records/floor32/local-p1-run1.txt`, sha256
  39a997d8a41b46799d14de820a5072e2307a3792ce534d21a222f7d32f8968fc and
  55a078802f5024ae568ec1ca593528ee4a2cc9734e02d477c0bced4852d648c7, by `tools/ci/check_sweep.py`; the run on p1 read
  the p1 lines of `tools/ci/SWEEP-SOURCE.txt` before their freeze-list line was added that day, so it has no freeze
  list row); a run on the p1 lines as shipped, its freeze list row included, held 19 of 19 rows on the same host
  (MEASURED, `kernel/records/floor32/local-p1-run2.txt`, sha256
  7fb3982ca930f78768dcf96d37b2f8d036e7af9ed50d36826a7abb234bfa1f9d); and a second run of the candidate fclink on
  this tree once `kernel/coq/fclink` was in it (MEASURED, `kernel/records/fclink/sweep-real-r1.txt`, sha256
  804868367781649c199df4e8c2e982b696dfe5e17c30c91ca920a77b9f74340a); on GitHub (NOT_MEASURED)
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
  of gate.json (item 9); how many of the rows of the gate counts 290 and 288 concern files outside the judged
  theorem's closure, 119 and 166 (item 10)
- Claimed in: `kernel/notes/CORRECTIONS-2026-11-16.md`, `README.md`, `THEOREMS.md`
- Stop: each was computed, run or counted once in the authors' workspace, item 10 by agents and not rechecked; the
  consoles the note names are not in this tree
- Kind: trust
- Covers beyond: the note's own account and grades (DECLARED, `kernel/notes/CORRECTIONS-2026-11-16.md`); that no
  script of the gate reads a field named statement, by a search of `kernel/coq/gate/gate4.py` and the scripts beside
  it (ARGUED, `kernel/coq/gate/gate4.py`)
- Grade: DECLARED, ARGUED
- Proof again: never: a value at one input, what a script reads and a count of rows are computed, read or counted,
  not proved

### B106 Run times in the workflows' comments
- Claim: the run times the comments of the workflows Integrity and MathKernel on Linux give for the tests, the read
  audit and the sweep job's runs, from which their time limits are set, and the time the comment of the tests'
  runner gives for its slowest test on the tree of Push A's batch
- Claimed in: `.github/workflows/integrity.yml`, `.github/workflows/mathkernel-linux.yml`, `tools/ci/tests/run_all.py`
- Stop: measured on one Windows host, some runs beside others; GitHub's runners have not run the eight folders added
  later, the sweep job or the read audit on this tree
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
  line of the files of kernel/coq/dxsqrt32 (in its Prior art: that no file names Flocq's or Coq's square-root
  functions; the lines cited and the 4,105 tuples of the model check; the files that call vm_compute, lia and lra,
  and that none uses native_compute or primitive integers, floats or arrays; what the decoding copy holds), and
  those that report which axioms Print Assumptions printed for the exports of the folder's proofs in runs outside
  the gate (rows S3 and P5 of its Prior art, and its paragraph on DX_INDEPENDENT), and THEOREMS.md's paragraph on
  DX_INDEPENDENT
- Claimed in: `docs/engineering/DXSQRT32.md`, `THEOREMS.md`, `kernel/records/INDEX.md`
- Stop: each search and count was made once, on the folder's files; a text search shows what the files' text holds,
  not what Coq loads, and does not reach the libraries they import; the axioms were read from the consoles of runs
  outside the gate, one of them paired with the order of its run's file, and no gate row checks the axioms of any
  export but those of the closing theorem (row B113)
- Kind: trust
- Covers beyond: the folder's files, which a reader can search again (MEASURED, `kernel/coq/dxsqrt32`); the console
  of the Print Assumptions run of DX_INDEPENDENT's proof (MEASURED, its console in this tree, listed in
  `kernel/records/INDEX.md`); an earlier run's console and its Print Assumptions file (MEASURED, records kept outside
  this tree, sha256 f90af540889089c0ace21b4ce2915bc67e39133205c0c98b001614903906b2f0 and
  ccae360c83da0ab9fde9f89a5b49c4004b15bdcfceaa15a06d21961c28c87063)
- Grade: MEASURED
- Proof again: never: a text search, a count and the reading of a console are measured on the files and runs as they
  stand, not proved

### B124 RAYLINE7, RAYLINE7S, RL7_CODE: trust in Coq and the image
- Claim: `rayline7.RAYLINE7_Statement.RAYLINE7`, `rayline7s.RAYLINE7S_Statement.RAYLINE7S` and
  `rayline7w.RL7_CODE_Statement.RL7_CODE`, each implied by its proof on no axiom
- Claimed in: `THEOREMS.md`, `docs/engineering/RAYLINE7.md`
- Stop: Coq 8.20.1's kernel and coqchk (row B001), and the container image the three gates ran in; each gate ran on
  one host, on a copy of the folder tree; the image is not CI's (its library files differ from CI's expected
  list, measured on one host), so the gate-log check against CI's list is not measured in those runs; CI's gate
  job, which runs it, succeeded for the three folders on the head of pull request #19, 16fd2b50 (MEASURED, a read
  of that commit's check runs on 2026-12-17 (UTC))
- Kind: trust
- Covers beyond: each gate held under its anchor, Print Assumptions exactly "Closed under the global context", every
  module rechecked by coqchk -norec with unsafe sections <none> (MEASURED, the consoles under
  `kernel/records/rayline7/`); the outside libraries were taken from the library log, not checked in those runs; the
  pilot with `--recheck` checked all 182 afresh for `rayline7` and held 28 of 28 in 383 s (MEASURED, one run, on
  version 2 of `kernel/coq/rayline7/Rayline7.v`; version 1's pilot took 388 s)
- Grade: MEASURED
- Proof again: never: a gate run is the proof checked on one machine, measured, not proved (row B003)

### B125 RAYLINE7, RL7_CODE: the layer from Coq to the law and to C
- Claim: the counts 5, 22, 60, 120, 120, 0 and the 120 words, as the law and the sweep print them
- Claimed in: `docs/engineering/RAYLINE7.md`, `kernel/records/rayline7/README.md`
- Stop: the law (an Orlog program) and the sweep (a C program) are not Coq's definitions; that their tables are the
  statement's `zero3` and their words the statement's `word_chi` is argued, not proved
- Kind: layer
- Covers beyond: RL7_CODE proves the 120 words in Coq (GATED, `rayline7w.RL7_CODE_Statement.RL7_CODE`); the
  law's 120 words equal the sweep's list and the model's, and its 128 lines equal the model's, on Python,
  C99 and Rust at the pinned commit (MEASURED,
  `kernel/records/rayline7/`); the counts per number of things are computed inside the proof of RAYLINE7 but not
  stated in Coq
- Grade: GATED, MEASURED, ARGUED
- Proof again: later: a statement of the counts in Coq would move the counts across; the programs stay measured

### B126 RAYLINE7, RAYLINE7S: the input class (F_7 only)
- Claim: `rayline7.RAYLINE7_Statement.RAYLINE7`, `rayline7s.RAYLINE7S_Statement.RAYLINE7S`
- Claimed in: `THEOREMS.md`, `docs/engineering/RAYLINE7.md`
- Stop: the statements are about F_7 with its cubes divided out; over F_13 with its cubes divided out the lift
  statement is false
- Kind: input class
- Covers beyond: nothing in this tree; over F_13 / cubes the same statement is reported to fail (the evidence
  block of `docs/engineering/RAYLINE7.md`, one script, not rerun, not stated in Coq); no other field is stated
  or measured
- Grade: NOT_MEASURED
- Proof again: never: over F_13 the statement is reported false; any other field needs a new statement

### B127 RAYLINE7, RAYLINE7S, RL7_CODE: the model (a table as a function)
- Claim: the three statements
- Claimed in: `THEOREMS.md`, `docs/engineering/RAYLINE7.md`
- Stop: a table is a function from pairs of natural numbers to rays, read only at a < b < n; the statements say
  nothing of its values elsewhere; RL7_CODE's numbering of the pairs is the statement's own definition
- Kind: model
- Covers beyond: the normal form and the numbering are definitions of the statement files
  (`kernel/coq/rayline7/RAYLINE7_Statement.v`, `kernel/coq/rayline7s/RAYLINE7S_Statement.v`,
  `kernel/coq/rayline7w/RL7_CODE_Statement.v`), read there: RAYLINE7 and RAYLINE7S by their author only,
  RL7_CODE by its author and one reader of one model family
- Grade: ARGUED
- Proof again: never: a model is chosen, not proved

### B128 CUBICSIGN: trust in Coq, the image and a computation
- Claim: `cubicsign.CUBICSIGN_Statement.CUBICSIGN`, implied by its proof on no axiom
- Claimed in: `THEOREMS.md`
- Stop: Coq 8.20.1's kernel and coqchk (row B001), and the container image the gate runs in; the proof's last step
  is a computation over every prime up to 999, run by vm_compute when the proof is compiled and run again by
  coqchk's own reduction, without the VM
- Kind: trust
- Covers beyond: the folder's gate (`kernel/coq/cubicsign/gate.json`) requires Print Assumptions to be exactly
  "Closed under the global context", rechecks every module with coqchk -norec, and refuses three plants: two false
  statements and a checker whose hint is a cube, refused where the computation's result is checked (GATED,
  `cubicsign.CUBICSIGN_Statement.CUBICSIGN`)
- Grade: GATED
- Proof again: never: a gate run is the proof checked on one machine, measured, not proved (row B003)

### B129 CUBICSIGN: the input class (primes up to 999)
- Claim: `cubicsign.CUBICSIGN_Statement.CUBICSIGN`
- Claimed in: `THEOREMS.md`
- Stop: CUBICSIGN is T 999: it states, for the primes p up to 999 with p mod 3 = 1, when the cubic classes are thin
  and Gauss's count of consecutive cubes; it says nothing of a larger prime
- Kind: input class
- Covers beyond: nothing in this tree; for a prime above 999 neither part is stated or measured
- Grade: NOT_MEASURED
- Proof again: later: a larger bound needs its own computation; every prime needs a proof of the theorems themselves

### B130 CUBESUM7: trust in Coq, the image and a computation
- Claim: `cubesum7.CUBESUM7_Statement.CUBESUM7`, implied by its proof on no axiom
- Claimed in: `THEOREMS.md`
- Stop: Coq 8.20.1's kernel and coqchk (row B001), and the container image the gate runs in; the proof's last step
  is a computation over the 343 triples of remainders mod 7, run by vm_compute when the proof is compiled and run
  again by coqchk's own reduction, without the VM
- Kind: trust
- Covers beyond: the folder's gate (`kernel/coq/cubesum7/gate.json`) requires Print Assumptions to be exactly
  "Closed under the global context", rechecks every module with coqchk -norec, and refuses three plants: two false
  statements and a list of remainders without 6, refused where the list is proved to hold every remainder (GATED,
  `cubesum7.CUBESUM7_Statement.CUBESUM7`)
- Grade: GATED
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
  computation's result is checked (GATED, `cubicclass.CUBICCLASS_Statement.CUBICCLASS`)
- Grade: GATED
- Proof again: never: a gate run is the proof checked on one machine, measured, not proved (row B003)

### B133 CUBICCLASS: the input class (the counts for primes up to 999)
- Claim: `cubicclass.CUBICCLASS_Statement.CUBICCLASS`
- Claimed in: `THEOREMS.md`
- Stop: COVER and SHIFT are stated for every prime p with p mod 3 = 1; TB 999 (Gauss's nine counts at shift 1, the
  rule for 2, and that L and M exist) is stated only for those primes up to 999, and the census only for 1 to 999;
  nothing is stated of a larger prime's counts
- Kind: input class
- Covers beyond: nothing in this tree; for a prime above 999 the counts are neither stated nor measured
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
  against the statement (GATED, `cubicacf.CUBICACF_Statement.CUBICACF`)
- Grade: GATED
- Proof again: never: a gate run is the proof checked on one machine, measured, not proved (row B003)

### B136 CUBICACF: the input class (primes up to 999)
- Claim: `cubicacf.CUBICACF_Statement.CUBICACF`
- Claimed in: `THEOREMS.md`
- Stop: CUBICACF is stated for the primes p up to 999 with p mod 3 = 1, where TB 999 gives Gauss's counts; it says
  nothing of a larger prime
- Kind: input class
- Covers beyond: nothing in this tree; for a prime above 999 the autocorrelation is neither stated nor measured
- Grade: NOT_MEASURED
- Proof again: later: a larger bound needs CUBICCLASS's counts at that bound; every prime needs Gauss's counts proved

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
- Claimed in: `THEOREMS.md`
- Stop: the statement is an implication: SINCOS32_CR_JOINED holds if the finite check CRQ_CLEAR of
  `kernel/coq/sincos32c/CRQ_Clear.v` holds; its proof passes through `sincos32c`'s SINCOS32_CR_OF_CLEAR, so it
  rests on CRQ_CLEAR exactly as that statement does, and no folder gate checks CRQ_CLEAR
- Kind: trust
- Covers beyond: what covers CRQ_CLEAR is row B119's: the long gate of `kernel/longgate/sincos32c/` and its hosted
  run (MEASURED, `kernel/records/sincos32c/hosted-1/verdict.txt`), whose slices coqchk's strict check has checked on
  one host only (NOT_MEASURED); the folder's gate (`kernel/coq/sincos32j/gate.json`) requires Print Assumptions
  to be exactly the tier's four axioms, so CRQ_CLEAR stays a hypothesis and is assumed nowhere (GATED,
  `sincos32j.SINCOS32_CR_Joined_Statement.SINCOS32_CR_JOINED_OF_CLEAR`)
- Grade: GATED, MEASURED, NOT_MEASURED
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
- Covers beyond: that Flocq's decoding is IEEE 754's is row B005's trust; the statement file
  (`kernel/coq/sincos32j/SINCOS32_CR_Joined_Statement.v`) says how RN32 is read and why every result J_VALUE
  speaks of is finite, read there by its authors only; that crqlc follows crql.h, and what compilers and devices
  compute from it, are rows B121 and B122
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
- Covers beyond: every binary32 datum, widened exactly, is in the class (ARGUED,
  `kernel/coq/hypot32c/HYPOT32C_Statement.v`, its header); nothing covers other pairs of finite binary64 inputs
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
- Claimed in: `THEOREMS.md`, `README.md`, `kernel/notes/LIMITATIONS.md`, `docs/GUARANTEES-LEDGER.md`,
  `docs/engineering/HYPOT32C.md`, `demo/nearest/README.md`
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
- Claimed in: `demo/nearest/README.md`, `docs/engineering/HYPOT32C.md`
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
