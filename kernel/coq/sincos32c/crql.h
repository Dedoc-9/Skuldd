/* crql.h (2026-11-28, scratch; sheet items LB-1 (a) and LB-2 (c)): the correctly rounded turns kernel crq.h, sine and
   cosine of 2 pi x on 32-bit patterns, with every 128-bit word held as eight 16-bit limbs in 32-bit unsigned words.
   THIRD VERSION (2026-11-29, scratch; ruling SR-1 (a)): the plain build of the second version (sha256
   ae011dec...a064), written out: its plant blocks and its four hook macros are gone, and each use of a hook is
   replaced by what it expanded to there.
   SECOND VERSION (the first is kept as v1/crql.h, sha256 3fc13009...ed9a): no step may lean on a 32-bit word
   dropping bits, or a wider or checked integer would compute something else. The first version's crql_bits32 had
   one left shift that did; it is cut to 16 bits first now.
   One text, compiled by clang as C and by DXC as HLSL. Unsigned 32-bit integers only: no signed integer, no 64-bit
   integer, no division or remainder, no floating-point operation, no intrinsic. It follows crq.h step for step;
   each routine here stands for one 128-bit operation there.
   What keeps it exact (ARGUED here; the comparison with crq.h on every input is the measurement):
     - a limb is below 2^16, so a product of two limbs is below 2^32; it is split into two 16-bit halves before it
       is added, and a column of sixteen halves and a carry stays below 2^21;
     - every shift count is below 32 (variable ones: at most 24 in the decode, at most 16 in the limb routines),
       and no left shift, sum, product or difference leaves the 32-bit word;
     - a subtraction never borrows out and a product never carries out of 128 bits (the Coq lemma L10 proves this
       for the 128-bit program; that it carries over to limbs is by this file's argument until a lemma L11).
   Written by the assistant. */
#ifndef CRQL_H
#define CRQL_H
#ifdef __HLSL_VERSION
#define FN
#define UNROLL [unroll]
#define LOOP [loop]
#define U32(c) ((uint)(c))
#else
#include <stdint.h>
typedef uint32_t uint;
#define FN static inline
#define UNROLL
#define LOOP
#define U32(c) ((uint)((c) ? 1u : 0u))
#endif

struct crql_w { uint l[8]; };                              /* a 128-bit word: l[0] is the least significant limb */
struct crql_r { uint s; uint c; };                         /* the two results */
#ifndef __HLSL_VERSION
typedef struct crql_w crql_w;
typedef struct crql_r crql_r;
#endif
#include "crql_consts.inc"

/* floor(a * b / 2^128), exact: crq_mulhi */
FN crql_w crql_mulhi(crql_w a, crql_w b) {
  uint col[16];
  UNROLL for (uint z = 0u; z < 16u; z++) { col[z] = 0u; }
  UNROLL for (uint i = 0u; i < 8u; i++) {
    UNROLL for (uint k = 0u; k < 8u; k++) {
      uint p = a.l[i] * b.l[k];
      col[i + k] += p & 0xFFFFu;
      col[i + k + 1u] += p >> 16u;
    }
  }
  uint carry = 0u;
  UNROLL for (uint j = 0u; j < 8u; j++) { carry = (col[j] + carry) >> 16u; }
  crql_w r;
  UNROLL for (uint t = 0u; t < 8u; t++) {
    uint s = col[t + 8u] + carry;
    r.l[t] = s & 0xFFFFu;
    carry = s >> 16u;
  }
  return r;
}

/* a - b for a >= b */
FN crql_w crql_sub(crql_w a, crql_w b) {
  crql_w r;
  uint borrow = 0u;
  UNROLL for (uint j = 0u; j < 8u; j++) {
    uint d = a.l[j] + 0x10000u - b.l[j] - borrow;
    r.l[j] = d & 0xFFFFu;
    borrow = 1u - (d >> 16u);
  }
  return r;
}

