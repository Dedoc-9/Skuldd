<!-- SPDX-License-Identifier: AGPL-3.0-only -->
# Plain examples for the proved statements

This project has functions for the 32-bit numbers of computers: floor and ceiling, square root, length, e^x, logarithm,
sine and cosine. Each has a statement about its answers, such as "for every 32-bit number from 0 up, the computed square
root is the 32-bit number nearest to the exact one". A few more statements are about whole numbers and tables, and
about program texts. Coq, a
program that checks proofs, has accepted a proof of each (`THEOREMS.md` lists them).

But a statement can be true and say nothing: "everyone in this room who is four metres tall speaks Latin". So each file
`Ex_<NAME>.v` here takes one file of statements, never a proof, and lets Coq derive plain facts from it (fifteen files
of statements have none yet; `plants.json` says why). If the statement said nothing, the file would not compile. This
page tells some of the facts in words.

## One example from beginning to end

`Ex_SQRT32CR.v` takes the sentence about the square root. From it Coq derives that the computed square root of 2 is
1.41421353816986083984375. Then `check_examples.py` spoils the sentence: "nearest" becomes "one of the two around it",
and Coq refuses the file. It spoils a fact: the root of 4 becomes 3, and Coq refuses the file. With nothing changed Coq
accepts it. Each part of a statement, one after another, is also made to say nothing (a part that is only a condition:
impossible), and Coq refuses the file each time.

For most files one more run hides from Coq how the function, or a step of it, is calculated. Otherwise Coq could work
out the answer by itself, and the example would tell nothing about the statement. In four files (IEEE64, SINCOS32_IEEE,
CRQ_NOWRAP, CRQL_LIMB) the statement says that two forms of a function give the same. There Coq works out one form, and
only the other is hidden.

## What it does not show

- It is not the proof (that is in `kernel/coq`) and not a test of a program. "The computed sine" is the answer of the
  function as it is written in Coq. No compiler and no processor takes part.
- A few examples do not show that a statement says enough for your purpose. For that, read the statement.
- A refusal is about the derivation as it is written. The facts may still follow in another way, even from a spoiled
  statement that only speaks of fewer numbers. No program compares this page with the facts.
- Two statements about sine and cosine begin with an "if", CRQ_CLEAR: the exact sines and cosines of a finite list of
  angles do not come too close to the middle between two neighbouring 32-bit numbers. Without it the facts of these two
  are not shown. It is not proved here or in `kernel/coq`. A long run of `kernel/longgate/sincos32c/`, started by hand,
  compiles a proof of it, and has held each time so far (`BOUNDARIES.md`, B119 and B138).

## Words

- **32-bit number**: one of the roughly 4.3 billion numbers of the format binary32. They carry about seven decimal
  digits: 2.5 is one of them, 0.1 and 1/3 are not. The largest is about 3.4 x 10^38.
- **One of the two around it** (faithful rounding): an exact value between the lowest and the largest 32-bit number
  either is one itself, and is then the answer, or lies between two neighbours. The statement does not say which of the
  two is the answer.
- **Nearest** (correct rounding): the 32-bit number closest to the exact value; halfway between two of them, the one
  whose last bit is 0 (ties to even).
- **-0, infinity, NaN**: there are two zeros, +0 and -0, which are equal; two infinities; and NaN, "not a number" (0/0).
- The facts of a name in bold stand in the file `Ex_<NAME>.v` here, those of EXP32_SHARP in `Ex_EXP32_RANGE.v`. The
  first name in brackets is the folder in `kernel/coq`. In `THEOREMS.md` some names are longer, such as SIN32_ALL.

## Whole numbers

- **FLOOR32** (`floor32`) and **CEIL32** (`ceil32`): the computed floor is the largest whole number not above the input,
  the computed ceiling the smallest not below it. The floor of 2.5 is 2, that of -2.5 is -3. The ceiling of 2.5 is 3;
  that of 2^-149, the smallest 32-bit number above 0, is 1. An infinity and -0 come back as they are.
- **ORDER32** (`order32`): how the two belong together. The ceiling of 2.5 is the floor of -2.5 with the sign changed.
  From this statement alone Coq can conclude that the floor of 2.5 is 2.
- **RTI32** (`rti32`): the two keep rules for rounding down and up, written after a paraphrase of the standard IEEE 754
  (nobody has set them beside its own text yet; `BOUNDARIES.md`, B071). For 2.5 the rule for down allows 2 and not 3.
