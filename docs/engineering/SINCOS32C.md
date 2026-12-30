<!-- SPDX-License-Identifier: AGPL-3.0-only -->
# SINCOS32C: an integer turns kernel whose sine and cosine of 2 pi x are correctly rounded if a finite check holds

The conclusion of the work on `kernel/coq/sincos32c`, written by the assistant on 2026-12-07 (UTC) under the owner's
rulings CR-L4 (a), CR-L6 (a), SC-1 (a) and SC-2 (a) (adopted by their representation). It is read with `THEOREMS.md`,
which lists what is proved and the folder gate's verdict, and with `BOUNDARIES.md`, which says where each proof stops.
The grades used below: PROVEN (a theorem, checked), MEASURED (a run produced it), READ (read in a file), ARGUED (an
inference), DECLARED (the authors' word), NOT_MEASURED.

## What is proved

Four statements, each in its own statement file of `kernel/coq/sincos32c`, are proved by the four theorems of
`kernel/coq/sincos32c/Closed.v`, which `kernel/coq/sincos32c/Identity.v` types by the four statements' own names, in
Coq 8.20.1 with Flocq 4.2.1, on no axiom beyond the four of the `flocq4` tier (`THEOREMS.md`) (PROVEN; the gate's
Print Assumptions row). Read the statement files, not this summary of them.

- `sincos32c.SINCOS32_CR_Statement.SINCOS32_CR_OF_CLEAR`: if the finite check CRQ_CLEAR holds, then SINCOS32_CR
  holds. SINCOS32_CR is four clauses about crq, a function on Coq's whole numbers (`kernel/coq/sincos32c/CRQ_Kernel.v`;
  not the kernel of `sincos32`), read as two functions on 32-bit patterns: every pattern gives two patterns;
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
  `kernel/coq/sincos32c/crql.h` (every 128-bit word as eight 16-bit limbs in 32-bit unsigned words; made from its second
  version; the third, in this tree, gives the same preprocessed tokens: `BOUNDARIES.md`, row B121) with a guard at every
  step that could leave its word or shift by 32 or more, passes every guard and returns crq's pair.
- `sincos32c.CRQ_Value_Statement.CRQ_VALUE_FLOCQ`: at every finite pattern, the value SINCOS32_CR reads a pattern
  by is the value Flocq's binary32 decoding gives it, through the functions bits32's statement uses.

Their status is in `README.md`, under Proved. A proof shows that the statements follow; it does not show that they are
the right ones.

## Where CRQ_CLEAR is checked

CRQ_CLEAR (`kernel/coq/sincos32c/CRQ_Clear.v`) says that for every folded argument of a turn in three stated ranges
the true sine and the true cosine each lie strictly between the two ties around one binary32 value, each with its stated
margin. A theorem brings it down to a finite computation over about 1.7 x 10^8 numerators, too long for the CI run on
every push and pull request. The long gate of `kernel/longgate/sincos32c/` checks it instead: a generator writes 160
slices and their assembly, the list of their sha256 lands beside it, and Coq compiles them.
`kernel/longgate/sincos32c/README.md` says where and how often CRQ_CLEAR was checked. No CI run on a push or a pull
request checks it.

So SINCOS32_CR itself rests on two things: a proved implication, gated in CI, and a finite check that Coq accepted in
the long gate (`BOUNDARIES.md`, rows B119 and B120). The long gate's assembly puts the two together: its last theorem
is `SINCOS32_CR_proved : SINCOS32_CR`, with no condition.

## The proof

