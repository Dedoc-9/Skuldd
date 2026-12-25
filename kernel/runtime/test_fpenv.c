/* SPDX-License-Identifier: AGPL-3.0-only */
/* test_fpenv.c: mk_fpenv's self-test. The admitted state must read 0; each plant switches one mode on through the
 * C library or the processor's own register, must be reported as exactly that problem, and is then put back. The
 * exception is AArch64's FPCR.FZ, which flushes inputs as well as results: its row requires flush-to-zero and allows
 * denormals-are-zero beside it.
 *   clang -std=c99 -O2 -ffp-contract=off -fno-fast-math mk_fpenv.c test_fpenv.c -o test_fpenv -lm
 * (-lm on glibc systems, where fegetround and fesetround are in libm; not on Windows.)
 * Built with -DMK_FPENV_PROBES_ONLY, the check reads neither fegetround nor a register: the rows then test the probes.
 * The exception plants unmask one exception that the probes raise (inexact, underflow, denormal): the check must
 * still return, report traps alone and leave the register as planted, its flags included.
 * Built with -DMK_FPENV_EXPECT_CONTRACT, with contraction switched on (check_fpenv.py does), mk_fpenv.c fuses, and
 * every row but FPCR.FZ's requires contraction beside its own problem: the pairs, an unmasked inexact exception and
 * contraction among them, are then rows too.
 * Last line: "FPENV SELFTEST n/n" (exit 0) or "FPENV SELFTEST k/n" (exit 1).
 */
#include "mk_fpenv.h"

#include <fenv.h>
#include <stdint.h>
#include <stdio.h>

#if defined(__x86_64__) || defined(_M_X64) || defined(__SSE2_MATH__) /* the last: 32-bit x86 where SSE2 computes */
#include <xmmintrin.h>
#define MK_MXCSR 1
#endif

#if defined(__clang__)
#pragma STDC FENV_ACCESS ON
#endif

#if defined(MK_FPENV_EXPECT_CONTRACT)
#define WITH MK_FPENV_CONTRACT
#else
#define WITH 0u
#endif

static int rows, passed;

static void row(int ok, const char *name, unsigned got)
{
    char buf[96];
    rows++;
    passed += ok != 0;
    printf("[%s] %s -- reported: %s\n", ok ? "PASS" : "FAIL", name, mk_fpenv_describe(got, buf, sizeof buf));
}

static void rounding_plant(int mode, const char *name)
{
    unsigned got;
    if (fesetround(mode) != 0) {
        rows++;
        printf("[FAIL] %s -- fesetround refused the mode\n", name);
        return;
    }
    got = mk_fpenv_check();
    fesetround(FE_TONEAREST);
    row(got == (MK_FPENV_ROUNDING | WITH), name, got); /* that problem and no other */
}

#if defined(MK_MXCSR) && !defined(MK_FPENV_PROBES_ONLY)
static void trap_plant(unsigned saved, unsigned planted, const char *name)
{
    unsigned got, after;
    _mm_setcsr(planted);
    got = mk_fpenv_check();
    after = _mm_getcsr();
    _mm_setcsr(saved);
    row(got == (MK_FPENV_TRAPS | WITH) && after == planted, name, got);
    if (after != planted)
        printf("       the register after the check: 0x%08x, planted 0x%08x\n", after, planted);
}
#endif

