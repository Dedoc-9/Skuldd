// ref.h: the S1 reference for sqrt32 (written by the assistant, 2026-11-18). Inside the frozen statement's domain
// (finite x >= 0) it is the frozen graph's own operation sequence, kernel/coq/p32/Graphs.v (sha256 055b4602...936c):
//   g_sqrt32 x = narrow (RN64 (sqrt x)),
//   narrow v = if |v| <= 2^-150 then RN64 (v * 0) else if |v| < 2^-126 then RN64 (RN64 (v + 1.5*2^-97) - 1.5*2^-97)
//              else RN64 (RN64 (KK * v) - RN64 (RN64 (KK * v) - v)),  KK = 2^29 + 1,
// each RN64 one IEEE binary64 operation under round-to-nearest-even. Outside that domain, the S1 policy (the
// policy dxsqrt32's statement also states): +0 and -0 return themselves, +inf returns +inf, every NaN, -inf and
// negative non-zero input returns 0x7FC00000. Build with -O2 -ffp-contract=off -fno-math-errno, never fast-math.
#ifndef S1_REF_H
#define S1_REF_H
#include <math.h>
#include <stdint.h>
#include <string.h>
#include <immintrin.h>
#if defined(__FAST_MATH__) || (defined(__FINITE_MATH_ONLY__) && __FINITE_MATH_ONLY__) || defined(__ASSOCIATIVE_MATH__) \
    || defined(__RECIPROCAL_MATH__)
#error "the reference needs IEEE binary64 operations"
#endif
#pragma STDC FP_CONTRACT OFF

static double ref_narrow(double v) {
    if (fabs(v) <= 0x1p-150) return v * 0.0;
    if (fabs(v) < 0x1p-126) return (v + 0x1.8p-97) - 0x1.8p-97;
    double c = 536870913.0 * v;
    return c - (c - v);
}
static uint32_t ref_sqrt32(uint32_t b) {
    if ((b & 0x7FFFFFFFu) == 0u || b == 0x7F800000u) return b;   // policy: +0, -0, +inf
    if (b > 0x7F7FFFFFu) return 0x7FC00000u;                     // policy: NaN, -inf, negative non-zero
    float f; memcpy(&f, &b, 4);
    double r = ref_narrow(sqrt((double)f));                       // the frozen graph
    float g = (float)r;
        // exact when r is a binary32 value (checked by the freezer)
    uint32_t u; memcpy(&u, &g, 4);
    return u;
}
// The control state the reference needs: round to nearest, FTZ and DAZ off, every exception masked.
static int ref_env_ok(void) { return (_mm_getcsr() & 0xFFC0u) == 0x1F80u; }
#endif