- **BITS32** (`bits32`): the two as operations on 32 bits, written here in base 16 after `0x`. The floor takes
  0x40200000 (2.5) to 0x40000000 (2), the ceiling takes 0xBF000000 (-0.5) to 0x80000000 (-0).
- **FCLINK** (`fclink`): the line of the language C that Coq prints for each of the two. Worked through step by step,
  the line for the floor gives 2 at 2.5. That a C compiler reads it in the same way is not shown.

## Plus, minus, times, divide

- **BASIC32** (`basic32`): plus, minus, times, divide, the square root, comparison, sign and size of 32-bit numbers,
  and the steps to 64 bits and back, for every pattern that goes in. Where an answer is rounded, it is the 32-bit
  number nearest to the exact one, or an infinity from 2^128 - 2^103 on in size. 2^24 + 1 lies halfway between 2^24
  and 2^24 + 2 and gives 2^24, the one whose last bit is 0. 1 + -1 is +0 and -0 + -0 is -0; 0 / 0 and the root of -1
  are NaN; 1 / -0 is minus infinity. What the rounding takes from a sum that stays finite is again a 32-bit number:
  for 2^24 + 1 it is 1. For times, divide and the root the statement says what the rest is, and from which size on it
  is proved to be such a number.
- **XMUL64** (`xmul64`): the product of two numbers that count steps of 2^-32, as four formulas and as one program. All
  give the nearest step, or a refusal where the product does not fit into 64 bits: 1.5 times 2.5 is 3.75, and 2^48 - 1
  steps times 2^48 + 1 steps is refused. The formulas are copied by hand from the program texts; that the copies say the
  same as the texts is not shown here.

## Square roots and lengths

- **SQRT32CR** (`sqrt32cr`): the example above. The computed square root of 5 is 2.2360680103302001953125.
- **HYPOT32C** (`hypot32c`): for any two 32-bit numbers x and y, the length sqrt(x^2 + y^2) computed with 64-bit
  operations is the 32-bit number nearest to the exact one. Only where the exact one is 2^128 - 2^103 or more, the
  answer is at least 2^128, too large for 32 bits. For 3 and -4 it is 5; for 1 and 1 it is 1.41421353816986083984375.
  For 8388722 and 2896.3291015625 the exact length lies just above the middle between two 32-bit numbers, and the answer
  is the upper one, 8388723. An infinity of either sign gives +infinity, even beside a NaN.
- **RSQRT32CR** (`rsqrt32cr`): the computed 1 / square root, for every 32-bit number above 0, is the 32-bit number
  nearest to the exact value. For 4 it is 0.5. For 6 the exact value, 0.40824829046386..., lies just above the middle
  between two 32-bit numbers, and the answer is the upper one, 0.40824830532073974609375. For 2^-149, the smallest
  32-bit number above 0, it is 26713738449095369949184; for the largest it is 2^-64.
- **P32** (`p32`; its parts are T32, SQRT32, RSQRT32, HYPOT32): the step from a 64-bit to a 32-bit number goes to the
  nearest one. 16777217 lies halfway between 16777216 and 16777218; it goes to the one whose half is even, 16777216. The
  computed square root, 1 / square root and length are one of the two around the exact one. The square root is the
  function of SQRT32CR, which says more about it; the length is another function than `hypot32c`, and not always the
  nearest (measured; `BOUNDARIES.md`, B145). For the short sides 3 and 4 of a right-angled triangle the computed long
  side is 5.
- **P32R** (`p32r`): where these answers fit into 32 bits; P32 and F32 know no upper limit. The answer of the step fits
  for all sizes below 2^128 - 2^103, a little above the largest 32-bit number. At that size it is 2^128, which does not
  fit.
- **F32** (`f32`): a rule that many other proofs use. If y is off from an exact value f by at most 2^-27 of its size, y
  is rounded to one of the two 32-bit numbers around f, and to f if f is a 32-bit number. So 1 + 2^-27 goes to 1.
- **IEEE64** (`ieee64`): Coq holds these functions and e^x twice: with exact numbers rounded after every step, and with
  the 64-bit operations of IEEE 754. In the range of each both give the same finite value: 1/2 for 1 / square root of 4.
- **COMPOSE** (`compose`): these five functions with 64-bit operations, from the input to the answer. The 64-bit number
  nearest to 0.1 goes to 0.100000001490116119384765625. The computed e^1 is one of the two around 2.71828182...