int main(void)
{
    char buf[96];
    unsigned got;
#if defined(MK_FPENV_EXPECT_CONTRACT)
    printf("this build fuses on purpose: every row but FPCR FZ's requires contraction beside its own problem\n");
#endif
    got = mk_fpenv_check();
    row(got == WITH, "the admitted state reads as admitted", got);
#ifdef FE_UPWARD
    rounding_plant(FE_UPWARD, "plant: rounding upward is reported");
#endif
#ifdef FE_DOWNWARD
    rounding_plant(FE_DOWNWARD, "plant: rounding downward is reported");
#endif
#ifdef FE_TOWARDZERO
    rounding_plant(FE_TOWARDZERO, "plant: rounding toward zero is reported");
#endif
#if defined(MK_MXCSR)
    {
        unsigned saved = _mm_getcsr();
        _mm_setcsr(saved | 0x8000u);
        got = mk_fpenv_check();
        _mm_setcsr(saved);
        row(got == (MK_FPENV_FTZ | WITH), "plant: MXCSR flush-to-zero is reported, and only it", got);
        _mm_setcsr(saved | 0x0040u);
        got = mk_fpenv_check();
        _mm_setcsr(saved);
        row(got == (MK_FPENV_DAZ | WITH), "plant: MXCSR denormals-are-zero is reported, and only it", got);
#if !defined(MK_FPENV_PROBES_ONLY)
        _mm_setcsr(saved & ~0x0200u); /* unmask divide-by-zero: the check divides nothing, so nothing traps */
        got = mk_fpenv_check();
        _mm_setcsr(saved);
        row(got == (MK_FPENV_TRAPS | WITH), "plant: an unmasked MXCSR exception is reported, and only it", got);
        trap_plant(saved, saved & ~0x1000u, "plant: MXCSR inexact unmasked: traps alone, the register as planted");
        trap_plant(saved, saved & ~0x0800u, "plant: MXCSR underflow unmasked: traps alone, the register as planted");
        trap_plant(saved, saved & ~0x0100u, "plant: MXCSR denormal unmasked: traps alone, the register as planted");
#endif
    }
#elif defined(__aarch64__) && (defined(__GNUC__) || defined(__clang__))
    {
        uint64_t fpcr, saved, back;
        __asm__ volatile("mrs %0, fpcr" : "=r"(saved));
        fpcr = saved | (1ul << 24);
        __asm__ volatile("msr fpcr, %0" : : "r"(fpcr));
        got = mk_fpenv_check();
        __asm__ volatile("msr fpcr, %0" : : "r"(saved));
        row((got & MK_FPENV_FTZ) != 0, "plant: FPCR flush-to-zero is reported (FZ also reads inputs as zero)", got);
#if !defined(MK_FPENV_PROBES_ONLY)
        {
            /* DZE, then the traps the probes would raise: IXE (inexact), UFE (underflow), IDE (input denormal). Many
             * processors do not keep them (trapping not implemented): such a plant cannot be made, and is said. */
            static const unsigned bit[4] = {9, 12, 11, 15};
            static const char *const what[4] = {"DZE", "IXE", "UFE", "IDE"};
            char name[96];
            int i;
            for (i = 0; i < 4; i++) {
                fpcr = saved | ((uint64_t)1 << bit[i]);
                __asm__ volatile("msr fpcr, %0" : : "r"(fpcr));
                __asm__ volatile("mrs %0, fpcr" : "=r"(back));
                got = mk_fpenv_check();
                __asm__ volatile("mrs %0, fpcr" : "=r"(fpcr));
                __asm__ volatile("msr fpcr, %0" : : "r"(saved));
                if (!(back & ((uint64_t)1 << bit[i]))) {
                    printf("[SKIP] plant: an enabled FPCR trap -- this processor does not keep %s\n", what[i]);
                } else if (i == 0) {
                    row(got == (MK_FPENV_TRAPS | WITH), "plant: an enabled FPCR trap is reported, and only it", got);
                } else {
                    snprintf(name, sizeof name, "plant: FPCR %s enabled: traps alone, FPCR left as planted", what[i]);
                    row(got == (MK_FPENV_TRAPS | WITH) && fpcr == back, name, got);
                }
            }
        }
#endif
    }
#endif
#if !defined(MK_FPENV_PROBES_ONLY) && \
    (defined(MK_MXCSR) || (defined(__aarch64__) && (defined(__GNUC__) || defined(__clang__))))
    feclearexcept(FE_ALL_EXCEPT);
    got = mk_fpenv_check();
    row(got == WITH && fetestexcept(FE_ALL_EXCEPT) == 0, "the check leaves the exception flags as it found them", got);
#endif
    got = mk_fpenv_check();
    row(got == WITH, "the admitted state reads as admitted again after the plants", got);
#if defined(MK_FPENV_PROBES_ONLY) || !(defined(MK_MXCSR) || defined(__aarch64__))
    got = MK_FPENV_ALL & ~MK_FPENV_TRAPS; /* no register is read, and the probes cannot see a trap that is enabled */
#else
    got = MK_FPENV_ALL;
#endif
    printf("problems this build can report: %s\n", mk_fpenv_describe(got, buf, sizeof buf));
    printf("FPENV SELFTEST %d/%d\n", passed, rows);
    return passed == rows ? 0 : 1;
}
