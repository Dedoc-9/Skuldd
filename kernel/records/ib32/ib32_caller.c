/* SPDX-License-Identifier: AGPL-3.0-only */
/* ib32_caller.c: an integer-bit caller of floor32 and ceil32, ruling IB-1 (a) for Skuldd's Push B. Written 2026-11-28
   by an agent of the assistant. It widens a binary32 bit pattern to a binary64 bit pattern, calls the C text of
   floor32 or ceil32, and narrows the binary64 result back to a binary32 bit pattern. Both conversions are integer
   operations on the bits only: no conversion between float and double, no floating-point comparison, no float type.
   The double argument and result cross by memcpy, a copy of the 64 bits.

   THE CALLEE. The C text that FCLINK states: the two lines between the COQ TEXT markers of
   kernel/coq/fclink/sweep_fc2.c (frozen), unchanged. This file types none of it: the runner copies those four lines,
   markers included, from that file into fc_text.h, which is included below. It is a function of a binary64 argument
   with a binary64 result, binary64 arithmetic only.

   INTERFACE. int ib32_floor32(uint32_t u, uint32_t *out) and int ib32_ceil32(uint32_t u, uint32_t *out): u is the
   input's bit pattern, *out the result's; the value returned is 0 (IB32_OK) or a refusal code below, and on a
   refusal *out is 0x7FC00000, a quiet NaN, so a caller that ignores the code is given no number. The two
   conversions are exported as ib32_widen32 and ib32_narrow64 so that a sweep can test each alone.

   THE WIDENING, ib32_widen32, exact on every pattern. A zero keeps its sign. A normal number keeps its sign and its
   trailing field (moved up 29 places), its exponent field raised by 896 (1023 - 127). A subnormal m * 2^-149 is
   normalized: it is a binary64 normal number. An infinity keeps its sign. A NaN keeps its sign and its 23-bit
   trailing field (moved up 29 places), and its binary64 quiet bit (bit 51) is set: a signalling NaN is quieted, as
   IEEE 754's convertFormat requires (no exception flag is raised or modelled).

   WHAT IT ASSUMES OF THE CALLEE'S RESULT r, for an argument widened as above.
     A1 r is a zero, an infinity, a NaN, or a finite number that is a binary32 normal number. ARGUED: the C text
        returns its argument when 2^23 <= |x|, and that is a binary32 number; on any other number it returns a whole
        number of magnitude at most 2^23 or a zero; on a NaN every operation it does returns a NaN.
     A2 a NaN r is the widened argument's NaN: sign and trailing field unchanged, so the low 29 bits of its
        trailing field are 0. DECLARED by the processor vendor's manual for x86-64 SSE2 (an arithmetic operation
        with one NaN operand, a quiet one, returns it); another processor may return a default NaN, which N3 below
        narrows like any other NaN.
   The output is the narrowing of r alone: the caller does not read the input to build it.

   THE NARROWING, ib32_narrow64. The cases that can occur under A1 and A2, each exact:
     N1 r = +0 or -0: the binary32 zero of r's sign.
     N2 r = an infinity: the binary32 infinity of r's sign.
     N3 r = a NaN whose trailing field's low 29 bits are 0: r's sign, exponent field 255, the high 23 bits of r's
        trailing field, and the quiet bit (bit 22) set; under A2 that is the input with its quiet bit set, the
        pattern SPEC32 names for a NaN.
     N4 r = a finite nonzero number with exponent field 897 to 1150 (2^-126 <= |r| < 2^128) whose trailing field's
        low 29 bits are 0: r's sign, its exponent field minus 896, the high 23 bits of its trailing field.
   The cases that cannot occur under A1 and A2, each refused with its own code, which the sweep counts:
     R1 IB32_R_NAN_LOW: a NaN whose trailing field's low 29 bits are not all 0 (no binary32 NaN widens to it).
     R2 IB32_R_BIG: a finite number with exponent field above 1150 (|r| >= 2^128, beyond binary32).
     R3 IB32_R_SMALL: a finite nonzero number with exponent field below 897 (|r| < 2^-126, binary64 subnormals
        included): a binary32 subnormal result is excluded by A1, so this caller does not narrow to one.
     R4 IB32_R_INEXACT: a finite number in range whose trailing field's low 29 bits are not all 0 (it would need
        rounding).
   The tests run in the order N1, N2, R1, N3, R2, R3, R4, N4.

   PLANTS, IB32_PLANT 1 to 5, for the sweep only (0, the default, is the caller): 1 a zero result's sign dropped (N1
   gives +0); 2 on a NaN result the input pattern u in place of N3 (the input's NaN payload with its quiet bit as it
   came, instead of the canonical quiet pattern); 3 N4's exponent one too large (minus 895); 4 bit 0 of r flipped
   when r is neither a zero nor an infinity (so R1 on a NaN result, R4 on a finite one); 5 r's exponent field raised
   by 128 when r is finite, nonzero and positive (R2), lowered by 300 when finite, nonzero and negative (R3).

   WHAT IT DOES NOT SHOW by itself: that A1 and A2 hold (the sweep measures their consequence, on its host);
   exception flags; another processor's NaN rule. */