- **DXSQRT32** (`dxsqrt32`): the Coq model of two Direct3D kernels for the square root, in 32-bit whole numbers. For 2
  both give 1.41421353816986083984375. The second one is also given a proposal for the answer and first looks at that.
  For 2 it accepts 11863283, which stands for 11863283 / 2^23, and refuses 11863285. The answer is the same with every
  proposal.

## e^x and the logarithm

- **EXP32** (`exp32`): for every 32-bit number x up to 88.72283172607421875, the computed e^x is one of the two around
  the exact one. For 0 it is 1. For 1 it is 2.71828174591064453125 or 2.7182819843292236328125 (e is 2.718281828459...).
- **EXP32_RANGE**, **EXP32_SHARP** (`exp32r`) and **EXP32_ADJ** (`exp32a`): why it stops there. At 88.72283172607421875
  neither e^x nor the computed answer is above the largest 32-bit number. At the next one, 88.72283935546875, e^x is.
- **LOG32** (`log32`): for every 32-bit number above 0, the computed natural logarithm is one of the two around the
  exact one. For 1 it is 0. For 2 it is 0.693147122859954833984375 or 0.693147182464599609375 (ln 2 is 0.6931471805...).
- **RAISE32** (`raise32`): e^x, the logarithm, the sine and the cosine (in radians) once more, with a few more 64-bit
  operations. Every answer is one of the two around the exact value, and the nearest one unless the exact value lies
  very close to the middle between two 32-bit numbers. For 1 they are 2.71828174591064453125, 0,
  0.8414709568023681640625 and 0.540302276611328125; ln 2 is 0.693147182464599609375. Each of these is the nearest one.
  One fact here has an "if": that no exact value lies that close to a middle. A program has tried this at every input;
  it is not proved. If it is so, every answer is the nearest one, for example 7.38905620574951171875 for e^2.

## Sine and cosine

SIN32 and COS32 take the angle in radians. All others take it in turns: 1 is a full turn, 1/4 is 90 degrees.

- **SIN32** (`sin32`) and **COS32** (`cos32`): the computed sine from about -pi/2 to pi/2, and the computed cosine from
  about -pi to pi, are one of the two around the exact value. The computed sine of 1 (about 57 degrees) is
  0.8414709568023681640625 or 0.841471016407012939453125 (sin 1 is 0.841470984807...). The computed cosine of 0 is 1.
- **SINCOS32** (`sincos32`): the same at every 32-bit number of turns. The computed sine of 4194303.25 is 1, the
  computed cosine of 8388607.5 is -1.
- **SINCOS32_NONZERO** (`sincos32n`): these answers are 0 only where the exact values are. The computed sine is not 0 at
  2^-149, nor at 0.4999999701976776123046875, just below half a turn.
- **SINCOS32_IEEE** (`sincos32i`): with 64-bit operations the same two functions give the same value at every 32-bit
  number, and it is finite. The computed sine of 1/8 is 0.707106769084930419921875. The sign of a zero is not stated.
- **SINCOS32_IEEE_ZERO** (`sincos32z`): two more operations at the end settle that sign. The computed sine of 1/2 is
  then +0, that of -1/2 is -0. For an infinity or a NaN the answer is NaN.
- **SINCOS32_CR_OF_CLEAR** (`sincos32c`) and **SINCOS32_CR_JOINED_OF_CLEAR** (`sincos32j`): if CRQ_CLEAR is true, `crq`,
  which uses whole numbers only, gives the 32-bit number nearest to the exact sine or cosine. The computed sine of
  2^-148 is 13 times 2^-149; the exact one is 12.566... times 2^-149, since a turn is 2 pi.
- **CRQ_VALUE_FLOCQ** (`sincos32c`): both statements above have to say which number 32 bits stand for. The first spells
  it out itself, the second takes it from Flocq, a Coq library. Unless the bits mean an infinity or a NaN, the two give
  the same number: 0xC0200000 is -2.5.
- **CRQ_NOWRAP** and **CRQL_LIMB** (`sincos32c`): `crq` uses whole numbers of any size, but a computer has only so much
  room for each. Two versions of it have tests at many of their steps (small exponents and counters have none), and stop
  if a number does not fit its room or a shift goes too far. They never stop, whatever the 32 bits of the input, and
  they give the answer of `crq`: at 1/4 the sine 1 and the cosine 0.

## Program texts that Coq printed