The proof files follow a plan of lemmas L0 to L11 (READ: the headers; L7 is the long gate's, none names L9). L0 to L3
read the patterns, round a
whole-number result to a pattern and fold the input to an argument in (0, 1/8] of a turn; L4 and L5 bound the two
series and their Horner evaluation on whole numbers, with pi / 2 between two stated fractions; L6 bounds the
kernel's two numbers against the true sine and cosine; L8 joins them under CRQ_CLEAR and closes
SINCOS32_CR_OF_CLEAR (`kernel/coq/sincos32c/CRQ_Main.v`). L10 proves CRQ_NOWRAP (`CRQ_NoWrap.v`), and L11, in
`CRQL_Words.v`, `CRQL_Ops.v` and `CRQL_Limb.v`, proves CRQL_LIMB by showing that the limb kernel returns whatever the
guarded 128-bit kernel returns. `CRQ_Value.v` proves CRQ_VALUE_FLOCQ. Several headers (`CRQ_Pi.v`, `CRQ_Series.v`,
`CRQ_FoldInt.v` and others) say that a script that is not in this tree wrote or ported the file; Coq checks them as it
checks every other file, so how they were written is not trusted (ARGUED).

## The gate

The folder's gate refuses its plants, deliberately changed copies (MEASURED; `THEOREMS.md` names the run on the authors'
host). `kernel/coq/sincos32c/plants/make_plants.py` writes them and `gate.json` from one table, each with how its
claim was judged: CRQ_CLEAR with half the margin it asks of the sine (true, ARGUED: the long gate checked CRQ_CLEAR, so
SINCOS32_CR holds from any premise; the proof no longer fits); CRQ_NEAREST over every pattern instead of every finite
one, CRQ_NOWRAP over integers up to 2^33 and the limb subtraction off by one in its borrow (each false, Coq-refuted
outside this tree on stated samples); value32 reading a subnormal pattern at twice its value (exponent -148 for -149),
and CRQ_VALUE_FLOCQ with Flocq's value negated (false, ARGUED); a lemma admitted; that lemma as an axiom; another
statement under one of the four names; and a proof from a recursion whose termination check is switched off. The gate
also checks that `gate.json` and the plant files are what `make_plants.py` prints, and that `CRQ_Consts.v`,
`crql_consts.inc` and `crql.h` are what `kernel/coq/sincos32c/mk_consts.py` prints (the last pinned by its sha256:
`mk_consts.py` prints it only if the file has the sha256 of crql.h's third version). A refusal shows that the gate
rejects the planted file, not that the plant's claim is false.

## The C and HLSL text

`kernel/coq/sincos32c/crql.h` is crq's limb build: unsigned 32-bit integers only, no floating-point operation, no
division and no intrinsic, one text that clang compiles as C and DXC as HLSL. That it computes crq is proved of its
transcription crqlc (CRQL_LIMB); that crqlc follows its text line by line is read, not proved (ARGUED,
`BOUNDARIES.md` row B121). Its builds, of its second version and again of this third one, were compared with crq.h's
table at all 2^32 inputs on one host, as C and on one hardware adapter and the software rasterizer as HLSL, equal at
every input (MEASURED, row B122, which names each console by sha256).
[USING-CRQL.md](../USING-CRQL.md) says how to use the file in a program of your own.
`kernel/coq/sincos32c/NOTE-crql-2026-12-07.md` says what crql.h's header and its constants file's record no longer
say right, without changing their bytes.
`kernel/coq/sincos32c/NOTE-crql-2026-12-24.md` says what a program that includes crql.h has to know: `unsigned int`
must have 32 bits, four macros stay behind, the argument is the bits and not the number, and an older shader compiler
needs one option.

## The DXIL gate of the kernel's shader

`demo/dxsincos32c/` holds a gate for crql.h compiled as a compute shader, in the manner of `demo/dxsqrt32/`:
`gate_crql.py`, four shaders and two pinned operation lists. A row of the gate compiles one shader with DXC at -O0 (one
row, which must be refused, at -Od), reads the listing of the exact blob and refuses it unless its one function passes
every rule and the count of each operation equals the shader's pinned list. The rules refuse: a compile error or
warning; a listing with more than one function; a division or a remainder; a floating-point type, conversion or
fast-math flag; the flags nsw, nuw and exact; an intrinsic outside the four the wrapper needs; a shift amount that is
neither a constant from 0 to 31 nor masked to 31; a variable index outside the two constant tables; an integer type
other than i1, i8 and i32; an undef value, except in the three value operands that the store call's write mask leaves
out; the DisableOptimizations bit; and a container whose validator digest is zeroed or a bypass. A lint refuses a
function of crql.h without the `crql_` prefix. The gate reads `kernel/coq/sincos32c/crql.h` in place and changes no file
of `kernel/`.

Dated line, 2026-12-25: the counts do not see a changed constant, a changed word of the tables or swapped results. So
the check also compares the kernel shader's blob with the sha256 below when DXC is release 1.8.2502.11, and says in its
verdict line when it did not. A `crql.h` or `crql_consts.inc` beside the shaders that is not the kernel's is refused,
because DXC would take such a `crql.h`, and a `crql_consts.inc` along with it. The lint also finds a function that is
defined without FN, and fails when it finds none; each row that expects a refusal names the rule it is for. The
self-test has a plant for each new refusal but one, a control refused by another rule than its own: it held 18 of 18
rows and the check 6 of 6, PASS, with the same blob (MEASURED on one host with that release).

On one host, with DXC 1.8.2502.11, in one run of 2026-12-19 UTC (MEASURED; console sha256
2723499d3b55ad6d54b486b53f58d3d18900bfeeb0be708ebc2961ff2119404a, kept outside this tree; `BOUNDARIES.md` row
B141):

- the self-test held 14 of 14 rows: the kernel shader passes every rule, its container's digest passes and the lint
  is clean; and eleven plants are refused, each by its rule: six changes to the kernel's listing (an unmasked shift
  amount, the DisableOptimizations bit, a nuw flag, a variable index into a local array, a 64-bit multiply, an undef
  operand of an add), two control shaders (a division, a floating-point square root), a zeroed digest, a bypass
  digest, and a function without the prefix added to a copy of the kernel text;