#include <float.h>
#include <math.h>
#include <stdint.h>
#include <string.h>
#if !defined(FLT_EVAL_METHOD) || FLT_EVAL_METHOD != 0
#error "binary64 expressions must be evaluated in binary64 (FLT_EVAL_METHOD 0)"
#endif
#ifndef IB32_PLANT
#define IB32_PLANT 0
#endif
#if IB32_PLANT < 0 || IB32_PLANT > 5
#error "IB32_PLANT is 0 to 5"
#endif

#define IB32_OK 0
#define IB32_R_NAN_LOW 1
#define IB32_R_BIG 2
#define IB32_R_SMALL 3
#define IB32_R_INEXACT 4

#include "fc_text.h"

#define IB32_TRAIL 0xFFFFFFFFFFFFFull   /* the 52-bit trailing field */
#define IB32_LOW29 0x1FFFFFFFull        /* its low 29 bits, which no binary32 value sets */

uint64_t ib32_widen32(uint32_t u);
uint32_t ib32_narrow64(uint64_t r, int *why);
int ib32_floor32(uint32_t u, uint32_t *out);
int ib32_ceil32(uint32_t u, uint32_t *out);

static double ib32_dbl(uint64_t b) { double d; memcpy(&d, &b, 8); return d; }
static uint64_t ib32_bits(double d) { uint64_t b; memcpy(&b, &d, 8); return b; }

uint64_t ib32_widen32(uint32_t u) {
  uint64_t s = (uint64_t)(u >> 31) << 63;
  uint32_t e = (u >> 23) & 0xFFu, m = u & 0x7FFFFFu, p = 0u;
  if (e == 255u)                                                         /* an infinity or a NaN */
    return s | 0x7FF0000000000000ull | (m != 0u ? 0x8000000000000ull : 0u) | ((uint64_t)m << 29);
  if (e != 0u) return s | ((uint64_t)(e + 896u) << 52) | ((uint64_t)m << 29);   /* a normal number */
  if (m == 0u) return s;                                                 /* a zero */
  while ((m >> (p + 1u)) != 0u) p++;                                     /* a subnormal: 2^p <= m < 2^(p+1) */
  return s | ((uint64_t)(p + 874u) << 52) | (((uint64_t)m << (52u - p)) & IB32_TRAIL);
}

uint32_t ib32_narrow64(uint64_t r, int *why) {
  uint32_t s = (uint32_t)(r >> 63) << 31, e = (uint32_t)(r >> 52) & 0x7FFu;
  uint64_t t = r & IB32_TRAIL, low = r & IB32_LOW29;
  *why = IB32_OK;
#if IB32_PLANT == 1
  if (e == 0u && t == 0u) return 0u;                                    /* plant 1: N1 without the sign */
#else
  if (e == 0u && t == 0u) return s;                                     /* N1 */
#endif
  if (e == 2047u && t == 0u) return s | 0x7F800000u;                    /* N2 */
  if (e == 2047u && low != 0u) { *why = IB32_R_NAN_LOW; return 0x7FC00000u; }   /* R1 */
  if (e == 2047u) return s | 0x7FC00000u | (uint32_t)(t >> 29);        /* N3 */
  if (e > 1150u) { *why = IB32_R_BIG; return 0x7FC00000u; }             /* R2 */
  if (e < 897u) { *why = IB32_R_SMALL; return 0x7FC00000u; }            /* R3 */
  if (low != 0u) { *why = IB32_R_INEXACT; return 0x7FC00000u; }         /* R4 */
#if IB32_PLANT == 3
  return s | ((e - 895u) << 23) | (uint32_t)(t >> 29);                  /* plant 3: N4, exponent one too large */
#else
  return s | ((e - 896u) << 23) | (uint32_t)(t >> 29);                  /* N4 */
#endif
}

/* The result r of the callee, narrowed; u is read only by plant 2. */
static int ib32_finish(uint32_t u, uint64_t r, uint32_t *out) {
  int why;
  uint32_t o;
#if IB32_PLANT == 4
  { uint64_t a = r & 0x7FFFFFFFFFFFFFFFull; if (a != 0u && a != 0x7FF0000000000000ull) r ^= 1u; }
#elif IB32_PLANT == 5
  { uint64_t a = r & 0x7FFFFFFFFFFFFFFFull;
    if (a != 0u && (a >> 52) != 2047u) r = (r >> 63) ? r - (300ull << 52) : r + (128ull << 52); }
#endif
  o = ib32_narrow64(r, &why);
#if IB32_PLANT == 2
  if (((r >> 52) & 0x7FFu) == 2047u && (r & IB32_TRAIL) != 0u) o = u;   /* plant 2: the input, not N3 */
#endif
  (void)u;
  *out = o;
  return why;
}

int ib32_floor32(uint32_t u, uint32_t *out) {
  return ib32_finish(u, ib32_bits(mk_floor32(ib32_dbl(ib32_widen32(u)))), out);
}

int ib32_ceil32(uint32_t u, uint32_t *out) {
  return ib32_finish(u, ib32_bits(mk_ceil32(ib32_dbl(ib32_widen32(u)))), out);
}