- **SFX_IEEE** (`sf64c`): add, subtract, multiply, divide, square root and comparison of 64-bit numbers, in steps on
  32-bit words, as one C text. Coq reads that text by a meaning written down in the folder. By it 0.1 + 0.2 is
  0.30000000000000004, not 0.3, as the standard IEEE 754 wants it; 1/0 is +infinity, 0.1 * 3 is the same as 0.1 + 0.2,
  and the square root of -2 is the NaN. That a C compiler reads the text in the same way is not shown.
- **SFX_PRINTED** (`sf64c`, facts in `Ex_SFX_IEEE.v`): the text is what a printer in Coq gives for the program: 21,860
  characters.
- **MULHI128** (`mulhi128`): the upper half of the product of two whole numbers of 128 bits, as one program and as its
  texts in C, Rust, Python and Orlog. For 10^38 times 10^38 all five give 29387358770557187699218413430556141945. That a
  compiler or an interpreter reads a text in the same way is not shown.

Fifteen more statement files have no examples of their own yet: seven about steps inside these results (those of `sf64`,
`SFX_Statement.v` and `PC_Mulhi_Statement.v`), that of `sf64f`, those of `walk64`, `sightline` and `onewall`, two of
`every32`, that of `side32`, and that of `sincos32c_fast`.

## Finite tables

"Mod p" means: the remainder on division by p.

- **CUBESUM7** (`cubesum7`): if x^3 + y^3 and z^3 are equal mod 7, then x * y * z is a multiple of 7. An example: 2^3 +
  14^3 = 2752 and 9^3 = 729 both leave 1, and 2 * 14 * 9 = 252 = 7 * 36. The other way round: 9 * 10 * 12 = 1080 is not
  a multiple of 7, so 9^3 + 10^3 cannot be 12^3. It misses by one: 1729 and 1728.
- **CUBICCLASS** (`cubicclass`): for a prime p that leaves 1 on division by 3, the numbers from 1 to p - 1 fall into
  three classes: the cubes mod p, and two others. The statement counts how often each class follows each, for the 80
  such primes up to 999. Mod 19 two pairs of neighbours are both cubes (7 and 8, 11 and 12), mod 997 there are 111.
- **CUBICSIGN** (`cubicsign`): take two of these classes, or one class twice. Is there always a number of the first with
  one of the second right after it? For 78 of the primes, yes. Mod 7 and mod 13 no two neighbours are both cubes.
- **CUBICACF** (`cubicacf`): for the same 80 primes, give the three classes numbers: 0 to the cubes, 1 and 2 to the two
  others. Write the classes of 0, 1, ..., p - 1 in a ring, where the number 0 counts as a cube; mod 7 this is
  0 0 2 1 1 2 0. Turn the ring by 1 to p - 1 places and compare it with itself: the places that agree, minus half of
  those that do not, make 1 for a turn by a cube (mod 7: 1 and 6) and -2 for any other.
- **RAYLINE7** (`rayline7`) and **RAYLINE7S** (`rayline7s`): put one of three marks on every pair of n things. The table
  can come from points with whole coordinates: for (a, b) and (c, d) the mark tells whether a * d - b * c is 1 or 6, 2
  or 5, or 3 or 4 mod 7 (never 0). The tables that come from points, in this way or a similar one over the field of four
  elements, are exactly those that pass a test on every four things. Some table on eight things passes, none on nine.
- **RL7_CODE** (`rayline7w`): the tables on eight things that pass. With one mark fixed on eight of the 28 pairs, the
  other 20 are the digits of a number in base 3. Exactly 120 such numbers pass: 243177901 is one, 243177900 is not.

## Checking it yourself

`check_examples.py` needs Python 3 and a container image that holds Coq 8.20.1, Flocq 4.2.1 and Python 3, such as this
repository's. The first command makes that image and is run in the root of a clone; the second runs the check, in this
folder:

```sh
docker build -f ci/mathkernel/Dockerfile -t skuldd-coq ci/mathkernel
python3 -B check_examples.py --docker skuldd-coq --jobs 6
```

Whole runs took 9 to 20 minutes on one host (REPORTED: no file here gives the time). A run prints one row for each check
and a last line, `EXAMPLES HELD` or `EXAMPLES FAILED`; the head of the script explains the rows and the files beside it.
`console-4.txt` is a whole run with `--jobs 3 --why`: 768 facts, 989 rows (a 47, b 46, c 594, d 176, e 90, f 36), made
in another image with the same versions; `console-3.txt` is one from before BASIC32 and XMUL64 came in, `console-2.txt`
one from before SFX_IEEE and MULHI128, `console-1.txt` one from before RSQRT32CR and RAISE32. In the image built above
the check has not been run yet.