/* un * 2^s as a word, for un below 2^24, s at most 125 and the product below 2^128: (u128)un << s */
FN crql_w crql_shl24(uint un, uint s) {
  uint q = s >> 4u, r = s & 15u;
  uint v0 = ((un & 0xFFFFu) << (r)), v1 = ((un >> 16u) << (r));
  uint x1 = v1 + (v0 >> 16u);
  uint w0 = v0 & 0xFFFFu, w1 = x1 & 0xFFFFu, w2 = x1 >> 16u;
  crql_w U;
  UNROLL for (uint j = 0u; j < 8u; j++) {
    U.l[j] = (j == q) ? w0 : ((j == q + 1u) ? w1 : ((j == q + 2u) ? w2 : 0u));
  }
  return U;
}

/* floor(g / 2^24): g >> 24 */
FN crql_w crql_shr24(crql_w g) {
  crql_w r;
  UNROLL for (uint j = 0u; j < 6u; j++) {
    r.l[j] = ((g.l[j + 1u] >> 8u) | ((g.l[j + 2u]) << (8u))) & 0xFFFFu;
  }
  r.l[6] = g.l[7] >> 8u;
  r.l[7] = 0u;
  return r;
}

/* un * t for un below 2^24 and t below 2^104, the product below 2^128: (u128)un * t */
FN crql_w crql_mul24(uint un, crql_w t) {
  uint u0 = un & 0xFFFFu, u1 = un >> 16u;
  uint col[9];
  UNROLL for (uint z = 0u; z < 9u; z++) { col[z] = 0u; }
  UNROLL for (uint j = 0u; j < 7u; j++) {
    uint p0 = u0 * t.l[j], p1 = u1 * t.l[j];
    col[j] += p0 & 0xFFFFu;
    col[j + 1u] += (p0 >> 16u) + (p1 & 0xFFFFu);
    col[j + 2u] += p1 >> 16u;
  }
  crql_w r;
  uint carry = 0u;
  UNROLL for (uint k = 0u; k < 8u; k++) {
    uint s = col[k] + carry;
    r.l[k] = s & 0xFFFFu;
    carry = s >> 16u;
  }
  return r;
}

/* the number of bits of v, for v below 2^16; 0 for v = 0 */
FN uint crql_bitlen16(uint v) {
  uint n = 0u;
  UNROLL for (uint i = 0u; i < 16u; i++) { n += U32(v >= ((1u) << (i))); }
  return n;
}
/* the number of bits of P; 0 for P = 0: crq_bitlen */
FN uint crql_bitlen(crql_w P) {
  uint top = 0u, at = 0u;
  UNROLL for (uint j = 0u; j < 8u; j++) {
    if (P.l[j] != 0u) { top = P.l[j]; at = j; }
  }
  return 16u * at + crql_bitlen16(top);
}

/* bits s .. s + 31 of P (zero above bit 127), for s at most 126 */
FN uint crql_bits32(crql_w P, uint s) {
  uint i = s >> 4u, r = s & 15u, a = 0u, b = 0u, c = 0u;
  UNROLL for (uint j = 0u; j < 8u; j++) {
    if (j == i) { a = P.l[j]; }
    if (j == i + 1u) { b = P.l[j]; }
    if (j == i + 2u) { c = P.l[j]; }
  }
  /* the low r bits of c belong at bits 32 - r .. 31: they are cut to 16 bits before the last shift, so that
     shift drops nothing (the first version shifted first and let the 32-bit word drop the rest) */
  return ((a | ((b) << (16u))) >> (r)) | ((((c) << (16u - r)) & 0xFFFFu) << (16u));
}

/* P / 2^sh to the nearest whole number, a half upward, for 1 <= sh <= 127 and a quotient below 2^31: crq_cut.
   The window v holds the quotient above its lowest bit, which is the rounding bit (rem >= half in crq.h). */
FN uint crql_cut(crql_w P, uint sh) {
  uint v = crql_bits32(P, sh - 1u);
  uint m = v >> 1u;
  if ((v & 1u) != 0u) { m = m + 1u; }
  return m;
}

