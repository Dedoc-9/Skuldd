<!-- SPDX-License-Identifier: AGPL-3.0-only -->
# Try what one theorem says: the nearest 32-bit number

Take two 32-bit floating-point numbers x and y. The exact length sqrt(x^2 + y^2) is seldom a 32-bit number itself, so
the best answer is the 32-bit number nearest to it (exactly in the middle of two, the one whose last bit is 0).
`hypot32c`, a function written in Coq, gives that number for every two finite ones; where the length is too large for
32 bits it gives 2^128 or more, which is infinity once stored in 32 bits. This is PROVEN: the theorem is `HYPOT32C_CR`
in [its statement file](../../kernel/coq/hypot32c/HYPOT32C_Statement.v), and Coq, a program that checks proofs, has
accepted the proof. The proof is finished. What is open is the owner's approval of the statement, that is, that it says
what it should; until then [README.md](../../README.md), under Proved, lists it as a candidate.

`try_hypot.py` is a test of the same steps, written out in Python. It sets them beside the plain formula and beside
`hypotf`, the function for this length in your own computer's C library. Whole numbers, which Python never rounds,
decide which answer is nearest. It is one file; it needs Python 3.8 or later and nothing else, uses no network and
writes no file. From this folder:

    python3 try_hypot.py                         one pair, about 20,000 built to be hard, 200,000 random ones
    python3 try_hypot.py 0.1 0.2                 two numbers of your own, as decimals (inf and nan too)
    python3 try_hypot.py 0x4B000072 0x45350544   or as their 32 bits: 0x and 8 hex digits
    python3 try_hypot.py --self-test             wrong functions and wrong judges, which must be noticed

On Windows the command may be `python` or `py`. A word in capitals says what a sentence rests on. PROVEN: a theorem that
Coq has checked. MEASURED: seen in a run, and no more. ARGUED: a reason is given. NOT_MEASURED: nobody has looked.

## What you see

From a run on one Windows computer with the C library `ucrtbase`, in about one second (MEASURED on 2026-12-24,
[BOUNDARIES.md](../../BOUNDARIES.md), row B146):

    1. One pair: x = 8388722 (0x4B000072), y = 2896.3291015625 (0x45350544)
       the length, 25 digits   8388722.500000000867702945
       nearest in 32 bits      8388723 (0x4B000073)
       the plain formula       8388722 (0x4B000072), not nearest
       this computer's hypotf  8388722 (0x4B000072), not nearest
       hypot32c                8388723 (0x4B000073), nearest

    2. 22,074 more pairs like it, the length next to the middle or exactly on it
       the plain formula       missed the nearest on 11,055, the last on 16773116 and 4095.49951171875
       this computer's hypotf  missed the nearest on 11,055, the last on 16773116 and 4095.49951171875
       hypot32c                the nearest on every one

Half of the hard pairs missed sounds worse than it is. These pairs are built so that the length lies next to the middle
between two neighbours, or on it. A miss takes the wrong one of the two, and that one is farther away by less than 2
billionths of their gap. The two counts are equal because this C library gave the plain formula's answer every time. On
the 200,000 random pairs all three gave the nearest number.

Your `hypotf` may do better: some C libraries are written to give the nearest number here, LLVM's among them
([HYPOT32C.md](../../docs/engineering/HYPOT32C.md), Prior art), and its row then says "the nearest on every one". Or it
may miss on random pairs too, and its row counts them. The other rows should read the same on every computer whose
Python computes with IEEE 754's 64-bit numbers, as nearly all do (ARGUED). The verdict in the last line is about the
steps of `hypot32c` alone.

## How it decides

- **The steps.** Part 1 of the file writes out the Coq definitions `G_narrow`, `G_hypot32c_fin` and `G_hypot32c`, step
  for step and with the same names inside, so that you can read the two side by side. A script of the authors, outside
  this tree, found them equal operation by operation (MEASURED, row B146).
- **The judge.** Every finite 32-bit number is a whole number of steps of 2^-149. Counted in them, the square of the
  length is a whole number too, and the judge has it exactly. It takes the whole part of the root, finds the two
  neighbours between which the length lies, and compares squares to see on which side of their middle it is.
- **The hard pairs.** x is a whole number of 24 bits; at that size the 32-bit numbers are the whole numbers. y is chosen
  so that y^2 is almost x + 1/4. Then x^2 + y^2 is almost (x + 1/2)^2, and the length lies next to the middle between x
  and x + 1, or on it. In 64 bits it becomes the middle itself; the plain formula then takes the even neighbour, right
  or not. Pairs drawn at random hardly ever come so near: of all pairs of finite 32-bit numbers the plain formula misses
  about one in five billion (row B145: the misses were counted, MEASURED; that there are no others is ARGUED).
- **The self-test.** It changes one piece of the program at a time, seven times in the function and three times in the
  judge, and fails unless every change is noticed.

## What it does not show

- **It is a test, not the proof.** The theorem is about the function in Coq. No theorem is about this Python text, which
  repeats the function's steps, and 222,075 pairs are few among about 1.8 x 10^19. Coq checks the proof, not this
  program ([Checking it yourself](../../README.md#checking-it-yourself)).
- **It finds no fault in a C library.** C leaves the accuracy of `hypotf` to each implementation
  ([GCC's manual](https://gcc.gnu.org/onlinedocs/gcc/Floating-point-implementation.html) lists the item among those that
  the standard leaves open, and names the places in the standard).
- **It is no library.** This tree holds no C, HLSL or Rust text of `hypot32c`, and nothing is said about its speed.
- It was run on one Windows computer. Linux, macOS, other C libraries and other versions of Python: NOT_MEASURED.

## Prior art

The method, C libraries that use it and machine-checked proofs by others are listed in
[HYPOT32C.md](../../docs/engineering/HYPOT32C.md); one of those projects, rattle, also decides in whole numbers near a
middle. Demonstration programs of this kind were not searched for.
