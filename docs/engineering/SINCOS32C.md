<!-- SPDX-License-Identifier: AGPL-3.0-only -->
# SINCOS32C: an integer turns kernel whose sine and cosine of 2 pi x are correctly rounded if a finite check holds

The conclusion of the work on `kernel/coq/sincos32c`, written by the assistant on 2026-12-07 (UTC) under the owner's
rulings CR-L4 (a), CR-L6 (a), SC-1 (a) and SC-2 (a) (adopted by their representation). It is read with `THEOREMS.md`,
which lists what is proved and the folder gate's verdict, and with `BOUNDARIES.md`, rows B119 to B123. Every claim
below carries its grade: PROVEN (a theorem, checked), MEASURED (a run produced it), READ (read in a file), ARGUED (an
inference), DECLARED (the authors' word), NOT_MEASURED.

## What is proved

Four statements, each in its own statement file of `kernel/coq/sincos32c`, are proved by the four theorems of
`kernel/coq/sincos32c/Closed.v`, which `kernel/coq/sincos32c/Identity.v` types by the four statements' own names, in
Coq 8.20.1 with Flocq 4.2.1, on exactly the four standard axioms that every closing theorem of `THEOREMS.md` rests on
(PROVEN; the gate's Print Assumptions row). Read the statement files, not this summary of them.

- `sincos32c.SINCOS32_CR_Statement.SINCOS32_CR_OF_CLEAR`: if the finite check CRQ_CLEAR holds, then SINCOS32_CR
  holds. SINCOS32_CR is four clauses about crq, the turns kernel written on Coq's whole numbers
  (`kernel/coq/sincos32c/CRQ_Kernel.v`), read as two functions on 32-bit patterns: every pattern gives two patterns;
  at every finite input each result is the finite pattern whose value is strictly nearer to sin(2 pi x), or to
  cos(2 pi x), than every finite pattern of a different value; a sine that is a zero has the input's sign bit and a
  cosine that is a zero is +0; every infinity and NaN gives the pattern 7FC00000 twice.

      Definition SINCOS32_CR : Prop := CRQ_RANGE /\ CRQ_NEAREST /\ CRQ_ZERO /\ CRQ_NONFINITE.
      Definition SINCOS32_CR_OF_CLEAR : Prop := CRQ_CLEAR -> SINCOS32_CR.

- `sincos32c.CRQ_NoWrap_Statement.CRQ_NOWRAP`: at every 32-bit pattern crqc, a Coq transcription of the C prototype
  crq.h (128-bit words) with a guard at every unsigned step that could leave its machine word, passes every guard and
  returns crq's pair; signed arithmetic on the small exponents is not guarded, except where a value is turned into an
  unsigned word or used as a shift count, as the statement's header says.
- `sincos32c.CRQL_Limb_Statement.CRQL_LIMB`: at every 32-bit pattern crqlc, a Coq transcription of the limb build
  `kernel/coq/sincos32c/crql.h` (every 128-bit word as eight 16-bit limbs in 32-bit unsigned words) with a guard at
  every 32-bit sum, product, difference and shift, passes every guard and returns crq's pair.
- `sincos32c.CRQ_Value_Statement.CRQ_VALUE_FLOCQ`: at every finite pattern, the value SINCOS32_CR reads a pattern
  by is the value Flocq's binary32 decoding gives it, through the functions bits32's statement uses.

Their status is **candidate**: proved, and not yet read by the owner as approved (`THEOREMS.md`). A proof shows that
the statements follow; it does not show that they are the right ones.

## Where CRQ_CLEAR is checked

CRQ_CLEAR (`kernel/coq/sincos32c/CRQ_Clear.v`) says that for every folded argument of a turn in three stated ranges
the true sine and cosine lie strictly between the two ties around one binary32 value, with a stated margin. It is a
finite computation over about 1.7 x 10^8 numerators, too long for the CI run on every push and pull request. It is
checked by the long gate of `kernel/longgate/sincos32c/` (ruling CR-L4 (a)): a generator writes 160 slices and their
assembly, the list of their sha256 lands beside it, and the slices are compiled in the pinned image. Its run of
2026-11-29 held on one host (MEASURED; its README gives the console's sha256 and what the run does not show). The
hosted long gate, `.github/workflows/longgate-sincos32c.yml`, compiles the same tree on GitHub's hosted runners in
CI's image, in 20 parts and an assembly, when it is started by hand on main: its run 49503315928 on main dabd37fa of
2026-12-15 held, "LONG GATE SPLIT HELD: 13 of 13 rows" (MEASURED; its verdict, the assembly's console and its
toolchain record are under `kernel/records/sincos32c/hosted-1/`). No CI run on a push or a pull request checks
CRQ_CLEAR. Each slice's check is closed by Coq's virtual machine; every slice was re-checked without it by coqchk in
the strict series a1-strict-1 of 2026-12-07 to 2026-12-09 UTC, on one host only (MEASURED: STRICT-SERIES PASS 5 of 5
over 180 modules; rulings LG-1 (c) and SC-2 (a)). So SINCOS32_CR itself rests on a proved implication, gated in CI,
and a finite check, compiled on the authors' host in the pinned image and on GitHub's hosted runners in CI's image,
and re-checked by coqchk on the authors' host only: `BOUNDARIES.md` rows B119 and B120.

## The proof

The proof files follow a plan of lemmas L0 to L11 (READ: each file's header). L0 to L3 read the patterns, round a
whole-number result to a pattern and fold the input to an argument in (0, 1/8] of a turn; L4 and L5 bound the two
series and their Horner evaluation on whole numbers, with pi / 2 between two stated fractions; L6 bounds the
kernel's two numbers against the true sine and cosine; L8 joins them under CRQ_CLEAR and closes
SINCOS32_CR_OF_CLEAR (`kernel/coq/sincos32c/CRQ_Main.v`). L10 proves CRQ_NOWRAP (`CRQ_NoWrap.v`), and L11, in
`CRQL_Words.v`, `CRQL_Ops.v` and `CRQL_Limb.v`, proves CRQL_LIMB by showing that the limb kernel returns whatever the
guarded 128-bit kernel returns. `CRQ_Value.v` proves CRQ_VALUE_FLOCQ. `CRQ_Pi.v` and `CRQ_Series.v` say that they
were generated by scripts that are not in this tree; Coq checks them as it checks every other file, so how they were
written is not trusted (ARGUED).

## The gate

The folder's gate refuses ten plants (MEASURED, on one host; its run is named in `THEOREMS.md`), written with its
`gate.json` by `kernel/coq/sincos32c/plants/make_plants.py` from one table, each with what it shows and how its
claim was judged: CRQ_CLEAR with half its margin (true, ARGUED: a weaker premise; refused because the proof no
longer fits); CRQ_NEAREST over every pattern instead of every finite one, CRQ_NOWRAP over integers up to 2^33 and
the limb subtraction off by one in its borrow (each false, Coq-refuted outside this tree on stated samples); value32
reading a subnormal pattern at twice its value (exponent -148 for -149), and CRQ_VALUE_FLOCQ with Flocq's value
negated (false, ARGUED); a lemma admitted; that lemma as an axiom; another statement under one of the four names;
and a proof from a recursion whose termination check is switched off. The gate also checks that `gate.json` and the plant files are
what `make_plants.py` prints, and that `CRQ_Consts.v`, `crql_consts.inc` and `crql.h` are what
`kernel/coq/sincos32c/mk_consts.py` prints (the last pinned by its sha256: `mk_consts.py` prints it only if the file
has the sha256 of crql.h's third version). A refusal shows that the gate rejects the planted file, not that the
plant's claim is false.

## The C and HLSL text

`kernel/coq/sincos32c/crql.h` is crq's limb build: unsigned 32-bit integers only, no floating-point operation, no
division and no intrinsic, one text that clang compiles as C and DXC as HLSL. That it computes crq is proved of its
transcription crqlc (CRQL_LIMB); that crqlc follows its text line by line is read, not proved (ARGUED,
`BOUNDARIES.md` row B121). Its builds, of its second version and again of this third one, were compared with crq.h's
table at all 2^32 inputs on one host, as C and on one hardware adapter and the software rasterizer as HLSL, equal at
every input (MEASURED, row B122, which names each console by sha256).
`kernel/coq/sincos32c/NOTE-crql-2026-12-07.md` says what crql.h's header and its constants file's record no longer
say right, without changing their bytes.

## What it does not show

- That CRQ_CLEAR holds, as a theorem checked on every push or pull request, or by coqchk on more than one host: the
  hosted long gate runs only when started by hand, and coqchk's strict check has run on one host (see above).
- Anything about a compiler, a shader compiler, a driver or a device, beyond the comparisons measured on one host.
- That crq.h, the 128-bit C prototype that CRQ_NOWRAP is about, is in this tree: it is not (ruling SC-1 (a)).
- The statement joining SINCOS32_CR and Flocq's reading of binary32 into one: it does not land with this folder
  (ruling SC-1 (a)); CRQ_VALUE_FLOCQ is its tie, and the joined form is ARGUED (row B123).
- Floating-point exception flags, rounding modes other than to nearest, and speed.
- Any relation to the turns law's kernel (`THEOREMS.md`, stated, not proven in this tree): crq is a new function
  beside it. Their C programs, crq.h and the law's kernel, differ on all 2^32 inputs at 762 sine and 14,556 cosine
  results, each a neighbour (MEASURED in the authors' workspace on 2026-11-27, in two runs not in this tree: crq.h
  equals CORE-MATH at every finite input and differs from the law at those counts, console sha256
  6f750b20efbd09a352a387aa5b8ce27223fea18b0930be90f47c6d522c36970c; the law and CORE-MATH differ at the same counts,
  each a pattern of the same sign one apart, console sha256
  34d911772f472adaf1e1dab64c16aefe727a555475f1fcf9a49b51039fdc6bc9).

## Prior art

- CORE-MATH (Inria) gives correctly rounded binary32 functions in every rounding mode, among them sinpif and
  cospif, checked exhaustively (DECLARED: the project's description, as `docs/paper/SYSTEM-GUARANTEES.md` section on
  prior art reports it). crq.h, the 128-bit prototype, was compared with CORE-MATH's cr_sinpif and cr_cospif at 2x,
  since sin(2 pi x) is sinpi(2x): equal at every finite binary32 input, and 7FC00000 at every non-finite one
  (MEASURED in the authors' workspace on 2026-11-27, console sha256
  6f750b20efbd09a352a387aa5b8ce27223fea18b0930be90f47c6d522c36970c; it does not show that either is right).
- RLIBM-32 (Rutgers, PLDI 2021) generates polynomials that give the correctly rounded binary32 result on every
  input, for round to nearest, and lists sinpi and cospi; LLVM's libc marks the functions it rounds correctly in all
  four modes and tests them exhaustively (READ by reviewing agents of the authors' model family from the projects'
  pages; not read here).
- What this adds to them: a kernel in integer arithmetic only, one text for C and HLSL, whose rounding is proved in
  Coq to be correct at every input given a finite check, and whose integer steps are proved not to leave their words.
  The finite check itself is measured, as exhaustive testing is for the work above.
