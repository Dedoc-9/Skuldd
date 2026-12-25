<!-- SPDX-License-Identifier: AGPL-3.0-only -->
# kernel/runtime: the floating-point state guard (a prototype for G4 of `docs/paper/SYSTEM-GUARANTEES.md`)

The statements about the kernel's binary64 functions are about operations rounded to nearest, ties to even, with
subnormals kept and no fused multiply-add. A program can run in another state (a library that switched on flush-to-zero,
a thread whose rounding mode was changed) or be compiled into other operations (fast-math, contraction, x87's excess
precision). `mk_fpenv` checks what can be checked of that, and says what it cannot.

| File | What it is |
|---|---|
| `mk_fpenv.h` | the compile-time layer: `#error` on fast-math and its announced parts, finite-math, `__GCC_IEC_559 == 0`, `FLT_EVAL_METHOD` other than 0 (or 16, which promotes not even `_Float16`), and x86 without `__SSE2_MATH__` where x87 may compute: 32-bit x86, so every 32-bit build by Microsoft's compiler, and clang for x86-64 with `-mno-sse2`; the interface |
| `mk_fpenv.c` | the run-time layer: `mk_fpenv_check()` returns 0 or one bit per problem (rounding, flush-to-zero, denormals-are-zero, contraction, traps) from probes with volatile operands, from `fegetround` and, on x86 and AArch64, from the MXCSR or FPCR register, which is read first; the probes then run with every exception masked (AArch64: every trap disabled) and the register is put back as it was |
| `test_fpenv.c` | the self-test: the admitted state reads 0; each plant (three rounding modes; MXCSR FZ, DAZ, an unmasked divide-by-zero exception and, each alone, the three a probe raises: inexact, underflow and denormal; or FPCR FZ and, of the trap enables DZE, IXE, UFE and IDE, those that the processor keeps) is reported as exactly its own problem, with the register left as planted after each plant of an exception the probes raise, except FPCR FZ, which flushes inputs too and may also read as denormals-are-zero; where the check puts the register back, the exception flags stay as they were. Built with `-DMK_FPENV_EXPECT_CONTRACT`, every row but FPCR FZ's also expects contraction, so the pairs are rows too |
| `check_fpenv.py` | the gate: the self-test with each compiler at `-O0` and `-O2`, with the register reads and with the probes alone; compile-time plants; two contraction plants; the contraction build in which every row but FPCR FZ's expects contraction, holding on x86-64 the row of an unmasked inexact exception reported as both; mutants that disable one check each, run the probes with the exceptions as found or leave MXCSR as the probes left it, and must make the self-test fail |

Run it from the repository's root; without `--cc` it takes every compiler of clang, gcc and cc on the PATH:

    python3 -B kernel/runtime/check_fpenv.py
    python3 -B kernel/runtime/check_fpenv.py --cc gcc

The last line is `FPENV CHECK HELD: n of n rows` or `FPENV CHECK FAILED: k of n rows failed`; a skipped row (an x87
plant the compiler cannot target, a contraction plant on a processor without fused multiply-add, a mutant with no plant
on this processor) is named on that line and never counted as a pass.

Build the library's computing code and `mk_fpenv.c` with the same strict flags, for example
`-std=c99 -ffp-contract=off -fno-fast-math`, linked with `-lm` on glibc systems, and without
`#pragma STDC FENV_ACCESS ON` or `-frounding-math` in `mk_fpenv.c`: either can change whether that unit fuses (with
clang 22.1.8, on x86-64 and `-ffp-contract=fast` it then does not; on AArch64, and under `-ffp-contract=on`, it does;
REPORTED: no record of that run is in this tree), so either could make the canary's unit differ from the library's.

## What it shows, and what it does not

Measured on 2026-11-17, when this file was written: on one x86-64 Windows host, clang 22.1.8,
`FPENV CHECK HELD: 13 of 13 rows` (two equivalent mutants skipped and named). Measured on 2026-11-18 UTC by the
workflow's `fpenv` jobs on GitHub-hosted Ubuntu 24.04 (run 44211905832), with GCC 13.3.0 and clang 18.1.3: x86-64,
26 of 26 rows (four equivalent mutants skipped and named); arm64, 21 of 21 (nine skipped and named: GCC cannot
target x87 there; AArch64 has no MXCSR and no denormals-are-zero-only plant; the core did not keep FPCR's
trap-enable bit, ARGUED from the self-test's count; the MXCSR rounding-read mutant is equivalent everywhere).

Both were of the version before 2026-12-04 (`CHANGES-AFTER-IMPORT.md`, the entries headed DH-4), which ran the probes
before it read the register: with the inexact exception unmasked, its check trapped inside a probe and returned nothing
(measured on 2026-12-01 on one x86-64 Windows host, exit 0xC000008F). Measured on 2026-12-04 UTC, on the version that
reads the register first, on one x86-64 Windows host, clang 22.1.8: `FPENV CHECK HELD: 16 of 16 rows` (the same two
equivalent mutants skipped and named); the self-test 11 of 11 with the register reads, among them the three exception
plants, and 11 of 11 in the contraction build. That version has held on GitHub's runners since
([MATHKERNEL-LINUX-CI.md](../../docs/engineering/MATHKERNEL-LINUX-CI.md)). No record here shows its exception plants
run on an AArch64 core that keeps FPCR's trap-enable bits.

Measured on 2026-12-25 UTC on one x86-64 host, on the present version, which refuses x86 where x87 may compute, reads
MXCSR in the other 32-bit x86 builds too and puts AArch64's exception flags back: `FPENV CHECK HELD: 23 of 23 rows` with
clang 22.1.8 on Windows, and with GCC 14.2.0 on Linux in a container (the same two equivalent mutants skipped and named
in both). With each compiler the self-test held 12 of 12 with the register reads and 12 of 12 in the contraction build,
and with clang 12 of 12 as a 32-bit program. Not measured when this was written: this version on GitHub's runners or on
AArch64; the CI page above lists what has run since.

It does not show that the kernel's operations are deterministic, or anything on a compiler, flag set or processor it
did not run on. It cannot see a part of fast-math the compiler does not announce by a macro, contraction or any
optimisation in a translation unit other than `mk_fpenv.c`, or a state changed after the check: the registers are per
thread, so a library calls it on each thread at each entry that matters. It reads the CPU's state, not a GPU's. No
kernel library calls it yet; there is no such library (G3). Of the entry points DH-4 names, the DirectX host runner
`demo/dxsqrt32/s1gpu3.c` calls it first in `main` and refuses with exit 4; Verdandi's MathKernel F32 has no library
entry, and no unified executable prototype exists: each calls it first when it is made (ruling SK4-3 (a)).
