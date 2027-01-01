<!-- SPDX-License-Identifier: AGPL-3.0-only -->
# BASIC32: plus, minus, times, divide and the root on every 32-bit pattern

The conclusion of the work on `kernel/coq/basic32`, written by the assistant on 2026-12-31 (UTC). It is read with
`THEOREMS.md`, which lists what is proved and the folder gate's verdict. Claims below carry a grade: PROVEN (a
theorem, checked), MEASURED (a run produced it), READ (read in a file), ARGUED (an inference), REPORTED (said by a
source, not checked), NOT_MEASURED.

**What it is for.** The theorems of `sf64` say that whole-number steps give what Flocq's operations give, for every
format within their limits. Who calls such steps holds 32 bits and asks something simpler: which 32 bits come back?
`every32` answers that for the functions, from the root to sine and cosine. This folder answers it for the operations
that every program uses: plus, minus, times, divide, the root, comparison, the sign, the size, and the steps between
32 and 64 bits. No new text is introduced; the steps are those of `sf64` and `sf64f`.

## What is proved

The statement `basic32.BASIC32_Statement.BASIC32` is proved by `basic32.Closed.basic32`;
`kernel/coq/basic32/Identity.v` has Coq check that the theorem is exactly this statement, on the four axioms that the
tier allows (PROVEN; they are named below). Read the statement file, not this summary of it.

| Operation | On every pattern | Its part of the statement |
|---|---|---|
| plus, minus, times, divide | **correct**: the true value of the two finite numbers (the divisor not zero), rounded once to nearest, ties to even; from 2^128 - 2^103 on in size the infinity | `BA_PLUS`, `BA_MINUS`, `BA_TIMES`, `BA_DIVIDE` |
| the root | **correct** for every finite number that is not below zero, and the same 32 bits as `sqrt32` of `every32` on every pattern | `BA_ROOT` |
| comparison | **exact**: before, level, after, or not to be ordered because of a NaN | `BA_COMPARE` |
| sign, size | **exact**: one bit is changed or cleared, every other bit is kept, also of a NaN | `BA_SIGN`, `BA_SIZE` |
| from 32 to 64 bits | **exact**: the same number with its sign | `BA_TO64` |
| from 64 to 32 bits | **correct**; and from 32 bits to 64 and back gives the same pattern, if it is no NaN | `BA_TO32`, `BA_BACK` |

Zeros, infinities and NaN are each stated, with the sign of every zero. Where a NaN comes back it is always the same
one, 7FC00000 or, in 64 bits, 7FF8000000000000; only sign and size keep the bits of the NaN that goes in.

**The answer and the rest.** The last part, `BA_PAIR`, is an equation with nothing rounded in it, for five operations.
Here q is the answer and t one more finite binary32 number, the rest. Each line holds only under its own conditions:

| | The equation | Where it is said |
|---|---|---|
| plus | a + b = q + t | a, b and the answer finite |
| minus | a - b = q + t | a, b and the answer finite |
| times | a b = q + t | a, b and the answer finite; a b is zero or at least 2^-102 in size |
| divide | a = q b + t | a, b and the answer finite; b is not zero; a is zero or at least 2^-102 in size |
| root | a = q q + t | a finite and not below zero; a is zero or at least 2^-102 |

Only for the first three do the two numbers make up the true value. The part says that such a t exists. It does not
say that only one pattern will do: where the rest is nothing, both zeros do. It does not say how t is computed, and no
text of this folder gives it.

Its status is **candidate**: proved, and not yet read by the owner as approved (`THEOREMS.md`).

## The axioms

`ClassicalDedekindReals.sig_not_dec`, `ClassicalDedekindReals.sig_forall_dec`,
`FunctionalExtensionality.functional_extensionality_dep` and `Classical_Prop.classic`: axioms that Coq's standard
library declares. The real numbers used here bring in the first three together (`sqrt` rests on all three, plus and
times on the second alone), and Flocq's rounding the fourth as well (its `mag`, the size of a number as a power of
two, rests on all four). [README.md](../../README.md) says more under "Prior art". The gate refuses any other axiom.

The statement has 13 parts. Asked part by part (`Print Assumptions` in Coq 8.20.1, MEASURED):

