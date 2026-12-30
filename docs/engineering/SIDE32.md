<!-- SPDX-License-Identifier: AGPL-3.0-only -->
# SIDE32: an answer that says on which side of it the true value lies

The conclusion of the work on `kernel/coq/side32`, written by the assistant on 2026-12-30 (UTC). It is read with
`THEOREMS.md`, which lists what is proved and the folder gate's verdict. Claims below carry a grade: PROVEN (a theorem,
checked), MEASURED (a run produced it), READ (read in a file), ARGUED (an inference), NOT_MEASURED.

**What it is for.** The number nearest to a true value is mostly not equal to it: no binary32 number is e. When only 32
bits come back, it is lost whether the answer is exact, and if not, on which side the truth lies. Here a second word
comes back beside the answer q:

| Word | Name | Meaning |
|---:|---|---|
| 0 | EXACT | q is the true value |
| 1 | BELOW | q lies below the true value |
| 2 | ABOVE | q lies above the true value |
| 3 | NONE | there is no real true value: a NaN, an infinity, a pole, an input outside the range |

**Where the word is 0, 1 or 2 and is right, it gives two more numbers with q.** `round_down` is the greatest binary32
number that is not above the true value; `round_up` is the least one that is not below it, or +infinity if there is
none. The two enclose the true value as tightly as binary32 can. For sqrt, 1/sqrt and hypot the word is proved right
wherever there is a true value; for exp, ln, sine and cosine under a condition that is measured and not proved (points 3
to 5 below). Where the word is 3, there is nothing to enclose, and the two numbers mean nothing.

**3 is about the true value, not about IEEE 754.** An infinite input has no true value here, also where the answer is a
plain number: exp of -infinity is +0, and the word beside it is 3.

An example: exp of 1 gives q = 402DF854, which is 2.71828174591064453125, and the word
BELOW. So e lies between that number and the next one, 402DF855, which is 2.7182819843292236328125 (MEASURED).

## What is proved

`side32.SIDE32_Statement.SIDE32` is proved by `side32.Closed.side32`, and `kernel/coq/side32/Identity.v` types it by the
statement, on exactly the four standard axioms of the `flocq4` tier (PROVEN). Read the statement file, not this summary
of it. It is about the texts `S_...` of `kernel/coq/side32/SD_Model.v`, for the seven functions of `every32` that round:

1. **The same answers.** q is the answer of `EV_Model.v`, bit for bit.
2. **NONE.** The word is 3 exactly where there is no real true value.
3. **sqrt, 1/sqrt and hypot, without a condition.** At every input that has a true value the word is right, and
   `round_down` and `round_up` are what is said above.
4. **exp, ln, and sine and cosine in radians on their ranges, under a condition.** The same holds wherever the answer is
   a plain one, or the true value is apart from the answer: farther from it than a stated part of its own size. A plain
   answer is 1 for exp and cosine, the input itself for the sine, and ln 1 = 0.
5. **If every input is apart or plain** (`SIDE32_APART`), the four are right at every input that has a true value.

**`SIDE32_APART` is not proved.** It is MEASURED outside this tree, on one computer, at every binary32 input of the four
functions: the true value is farther from the answer than the condition asks, by a factor of at least 5.3 for exp, 2.3
for ln, 5.4 for the sine and 12.1 for the cosine. The part that exp's condition asks for was chosen after a first run
had found eleven small inputs at which an earlier condition fails.

## The proof

- **The three roots** compare numbers that are exact in 64 bits: q times q against x; for 1/sqrt and hypot the same
  after one product or sum is held in two parts, so that nothing is lost (`Exact.v`, `Roots.v`).
- **The four others** already work out their value as a sum of two 64-bit numbers, much finer than 32 bits. That sum is
  held against q without losing anything (`Pair.v`), and is within a stated distance of the true value (`ExpTight.v`,
  `Waves.v`). Where the answer is a plain one, the sign of the input decides.
- From the side of the answer and from its being one of the two numbers beside the true value follow the two roundings
  (`Near.v`).

## The gate

The folder's gate held 651 of 651 rows and refuses 14 planted copies (MEASURED on one host, in a container
with no network). `kernel/coq/PLANT-REASONS.tsv` gives the reason for each. Ten are stopped at a line of a proof, among
them a side turned round, a low part left out, and 1/sqrt asked to have a side at zero; one by the check of the names;
and three, an admitted theorem, an axiom and a recursion without its check, only by the reader of the assumptions. A
refusal shows that the gate rejects the planted copy, not that the copy's claim is false.

## What it does not show

- **That every input of exp, ln, sine and cosine is apart.** Where one is not, the statement leaves the word open.
- That a C text, a compiler, a processor or a graphics card does what the models do. No C text of these functions is in
  this tree.
- Rounding to nearest with ties away from zero. Rounding toward zero follows from the two directions here (ARGUED).
- Exception flags as such, or anything about time.

## Prior art

- **The second word is an old idea.** Every function of GNU MPFR returns a "ternary value": zero, positive or negative
  as the stored number is exact, above or below the true one, at any precision (READ, its manual). A preprint of 2026
  reports wrong signs of it for some divisions (arXiv:2608.00085; READ, not checked here).
- **The same information in other forms.** RLIBM keeps results with two more bits, rounded to odd, from which every
  rounding direction follows (arXiv:2108.06756 and arXiv:2504.07409, READ). CORE-MATH gives programs that round
  correctly in every direction (READ). The inexact flag of IEEE 754 says exact or not, without the side.
- **Rounding down and up has been proved by machine for such functions**, in Lean 4. Mathri's correctly rounded
  functions keep their contract in the four directions of IEEE 754, and it has variants that return two bounds; what it
  needs about the hard inputs stands apart as axioms, which an optional build proves (READ on 2026-12-30, its page).
  FloatLib proves every rounding direction ([SINCOS32C.md](SINCOS32C.md), "Prior art", READ). From an answer rounded
  down and one rounded up the side follows (ARGUED). One search on 2026-12-29 and one on 2026-12-30 found no
  machine-checked proof of a side that comes back beside a binary32 answer; two searches show no more than that.
- What is here: Coq proofs on Flocq for this kernel's own expressions, for the roots without a condition, for the four
  others with one. Nothing here is claimed to be new.
