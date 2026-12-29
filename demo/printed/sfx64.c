/* SPDX-License-Identifier: AGPL-3.0-only */
/* sfx64.c: runs the printed C text kernel/coq/sf64c/printed/sfx64.inc beside this computer's own 64-bit arithmetic.
   sfx64 N: N pseudo-random inputs for each of ten functions; one line a function; exit code 1 if any result differs.
   check_printed.py builds it with -DPRINTED="<the text's path>". The text needs five names, defined here. */
#include <float.h>
#include <limits.h>
#include <math.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#if UINT_MAX != 4294967295u
#error "the text's meaning in Coq is that of C only where int has 32 bits"
#endif
typedef uint32_t uint;
typedef struct { uint r0, r1, r2, r3, r4; } sfx_t;
#define SFX_ZERO {0u, 0u, 0u, 0u, 0u}
#define FN static
#define U32(c) ((uint)((c) ? 1u : 0u))
#include PRINTED

static uint64_t state = 88172645463325252u;
static uint64_t rnd(void)
{
  state ^= state << 13; state ^= state >> 7; state ^= state << 17;
  return state * 2685821657736338717u;
}
/* of 16 patterns: 5 any, 6 within 65 powers of two of the pattern near, 2 within 4 units of it, 2 with zeros at the
   end, 1 a corner (zeros, the smallest, infinities, NaN, the largest, the smallest normal) */
static uint64_t pick(uint64_t near_)
{
  static const uint64_t corner[8] = {0, UINT64_C(1) << 63, 1, UINT64_C(0x7FF0000000000000),
    UINT64_C(0xFFF0000000000000), UINT64_C(0x7FF8000000000000), UINT64_C(0x7FEFFFFFFFFFFFFF),
    UINT64_C(0x0010000000000000)};
  uint64_t r = rnd(), k = rnd() >> 60, sf = r & UINT64_C(0x800FFFFFFFFFFFFF);
  int64_t e;
  if (k < 5) return r;
  if (k < 11) {
    e = (int64_t)((near_ >> 52) & 2047) + (int64_t)(rnd() % 131) - 65;
    return sf | ((uint64_t)(e < 0 ? 0 : e > 2047 ? 2047 : e) << 52);
  }
  if (k < 13) return (near_ ^ (r & (UINT64_C(1) << 63))) + rnd() % 9 - 4;
  if (k < 15) return (sf & ~((UINT64_C(1) << rnd() % 53) - 1)) | (near_ & UINT64_C(0x7FF0000000000000));
  return corner[r & 7];
}
static uint64_t whole(sfx_t a) { return ((uint64_t)a.r0 << 32) | a.r1; }
static uint64_t bits(double z) { uint64_t p; memcpy(&p, &z, 8); return z != z ? UINT64_C(0x7FF8000000000000) : p; }
static uint32_t bits32(float z) { uint32_t p; memcpy(&p, &z, 4); return z != z ? 0x7FC00000u : p; }

int main(int argc, char **argv)
{
  enum { ADD, SUB, MUL, DIV, SQRT, FLIP, MAG, CMP3, NARROW, WIDEN, K };
  static const char *const name[K] = {"add", "sub", "mul", "div", "sqrt", "flip", "mag", "cmp3", "narrow", "widen"};
  unsigned long n = argc == 2 ? strtoul(argv[1], NULL, 10) : 0, i, off[K] = {0};
  int k, any = 0;
  if (FLT_EVAL_METHOD != 0 || sizeof(double) != 8 || n == 0) {
    puts("sfx64: needs N, and a compiler that keeps 64-bit results in 64 bits (FLT_EVAL_METHOD 0)");
    return 2;
  }
  for (i = 0; i < n; i++) {
    uint64_t a = pick(rnd()), b = pick(a), x[K], z[K];
    uint32_t f = (uint32_t)(a >> 29) ^ (uint32_t)b;
    uint ah = (uint)(a >> 32), al = (uint)a, bh = (uint)(b >> 32), bl = (uint)b;
    volatile double A, B;
    volatile float F;
    double a_, b_;
    float f_;
    memcpy(&a_, &a, 8); memcpy(&b_, &b, 8); memcpy(&f_, &f, 4);
    A = a_; B = b_; F = f_;
    x[ADD] = whole(sfx_add(ah, al, bh, bl, 52u, 11u));               z[ADD] = bits(A + B);
    x[SUB] = whole(sfx_sub(ah, al, bh, bl, 52u, 11u));               z[SUB] = bits(A - B);
    x[MUL] = whole(sfx_mul(ah, al, bh, bl));                         z[MUL] = bits(A * B);
    x[DIV] = whole(sfx_div(ah, al, bh, bl));                         z[DIV] = bits(A / B);
    x[SQRT] = whole(sfx_sqrt(ah, al));                               z[SQRT] = bits(sqrt(A));
    x[FLIP] = whole(sfx_flip(ah, al, 52u, 11u));                     z[FLIP] = a ^ (UINT64_C(1) << 63);
    x[MAG] = whole(sfx_mag(ah, al, 52u, 11u));                       z[MAG] = a & ~(UINT64_C(1) << 63);
    x[CMP3] = sfx_cmp3(ah, al, bh, bl, 52u, 11u).r0;                 z[CMP3] = A < B ? 0 : A == B ? 1 : A > B ? 2 : 3;
    x[NARROW] = sfx_conv(ah, al, 52u, 11u, 23u, 8u).r1;              z[NARROW] = bits32((float)A);
    x[WIDEN] = whole(sfx_conv(0u, f, 23u, 8u, 52u, 11u));            z[WIDEN] = bits((double)F);
    for (k = 0; k < K; k++) off[k] += x[k] != z[k];
  }
  for (k = 0; k < K; k++) {
    printf("%s %lu %lu\n", name[k], n, off[k]);
    any |= off[k] != 0;
  }
  return any;
}