| | Axioms |
|---|---|
| each of the 13 parts, as proved here | all four |
| the words of 12 of them, before any proof | all four |
| the words of the part on widths, `BA_WORDS`, which speaks of patterns alone | none |
| the whole-number steps of all ten operations | none |

So the ten definitions of steps can be computed in Coq without an axiom. What is said here about their true values
uses the four. Not shown: that another wording or another proof would not need fewer; and nothing here is about a
printed or compiled program.

## The proof

Plus, minus, times, divide and the root are first brought back to Flocq's operations of those names on the numbers of
the patterns, by the theorems of `sf64`. Flocq's theorems for them then say what a finite answer is and when it is an
infinity. Comparison, sign, size and the steps between the widths are brought back in the same way, by the theorems of
`sf64` for them. The words of the statement, `right32` and the others, are those of `every32`, so that both folders
mean the same by "right".

For the rest of a sum, a difference and a product, Flocq's theorems on their errors are used; for divide and the root
the folder has its own proof (`Cores.v`). All of these are first proved for real numbers without the upper limit, and
the limit is put back by the size of the answer.

## The gate

The folder's gate held 699 rows and refuses 42 planted copies (MEASURED on one host, in a container with
no network): among them the wrong zero of a sum, two infinities the other way round, a constant moved by one, a border
at 2^-103 in place of 2^-102, minus run with the steps of plus, a premise left out, an admitted theorem and an axiom.
Each is listed with its reason in `kernel/coq/PLANT-REASONS.tsv`. A refusal shows that the gate rejects the planted
copy, not that the copy's claim is false.

## What it does not show

- **How the rest is computed.**
- **That the border cannot be lower.** That 2^-102 is high enough is proved: it is a condition of `BA_PAIR`. That a
  lower one fails is worked out in whole numbers, not in Coq. The last number below 2^-102 is (2^24 - 1) 2^-126, and
  the rest of its root is (2^24 - 1) 2^-150, which is no binary32 number, so for the root the border cannot be lower.
  For times and divide a border of 2^-103 would be too low: (2^24 - 1) 2^-75 times itself leaves 2^-150, and 2^-103
  over 2 - 2^-23 leaves 2^-150 - 2^-127.
- That a C text, a compiler, a processor or a graphics card does what the steps do. For the 64-bit steps `sf64c` has a
  printed C text; for these 32-bit operations no text is printed in this folder.
- That this is IEEE 754: it is read so, and which NaN comes back is this folder's own choice within what the standard
  leaves open (READ).
- Exception flags, signalling NaNs, NaN payloads other than under sign and size, and any rounding but to nearest, ties
  to even.
- a b + c in one rounding.
- Anything about time.

## Prior art

- **Correctly rounded plus, minus, times, divide and root** are what IEEE 754 asks for, and processors give them.
  Software texts for them are old: J. Hauser's SoftFloat, GCC's soft-fp, LLVM's compiler-rt. They are implementations,
  not proofs; which version of them passed which tests was not looked at.
- **By machine-checked proof**, before and more widely: Flocq (S. Boldo, G. Melquiond) proves its own operations right
  for every binary format, and this folder rests on them; CompCert uses them for C. FloatLib (Lean 4) has proved
  implementations of most of IEEE 754, says itself that full conformance is not proved, and is tested with Berkeley
  TestFloat and against MPFR (READ in its README and its page on tests). ARCH HDL, a hardware language of 2026 (arXiv
  2607.23715), has 32-bit times and a b + c proved right in Lean, and its other operations checked against a model of
  the standard for solvers, over all inputs (REPORTED, from summaries).
- **The rest of an operation as one more number of the format**: long known. S. Boldo and M. Daumas (2003, doi
  10.1109/ARITH.2003.1207663) proved in Coq when it is one for all five operations, small numbers included (REPORTED,
  from the abstract). Their conditions were not compared with the table above. Flocq has such theorems, and those for
  the sum and the product are used here, for the difference too.
- What is here: the statement for 32-bit patterns, with every zero, infinity and NaN, in the same words as the
  functions of `every32`, for steps on whole numbers. That is no claim to be the first.