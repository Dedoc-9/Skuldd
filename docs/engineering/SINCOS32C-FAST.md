<!-- SPDX-License-Identifier: AGPL-3.0-only -->
# CRQF_FAST: the fast text for the sine and cosine in turns gives the same bits as the exact kernel

The conclusion of the work on `kernel/coq/sincos32c_fast`, written by the assistant on 2026-12-30 (UTC). It is read with
[SINCOS32C.md](SINCOS32C.md), on the kernel crq, and with `THEOREMS.md`, which lists what is proved and the folder
gate's verdict. Claims below carry a grade: PROVEN (a theorem, checked), MEASURED (a run produced it), READ (read in a
file), ARGUED (an inference), NOT_MEASURED.

**What it is for.** The kernel crq gives the sine and cosine of 2 pi x, x in turns, with every bit right. It takes the
same long steps for every input that reaches its series. `kernel/coq/sincos32c_fast/crqf.c` has two tiers: a short check
on 64-bit words that answers most inputs, and the exact kernel `crql.h` of `sincos32c` for the rest. Whoever uses it
needs to know that the short way changes no bit.

This page is about angles in turns. The sine and cosine in radians, `sin32c` and `cos32c`, are other functions with
another statement: for them it is measured, and not proved, that the results are the nearest ones
([RAISE32.md](RAISE32.md)).

## What is proved

`sincos32c_fast.CRQF_Fast_Statement.CRQF_FAST` is proved by `sincos32c_fast.Closed.sincos32c_fast_holds`, and
`kernel/coq/sincos32c_fast/Identity.v` types it by the statement, on exactly the four standard axioms of the `flocq4`
tier (PROVEN). Read the statement file, not this summary of it. It is about `crqfc`, a copy in Coq, made by hand, of the
C function `crqf_sincos`, with a guard at every step on a word of C. At every 32-bit pattern, without a condition:

- no guard fails: no step that is taken leaves its range, but for three low words that wrap on purpose and are written
  so in the copy;
- the two results are those of crq, bit for bit.

**That the results are the nearest numbers is another theorem.** `SINCOS32_CR_OF_CLEAR` of `sincos32c` says it of crq,
if the finite check CRQ_CLEAR holds, and the [long gate](../../kernel/longgate/sincos32c/README.md) proves this check
and, from it, `SINCOS32_CR` without a condition. Together: at every finite binary32 input x, `crqfc` gives the binary32
numbers nearest to sin(2 pi x) and cos(2 pi x), and 7FC00000 twice at every infinity and NaN. This step is ARGUED, by
putting an equal pair in the place of crq's: no theorem of this tree states the two together.

## The proof

The first tier takes the input apart and folds it as crq does. A row of a table names two series checks in 48 bits, one
for the sine and one for the cosine. A yes means that the true value is clear of every point halfway between two
binary32 numbers near it. The theorem that this check is sound was written for the long gate (`CRQ_Narrow.v`); this
folder holds copies of three files of the long gate, `CRQ_NDefs.v`, `CRQ_Check.v` and `CRQ_Narrow.v`, each with a
comment that names the original and its sha256; in the last one an import names this folder, too. New are the steps on
64-bit words and on pairs of them (`CRQF_Words.v`, `CRQF_HornerOk.v`), the table (`CRQF_Tables.v`), the C text's own
form of the check (`CRQF_ChkOk.v`, `CRQF_NsinOk.v`), and that a number between two halfway points rounds to the number
between them (`CRQF_Ties.v`). Where the first tier says no, `CRQL_LIMB` of `sincos32c` says that the exact text gives
crq's pair.

## The files

- `crqf_plan.inc` is the table that the C text includes. `crqf_plan_v.py` prints `CRQF_Plan.v` from it, and the folder's
  gate compares.
- `print_fast.py`, which the gate runs too, holds `crqf.c` and `crqf_plan.inc` to one sha256 each, those that the
  statement names. The script that made the table is not in this tree; what the proof needs of its numbers is proved.
- To compile `crqf.c`, give the compiler the folder `kernel/coq/sincos32c` as well: `crql.h` stands there.

## What was measured

On one x86-64 computer, outside this tree:

- `crqf.c`, compiled by two compilers, gave crq's two patterns at each of the 2^32 inputs, by one hash for each of 512
  parts, on 2026-11-29. The comments of `crqf.c` have changed since; its tokens have not.
- In that run the exact tier was needed at 1,461,748 of the 4,294,967,296 inputs, 0.034 of 100. The statement does not
  say how often.

## The gate

The folder's gate held 138 of 138 rows and refuses 11 planted copies (MEASURED on one host, in a container
with no network). `kernel/coq/PLANT-REASONS.tsv` gives the reason for each. Seven are stopped at a line of a proof,
among them a number of the table one unit too small, a comparison turned round, a carry lost, and the claim asked for
every whole number; one by the check of the names; and three, an admitted theorem, an axiom and a recursion without its
check, only by the reader of the assumptions. A refusal shows that the gate rejects the planted copy, not that the
copy's claim is false.

## What it does not show

- **That `crqfc` follows `crqf.c`.** That is READ, not proved. On 2026-12-30 a second reader, an agent of the authors'
  model family, turned the Coq copy into a Python program by a script and ran its first tier beside the compiled C text
  on 1,145,056 patterns; the authors ran the script again on 445,056: the same tier and the same two results at each
  (MEASURED outside this tree).
- `crqf_sincos_batch`, the function for many inputs, is not in the copy.
- That a compiler, a processor or a graphics card does what the C text says. `int` and `unsigned int` must have 32 bits.
- Anything about time, or about which tier answers where.

## Prior art

- **Two tiers are the usual way.** A. Ziv, "Fast evaluation of elementary mathematical functions with correctly rounded
  last bit" (ACM TOMS 17, 1991) starts with little precision and takes more only where a test on the result asks for it
  (REPORTED). CRlibm and CORE-MATH are built so; CORE-MATH has the binary32 `sinpif` and `cospif`
  ([SINCOS32C.md](SINCOS32C.md), "Prior art", READ).
- **Proofs of such texts exist.** F. de Dinechin, C. Lauter and G. Melquiond (arXiv:0801.0523) prove with Gappa the
  error bounds behind a correctly rounded logarithm; Gappa's proofs can be checked in Coq (READ, the abstract). In
  Lean 4, as-if and Mathri prove whole binary32 programs for sinpi and cospi correctly rounded
  ([SINCOS32C.md](SINCOS32C.md), "Prior art", READ).
- What is here: a fast tier in whole-number arithmetic only, and a Coq proof that it changes no bit of an exact kernel.
  Nothing here is claimed to be new.