/* the binary32 pattern (sign bit clear) nearest to P / 2^nq, for P of at least 25 bits: crq_round with Q = -nq */
FN uint crql_round(crql_w P, uint nq) {
  uint L = crql_bitlen(P);
  if (L + 125u >= nq) {                                    /* e2 = L - 1 - nq is at least -126: a normal result */
    uint m = crql_cut(P, L - 24u);
    uint be = L + 126u - nq;                               /* e2 + 127 */
    if (m == 0x1000000u) { m = 0x800000u; be = be + 1u; }
    return ((be) << (23u)) | (m & 0x7FFFFFu);
  }
  return crql_cut(P, nq - 149u);                           /* a subnormal: whole multiples of 2^-149 */
}

FN crql_w crql_row_a(uint j) {
  crql_w r;
  UNROLL for (uint i = 0u; i < 8u; i++) { r.l[i] = CRQL_A[j][i]; }
  return r;
}
FN crql_w crql_row_b(uint j) {
  crql_w r;
  UNROLL for (uint i = 0u; i < 8u; i++) { r.l[i] = CRQL_B[j][i]; }
  return r;
}

/* crq_sincos */
FN crql_r crql_sincos(uint p) {
  crql_r o;
  uint sgn = p >> 31u, E = (p >> 23u) & 255u, F = p & 0x7FFFFFu;
  if (E == 255u) {
    o.s = 0x7FC00000u; o.c = 0x7FC00000u;
    return o;
  }
  uint m = (E != 0u) ? (F | 0x800000u) : F;
  if (m == 0u || E >= 150u) { o.s = ((sgn) << (31u)); o.c = 0x3F800000u; return o; }   /* whole turns */
  uint k = (E != 0u) ? (150u - E) : 149u;                  /* x = m / 2^k, k in 1 .. 149 */
  uint n = m;                                              /* the turn fraction is n / 2^k */
  if (k < 24u) { n = m & (((1u) << (k)) - 1u); }
  uint q = 0u, n1 = n;                                     /* quadrant, and the rest n1 / 2^k in [0, 1/4) */
  if (k == 1u) { q = 2u * n; n1 = 0u; }
  else if (k < 26u) { q = n >> (k - 2u); n1 = n & (((1u) << (k - 2u)) - 1u); }
  uint swap = 0u, un = n1;                                 /* u = un / 2^k in [0, 1/8] */
  if (k >= 3u && k < 27u) {
    if (n1 > ((1u) << (k - 3u))) { swap = 1u; un = ((1u) << (k - 2u)) - n1; }
  }
  uint f = swap ^ (q & 1u);                                /* 1: the sine comes from cos(2 pi u), the cosine from sin */
  uint sneg = sgn ^ U32(q >= 2u), cneg = U32(q == 1u || q == 2u);
  if (un == 0u) {                                          /* exact points: sin(2 pi u) = 0, cos(2 pi u) = 1 */
    o.s = (f != 0u) ? (0x3F800000u | ((sneg) << (31u))) : ((sgn) << (31u));
    o.c = (f != 0u) ? 0u : (0x3F800000u | ((cneg) << (31u)));
    return o;
  }
  crql_w W;                                                /* w = u^2 as a fraction of 2^128, rounded down */
  UNROLL for (uint z = 0u; z < 8u; z++) { W.l[z] = 0u; }
  if (k <= 128u) { crql_w U = crql_shl24(un, 128u - k); W = crql_mulhi(U, U); }
  uint ns = CRQL_NS;
  crql_w g = crql_row_a(ns - 1u);
  LOOP for (uint ta = 0u; ta + 1u < ns; ta++) { g = crql_sub(crql_row_a(ns - 2u - ta), crql_mulhi(g, W)); }
  crql_w h = crql_row_b(CRQL_NC - 1u);
  LOOP for (uint tb = 0u; tb + 1u < CRQL_NC; tb++) { h = crql_sub(crql_row_b(CRQL_NC - 2u - tb), crql_mulhi(h, W)); }
  crql_w Psin = crql_mul24(un, crql_shr24(g));             /* sin(2 pi u) is about Psin * 2^(-96 - k) */
  uint rs = crql_round(Psin, 96u + k), rc = crql_round(h, 120u);
  uint smag = (f != 0u) ? rc : rs, cmag = (f != 0u) ? rs : rc;
  o.s = smag | ((sneg) << (31u));
  o.c = cmag | ((cneg) << (31u));
  return o;
}
#endif