- the check held 6 of 6 rows, PASS: the kernel shader is accepted against its pinned list of 7,662 operations, and
  a copy with one result bit flipped against its own list of 7,670; that copy against the kernel's list, the two
  control shaders and the kernel shader compiled at -Od are refused (in that run any refusal met these four rows: the
  self-test, not they, tested the rules);
- the kernel shader's blob has the sha256 ac3049fe2b9e7876e13a41566e0c77a2839592f78565c119d912a4f177b2a464.

<details>
<summary>How the shaders and pins relate to those of the authors' workspace</summary>

The authors' workspace's list of device runs names a blob of the kernel shader's sha256 for a verify run on a hardware
adapter and for one on the software rasterizer (READ there on 2026-12-19; the list is not in this tree, and which of row
B122's runs it names was not traced).
The two pinned lists are the ones the authors' workspace pinned on 2026-11-28 with the same release of DXC, byte
for byte (READ: the workspace's pin record, which gives the kernel shader's blob and the plant's the sha256 this
run measured; the record is not in this tree). The four shaders differ from the workspace's in their comments and
in the path of their include line, and the blobs of this run's six rows have the sha256 that the workspace's
shaders compiled to earlier on the same day (MEASURED; they were predicted before the gate first ran on these
shaders).

</details>

What the gate does not show:

- Anything on a device or a driver: it dispatches nothing. The device runs of crql.h are row B122's, and this
  section adds none. Latency on a device is NOT_MEASURED.
- Anything about another release of DXC, or about the driver's compiler that turns DXIL into machine code.
- That its rules are complete, or that each refuses all it is meant to. They read the listing line by line with
  patterns; they are not a model of DXIL. A plant shows that a rule can refuse one form, not every form. Eight of
  the refusals above have no plant in its self-test: a compile error or warning, the flags nsw and exact, a
  fast-math flag, an intrinsic outside the four, a constant shift amount outside 0 to 31, a second function, and an
  undef in the store call where the rule forbids it. All but the first were probed on changed copies of the
  listing, outside this tree, in the same run, and each probe was refused (MEASURED, the same console); this tree
  does not repeat those probes. Four more have no plant either: a file without the DXBC mark, a listing with no main
  body, one with no entry-point flags, and a missing pinned list; nor has a remainder or a floating-point conversion,
  which the rules with a planted division and a planted floating-point type refuse too. It has no rule on the
  operations' order, on their operands and constants (but for shift amounts, indices and undef), on the values of the
  two constant tables, or on compare predicates (the pinned lists count icmp without its predicate).
- That the kernel text is the file it names: the gate's header names crql.h by its sha256 and the gate does not
  compare it. The folder gate of `kernel/coq/sincos32c` pins crql.h.
- A check on every push or pull request: no CI run compiles a shader; the gate runs where DXC is installed.

Nearest prior work: the gate of the square-root kernels, `demo/dxsqrt32/gate2.py`, for which
`docs/engineering/DXSQRT32.md` lists no prior work. This gate keeps that gate's rules, except that it allows no
floating-point operation and no intrinsic of the kernel's own, and it adds four refusals: a variable index outside the
constant tables and a second function, both from the gate the authors' workspace ran on this kernel, and, added with
this folder, an integer type other than i1, i8 and i32 and an undef value. DXC's own document on DXIL lists i1, i8, i16,
i32 and i64 as DXIL's integer types (READ on 2026-12-19 by a reviewing agent of the authors' model family, from the
project's `DXIL.rst`), so the gate's rule is narrower than the format's.

## What it does not show

- That CRQ_CLEAR holds, as a theorem checked on every push or pull request (see above).
- Anything about a compiler, a shader compiler, a driver or a device, beyond the comparisons measured on one host.
- That crq.h, the 128-bit C prototype that crqc transcribes, is in this tree: it is not (ruling SC-1 (a)).
- The statement joining SINCOS32_CR and Flocq's reading of binary32 into one: `kernel/coq/sincos32j` proves it, if
  CRQ_CLEAR holds (`BOUNDARIES.md`, row B123).
- Floating-point exception flags, rounding modes other than to nearest, and speed.
- Any relation to the turns law's kernel (`THEOREMS.md`, stated, not proven in this tree): crq is a new function
  beside it. Compared at all 2^32 inputs, their C programs, crq.h and the law's kernel, differ at 762 sine and 14,556
  cosine results, each time by one pattern (MEASURED in the authors' workspace on 2026-11-27, in two runs not in this
  tree, consoles sha256 6f750b20efbd09a352a387aa5b8ce27223fea18b0930be90f47c6d522c36970c and
  34d911772f472adaf1e1dab64c16aefe727a555475f1fcf9a49b51039fdc6bc9).

## Prior art

- CORE-MATH (Inria) gives correctly rounded binary32 functions in every rounding mode, among them sinpif and cospif
  (A. Sibidanov, 2022, in binary64 arithmetic), checked exhaustively in all four modes (DECLARED by the project; READ on
  2026-12-24: README and both files, in a mirror at commit bc80b31c). crq.h, the 128-bit prototype, was compared with
  CORE-MATH's cr_sinpif and cr_cospif at 2x, since sin(2 pi x) is sinpi(2x): equal at every input of size below 2^127
  (from there on 2x is no finite binary32 number), and 7FC00000 at every non-finite one
  (MEASURED in the authors' workspace on 2026-11-27, console sha256
  6f750b20efbd09a352a387aa5b8ce27223fea18b0930be90f47c6d522c36970c; it does not show that either is right).
- RLIBM-32 (J. P. Lim and S. Nagarakatte, Rutgers, PLDI 2021) generates polynomials that give the correctly rounded
  binary32 result on every input, for round to nearest, sinpi and cospi among them; RLIBM-ALL (the same authors, POPL
  2022) has both in all five rounding modes. LLVM's libc marks its sinpif and cospif (2024) as correctly rounded in all
  four modes and has an exhaustive test for each (READ on 2026-12-24: arXiv:2104.04043 and arXiv:2108.06756;
  llvm-project at commit 2ebd4011).
- **Machine-checked proofs exist**, in Lean 4. A proved binary32 sinpi, taken at 2x, gives this page's sine at every
  input of size below 2^127; the cosine likewise. READ on 2026-12-24, statements and code, at commits f03c0914,
  0e84c72b, fdbbf094 and 6dd14f64; none was run here.
  - as-if (github.com/phongndo/as-if, `sinpif_correct` and `cospif_correct`, 2026-12-22) proves every finite binary32
    input, to nearest, with no separate finite check. These two theorems are about definitions that a tool makes from
    its C header, which uses binary32 and integer arithmetic only. The project also ran that code and its ports at all
    2^32 inputs on two processors and two GPUs, with one digest for each function (a test). By 2026-12-25 it proves both
    functions for the machine code of one build for x86-64 and of one for AArch64 as well, over models of the two
    processors' instructions that are written by hand (READ on 2026-12-25, commit ce011d48).
  - Mathri (github.com/lifthrasiir/mathri, `sinpif_spec` and `cospif_spec`; to nearest since 2026-12-07) proves every
    rounding mode and prints its C, in binary64 arithmetic, from the proved programs. Its lists of hard cases are
    assumed in the default build and proved in an optional one.
  - FloatLib (arXiv:2609.19352, `Function.apply_roundsTo`; to nearest since 2026-11-18) proves every IEEE binary format
    and every rounding direction, for a search with growing precision.
  - Azurite (github.com/mhogrefe/azurite, `sinWithPeriodPrecRound_eq` and `cosWithPeriodPrecRound_eq`, 2026-11-10)
    proves the sine and cosine of 2 pi x / u, so of turns at u = 1, at any precision, for floats without a bound on the
    exponent.
- Older: CRlibm (F. de Dinechin, S. Chevillard and C. Lauter, ENS Lyon, 2006) has sinpi and cospi in binary64,
  correctly rounded in four modes, with a proof on paper and parts of it in Gappa. GNU MPFR 4.2 has `mpfr_sinu` and
  `mpfr_cosu`, the sine and cosine of 2 pi x / u, correctly rounded at any precision (READ on 2026-12-24: CRlibm's
  `trigpi.c` and its chapter, in a mirror at commit eb306379; MPFR's manual, 4.2.2).
- What differs here: a fixed kernel in integer arithmetic only, with one text for C and HLSL. Two things are proved in
  Coq: the kernel, as a function on whole numbers, rounds correctly at every finite input if a finite check holds; and
  a transcription of the text returns the same results without leaving its 32-bit words. That the transcription follows
  the text is read, not proved. The finite check is not a numerical test: Coq accepted it as a theorem in the long
  gate. Nothing here is claimed to be new.
