<!-- SPDX-License-Identifier: AGPL-3.0-only -->
# Using the sine and cosine of a turn

`crql_sincos` takes the bits of a 32-bit floating-point number x, a fraction of a full turn (0.25 is a quarter turn,
90 degrees). It gives the bits of the sine and of the cosine of that angle, each the 32-bit number nearest to the true
value ("What it promises" says how much of that is proved): `crql_r r = crql_sincos(p);` leaves them in `r.s` and
`r.c`. Give it the bits, not the number: `crql_sincos(x)` with a float x compiles, often without a warning, and
answers sine 0 and cosine 1 for every x between -1 and 1. It computes with whole numbers only. There is no library yet:
you copy two files.

## Do you need it?

- **Often not.** On a processor, `(float)sin(6.283185307179586 * (double)x)` and the same line with `cos` take roughly
  a hundredth of the time and are nearly always right too, up to about two turns: for the 16,777,216 numbers from 1/4 up
  to 1 turn, the sine missed the nearest number once (at half a turn: 1.2e-16 where 0 is right) and the cosine twice.
  Further out they get worse: around 128 turns some 3 results in 100,000 missed it, around two million turns every
  second one did, and from 4,194,304 turns on, where the right sine is 0, every sine tried did. (MEASURED with one C
  library on one computer.)
- **Another one.** CORE-MATH's `sinpif` and `cospif`, called at 2x, gave the same bits as this kernel's 128-bit form
  at every finite input where 2x doesn't overflow, and that form the same bits as this file at every input (MEASURED;
  [SINCOS32C.md](engineering/SINCOS32C.md)). They use 64-bit floating point. That page names proved ones too; as-if's C
  header needs 32-bit floating point and integers only.
- **It helps** when the last bit must agree everywhere and you can't lean on 64-bit floating point or on a C library's
  `sin`: C libraries may differ in the last bit, there may be none, or the code may be a shader. The same text compiles
  as C and, with DXC, as HLSL. Microsoft's older shader compiler, fxc, needs `/D __HLSL_VERSION=2016`.
- **Floor and ceiling:** use C's `floorf` and `ceilf`. The two lines of C that Coq printed for them
  (`kernel/coq/fclink/`) gave the same answers on all 2^32 inputs, a NaN compared as a NaN only, and CI repeats that on
  x86-64 and arm64. One exception, for all four: in a program that reads tiny numbers as zero (the processor mode
  "denormals are zero"), the floor of each of the 8,388,607 numbers between -2^-126 and 0 came out wrong, and so did as
  many ceilings above 0 (one C library, one computer).

## Take the files

Copy `crql.h` and `crql_consts.inc` from [`kernel/coq/sincos32c/`](../kernel/coq/sincos32c) into one folder, and
[`LICENSE`](../LICENSE) with them: the two files carry no licence line of their own.

**Licence: AGPL-3.0-only.** If you give others a program with these files in it, the licence asks you to offer them the
whole program under the same licence, source included (its sections 5 and 6). If others use such a program over a
network, as with a game server, it asks you to offer them its source as well (section 13). As we read its section 0,
that holds even if you changed nothing in the two files: a program that takes them in is a "modified version". For a
program whose source you don't publish, other terms can be agreed case by case, and a question is welcome:
[`LICENSING.txt`](../LICENSING.txt) says whom to ask. This is a reading aid, not legal advice.

## Example

This is the file [`demo/sincos32c/turn.c`](../demo/sincos32c/turn.c):

```c
#include <stdio.h>
#include <string.h>
#include "crql.h"                       /* it reads crql_consts.inc, which must lie beside it */

static uint32_t bits(float f)      { uint32_t u; memcpy(&u, &f, 4); return u; }
static float    number(uint32_t u) { float f;    memcpy(&f, &u, 4); return f; }

int main(void) {
  static const float turn[5] = { 0.1f, 0.125f, 0.25f, 0.5f, 0.75f };  /* 36, 45, 90, 180, 270 degrees */
  uint64_t sum = 0xCBF29CE484222325u;
  for (int i = 0; i < 5; i++) {
    crql_r r = crql_sincos(bits(turn[i]));
    printf("%.9g of a turn: sine %.9g, cosine %.9g\n", turn[i], number(r.s), number(r.c));
  }
  for (uint32_t i = 0; i < 0x800000u; i++) {               /* 8,388,608 of the 2^32 patterns, spread evenly */
    crql_r r = crql_sincos(i * 511u);
    sum = (sum ^ r.s) * 0x100000001B3u;
    sum = (sum ^ r.c) * 0x100000001B3u;
  }
  printf("check sum %08X%08X\n", (unsigned)(sum >> 32), (unsigned)sum);
  return 0;
}
```

