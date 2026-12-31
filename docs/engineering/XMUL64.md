<!-- SPDX-License-Identifier: AGPL-3.0-only -->
# XMUL64: four formulas for the product of two Fix numbers of Ørlǫg give one answer

The conclusion of the work on `kernel/coq/xmul64`, written by the assistant on 2026-12-31 (UTC). It is read with
`THEOREMS.md`, which lists what is proved and the folder gate's verdict. Claims below carry a grade: PROVEN (a theorem,
checked), MEASURED (a run produced it), READ (read in a file), ARGUED (an inference), REPORTED (said by a source, not
checked), NOT_MEASURED.

**What it is for.** Ørlǫg has a number type for simulations, Fix: a signed whole number of 64 bits that stands for
itself divided by 2^32. The product of two of them is rounded to the nearest step of 2^-32, a tie to the even one, and
refused if it does not fit. A program of Ørlǫg runs on a reference written in Python and as Python, C or Rust, and the
four texts multiply in four different ways. If two of them ever parted, two players would see two different games. There
are 2^128 pairs of factors, so tests can only sample them.

## What is proved

The statement `xmul64.XMUL64_Statement.XMUL64` is proved by `xmul64.Closed.xmul64_holds`; `kernel/coq/xmul64/Identity.v`
has Coq check that the theorem is exactly this statement, with **no axiom** (PROVEN; the gate accepts only "Closed under
the global context"). Read the statement file, not this summary of it. Its parts:

1. **`NEAREST`.** The rounding that the reference writes as a floor and a comparison gives the whole number nearest to a
   fraction, a tie to the even one, and no other whole number is that.
2. **`TEXTS`.** The formulas of the four texts give the same answer for every two numbers of 64 bits: the same number,
   or all four a refusal.
3. **`PROGRAM`.** A program of 54 instructions on 64-bit words, without a branch, gives that answer for every two words:
   one word that says whether the product is refused, and one with the product, 0 if it is refused.
4. **`REFUSED`.** The product is refused exactly if a b, the product of the two whole numbers, lies at or above
   2^95 - 2^31 or below -2^95 - 2^31.
5. **`LAWS`.** The order of the factors does not matter, and the number one, which is 2^32 steps, is neutral. Where the
   products spoken of are not refused: a product is never further than half a step from the true one; with a factor that
   is not negative a larger number never gives a smaller product; and turning the sign of one factor turns the sign of
   the product. (The lowest number, -2^63 steps, times the number one is itself; times minus one it is refused, by
   part 4.)

The four formulas of part 2 were copied by hand from Ørlǫg at commit 34edddcb, the pin of `orlog/` in this tree:

| Text | Where | How it multiplies |
|---|---|---|
| the reference | `orlog/src/orlog/numeric_ref.py`, `x_mul` and `round_half_even` | as a reduced fraction |
| Python | `orlog/src/orlog/rt_py.py`, `x_mul` and `_rhe_shift` | the sizes, without a limit, then the sign |
| C | `orlog/rt_c/orlog_rt.h`, `orl__x_mul`, `orl__mul64`, `orl__mag` and `orl__signed` | four products of 32-bit halves on 64-bit words |
| Rust | `orlog/rt_rs/orlog_rt.rs`, `orl_x_mul` | one product of 128 bits |

The language of part 3 is that of `walk64`: straight-line programs on 64-bit words
(`kernel/coq/walk64/PC_W64_Contract.v`), used here unchanged.

Its status is **candidate**: proved, and not yet read by the owner as approved (`THEOREMS.md`).

## The proof

Every one of the four formulas is brought back to one: round a b / 2^32. A reduced fraction has the same quotient and a
remainder that keeps its place beside the half. Size and sign may be taken apart because a tie goes to the even number
on both sides of zero. The four products of halves add up to the whole product, because no sum on the way runs over a
word. The one sum of the C text that can run over a word is the one added in the rounding, and there it carries by hand;
the proof shows that the carry comes exactly when it has to.

## What the proof covers that the tests do not

One line of the C text is the carry of the rounding. Without it the product of a number of 2^48 - 1 steps and one of
2^48 + 1 steps would be accepted as 0, where it has to be refused. The line is there (READ). In a copy of `orlog/` at
this commit without that line, these tests of Ørlǫg's still pass (MEASURED on one host, outside this tree): the 44,616
stored cases, the 34 further checks and the smoke programs of `orlog/rt_c`; 33 programs under the address guard; 455
small laws, 300 of them random; and its self-test, 866 of 866 rows with the Python and the C text. One of the planted
copies below is the formula without the carry, and the proof stops there. This gate would not notice it if the line were
taken out of the C text itself: it does not read `orlog/`.

## The gate

The folder's gate held 96 of 96 rows and refuses 22 planted copies (MEASURED on one host, in a container with
no network): among them ties that always go up, a sign the wrong way round, the lost carry, a wrong half, a border moved
by one, a law without its condition, a proof without a step, an admitted theorem and an axiom. Each is listed with its
reason in `kernel/coq/PLANT-REASONS.tsv`. A refusal shows that the gate rejects the planted copy, not that the copy's
claim is false; where it is known to be false, the entry in `gate.json` gives a case.

## Tests beside the proof

On one host, outside this tree (MEASURED), none of them wrong. The first three came before the proof, the others after:

- every pair of numbers of 2, 4, 6, 8 and 10 bits, with the methods written again at that width;
- 244 million pairs of 64-bit numbers with Ørlǫg's own C text, about 4 million of them with its Rust text and 334,000
  with its Python texts, among them 24,312 whose product lies within 200 of a border of part 4;
- 992 stored cases of Ørlǫg and 2,400 others, computed inside Coq from the statement's own definitions;
- the statement's formulas, computed by Coq on 48,320 pairs, against the answers of Ørlǫg's four texts as they stand,
  24,312 of the pairs those at the borders. On a copy of the C text without the carry line the same comparison finds
  the two pairs that need it;
- the C text of the product on 5 million pairs with two compilers, clang 19 and gcc 14, at three levels each, and once
  more with each one's guard against undefined behaviour, which reported nothing; the Rust text on a million pairs with
  its overflow checks on.

## What it does not show

- **That the four texts do what the formulas in the statement do.** They were copied by hand. Their author and two more
  agents of the same model family, one before the file was final and one after, held them against the texts line by line
  and found no difference (READ). The comparison of answers above covers some pairs, not all, and no check of this tree
  compares a formula with a text.
- That the Rust text's product fits in its 128 bits: the formula for it works on whole numbers without a limit. It does,
  since the factors have 64 bits each (ARGUED).
- The name of a refusal, or the clause of the program that it is laid to.
- Any other operation of Fix: its sum, its quotient, its root, its conversions.
- That a compiler or a processor gives an instruction of the word language the meaning written down in Coq.
- Nothing about time. No text is printed from the program of part 3.

## Prior art

- **The product from four products of halves** is the way taught for long multiplication, and many libraries hold it.
- **Fixed-point arithmetic in a proof assistant**: B. Akbarpour, S. Tahar and A. Dekdouk formalised it in HOL, with
  several rounding and overflow modes, and proved error bounds (REPORTED, from summaries). Gappa and Flocq prove
  roundings and bounds for fixed-point formats in general.
- What is here: one product, with its rounding and its refusal, and formulas copied from the four texts of one language,
  proved to give the same answer. Four short searches found no machine-checked proof of that; that is no claim to be the
  first.