Build it with GCC or clang in the root of a clone. `cc` stands for your compiler: write `gcc` or `clang` if there is no
`cc`. In Windows PowerShell, name the program `turn.exe` and start it with a second command, `./turn.exe`:

```sh
cc -std=c99 -O2 -I kernel/coq/sincos32c demo/sincos32c/turn.c -o turn && ./turn
```

It prints this, the last line after some ten seconds (clang; with GCC up to twice as long; one computer):

```text
0.100000001 of a turn: sine 0.587785244, cosine 0.809017003
0.125 of a turn: sine 0.707106769, cosine 0.707106769
0.25 of a turn: sine 1, cosine 0
0.5 of a turn: sine 0, cosine -1
0.75 of a turn: sine -1, cosine 0
check sum D3102D78BC358A76
```

If the check sum is the same, your build gave our bits for all those numbers. If it isn't, don't use that build. CI
builds this file with GCC and clang, on x86-64 and arm64, and compares what it prints with this page.

**To check more:** the example looks at 8,388,608 of the 4,294,967,296 inputs. The list
[`blocks-512.txt`](../kernel/records/sincos32c/blocks-512.txt) holds one sha256 for each of 512 blocks of that size,
taken from a clang build of `crql.h`. This compares three blocks of your build with it; name none, and it takes all 512
(about an hour, by estimate):

```sh
cc -std=c99 -O2 -I kernel/coq/sincos32c demo/sincos32c/blocks.c -o blocks
./blocks kernel/records/sincos32c/blocks-512.txt 0 126 383
```

## What it promises

- **The numbers.** At every finite x both results are the 32-bit numbers nearest to sin(2 pi x) and cos(2 pi x). A
  zero sine has the sign of x, a zero cosine is +0, and an infinity or a NaN gives the bits 7FC00000 twice. This is
  PROVEN in Coq for a function on whole numbers, if a finite check holds. Coq has run that check in full as well, but
  it isn't repeated at every change (MEASURED; [BOUNDARIES.md](../BOUNDARIES.md), rows B119 and B120).
- **The text.** A copy of `crql.h`, written in Coq, computes that function, and no checked step leaves its 32-bit word
  (PROVEN; loop counters, for one, aren't checked). That the copy follows `crql.h` was read line by line, not proved
  (ARGUED; B121).
- **The program.** Built with clang, with clang-cl and with Microsoft's compiler on one computer, it gave the same bits
  at all 2^32 inputs as another C program of ours, `crq.h` (MEASURED; B122). Nothing is proved about a compiler.

The owner of the project has not yet approved these statements as saying what they meant (status: candidate).

## What it doesn't promise

- **Another compiler or processor.** With GCC, and on arm64, CI runs the example and three quick blocks of the list,
  not all inputs; in those blocks every answer is 0, 1, -1 or a NaN. The example is your check.
- **A chip whose `int` has 16 bits** (AVR, MSP430). C99 allows that. The files compile there without a warning, and
  most answers between 1/8 of a turn and 128 turns are wrong: don't use them there.
- **Speed.** Both results together took one to two microseconds on one x86-64 processor.
- **Degrees or radians.** You divide first, and that rounds: `210.0f / 360.0f` gives a sine of -0.499999881, not -0.5.
- **A fixed name.** This is a file of the tree, not a library. It also defines the short names `uint`, `FN`, `UNROLL`,
  `LOOP` and `U32`, and that can change your own code without a warning: after the include, `U32(7)` is 1 in C++ even if
  `U32` is a type of yours, and in a shader `U32(1.5)` is 1 even if `U32` is a function of yours. Write `#undef` for the
  last four right after the include. Or include it in one C file of your own and let the rest of your program call that
  file. More of this kind stands in [a note beside the file](../kernel/coq/sincos32c/NOTE-crql-2026-12-24.md).
- **Exception flags and other rounding directions.** Nothing is said about them. What a NaN carried is lost: every NaN
  gives 7FC00000.

## Flags

- **GCC or clang:** C99 or C++, with `-O2`. No option we tried changed a bit: `-O0`, `-O3 -ffast-math`, 32-bit code and
  C++17 gave the same check sum (clang, one computer). With clang on x86-64, leave out `-march=...`, `-mavx`
  and `-msse4.1` (`/arch:AVX2` for clang-cl) or add `-fno-slp-vectorize` (`/clang:-fno-slp-vectorize` for clang-cl):
  with one of them alone, a call took about five times as long.
- **Microsoft's compiler:** `/std:c11 /O2`.
