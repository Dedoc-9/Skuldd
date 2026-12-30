/* crqf.c: the sine and cosine of 2 pi x on 32-bit binary32 patterns, in whole-number arithmetic only, in two tiers: a
   short check on 64-bit words that answers most inputs, and the exact kernel crql.h for the rest.
   THIRD VERSION (2026-12-30): new comments; its tokens are those of the second (2026-11-29, sha256 1b63a06c...2d05).
     void crqf_sincos(uint32_t p, uint32_t *s, uint32_t *c);
     void crqf_sincos_batch(const uint32_t *p, uint32_t *s, uint32_t *c, size_t n);   (p, s, c must not overlap)
   p is the pattern of x and not the number: copy the bits of a float with memcpy first. int and unsigned int must
   have 32 bits.
   Tier 1. The pattern is taken apart and folded to an eighth of a turn as in crql.h. A NaN, an infinity and every
   multiple of a quarter turn are answered at once. For the rest a row of the table crqf_plan.inc names two 48-bit
   checks, nsin and ncos of CRQ_NDefs.v, written here on 64-bit words (a number below 2^128 as two of them). A yes means
   that the true value is clear of every point halfway between two binary32 numbers near it (nsin_sound and ncos_sound
   of CRQ_Narrow.v). If both say yes, tier 1 gives both results. Tier 2. If either says no, or a value leaves the range
   written here, crql.h gives both results.
   WHAT IS PROVED (CRQF_Fast.v proves CRQF_FAST of CRQF_Fast_Statement.v) is about crqfc, a copy of this text made by
   hand in Coq: at every 32-bit pattern no step leaves its range, but for the three low words that wrap on purpose, in
   crqf_mul, crqf_shl and crqf_add; and the two results are those of the kernel crq of CRQ_Kernel.v. That these are the
   nearest numbers is a theorem about crq. That crqfc follows this text is by reading. crqf_sincos_batch is not in the
   copy.
   No floating-point type or operation, no unsigned __int128, no intrinsic. Written by the assistant. */
#include <stddef.h>
#include <stdint.h>
#include "crql.h"
#include "crqf_plan.inc"

typedef struct { uint64_t hi, lo; } crqf_w;                /* a whole number below 2^128 */

/* a * b exactly, from four products of 32-bit halves */
static crqf_w crqf_mul(uint64_t a, uint64_t b) {
  uint64_t a0 = a & 0xFFFFFFFFu, a1 = a >> 32, b0 = b & 0xFFFFFFFFu, b1 = b >> 32;
  uint64_t p00 = a0 * b0, p01 = a0 * b1, p10 = a1 * b0, p11 = a1 * b1;
  uint64_t mid = (p00 >> 32) + (p01 & 0xFFFFFFFFu) + (p10 & 0xFFFFFFFFu);
  crqf_w r;
  r.lo = (mid << 32) | (p00 & 0xFFFFFFFFu);
  r.hi = p11 + (p01 >> 32) + (p10 >> 32) + (mid >> 32);
  return r;
}
/* the low 64 bits of floor(x / 2^s), 0 <= s < 128 */
static uint64_t crqf_shr(crqf_w x, unsigned s) {
  if (s == 0u) return x.lo;
  if (s < 64u) return (x.lo >> s) | (x.hi << (64u - s));
  return x.hi >> (s - 64u);
}
/* x * 2^s for x below 2^27 and s at most 100 */
static crqf_w crqf_shl(uint64_t x, unsigned s) {
  crqf_w r;
  if (s == 0u) { r.hi = 0u; r.lo = x; }
  else if (s < 64u) { r.hi = x >> (64u - s); r.lo = x << s; }
  else { r.hi = x << (s - 64u); r.lo = 0u; }
  return r;
}
static crqf_w crqf_add(crqf_w x, uint64_t e) {             /* x + e, x below 2^127 */
  crqf_w r;
  r.lo = x.lo + e;
  r.hi = x.hi + (r.lo < e ? 1u : 0u);
  return r;
}
static int crqf_lt(crqf_w a, crqf_w b) { return a.hi < b.hi || (a.hi == b.hi && a.lo < b.lo); }
static int crqf_log2(uint64_t x) {                         /* floor(log2 x) for x > 0 */
  int r = 0;
  if (x >> 32) { x >>= 32; r += 32; }
  if (x >> 16) { x >>= 16; r += 16; }
  if (x >> 8) { x >>= 8; r += 8; }
  if (x >> 4) { x >>= 4; r += 4; }
  if (x >> 2) { x >>= 2; r += 2; }
  if (x >> 1) { r += 1; }
  return r;
}
/* CRQ_Kernel.cut P sh for P >= 0, sh >= 1, a quotient below 2^63: the low sh bits reach half when bit sh - 1 is set */
static uint64_t crqf_cut(crqf_w P, int sh) {
  uint64_t v = crqf_shr(P, (unsigned)(sh - 1));
  return (v >> 1) + (v & 1u);
}

/* CRQ_NDefs.e_chk P Q E for P > 0; on a yes, the positive pattern of the value of e_cand P Q */
static int crqf_chk(crqf_w P, int Q, uint64_t E, uint32_t *pat) {
  int L, sh, e, st;
  uint64_t N;
  if (P.hi == 0u && P.lo == 0u) return 0;
  L = P.hi ? 64 + crqf_log2(P.hi) : crqf_log2(P.lo);       /* Z.log2 P */
  if (L + Q >= -126) {
    sh = L - 23;
    if (sh < 1) return 0;                                   /* outside this transcription: tier 2 */
    N = crqf_cut(P, sh);
    if (N == 16777216u) { N = 8388608u; e = L - 22 + Q; } else { e = L - 23 + Q; }
  } else {
    sh = -149 - Q;
    if (sh < 1 || sh > 127) return 0;
    N = crqf_cut(P, sh);
    e = -149;
  }
  if (!((N >= 8388608u && N < 16777216u && e >= -149 && e <= 104) ||
        (N > 0u && N < 8388608u && e == -149))) return 0;   /* e_norm32b N e */
  if (!(Q <= e - 2)) return 0;
  st = e - 1 - Q;                                           /* at least 1 */
  if (st > 100) return 0;
  {
    crqf_w thi = crqf_shl(2u * N + 1u, (unsigned)st);       /* e_thi N e Q */
    crqf_w tlo = (N == 8388608u && e > -149) ? crqf_shl(4u * N - 1u, (unsigned)(st - 1))
                                             : crqf_shl(2u * N - 1u, (unsigned)st);   /* e_tlo N e Q */
    if (!crqf_lt(crqf_add(tlo, E), P)) return 0;
    if (!crqf_lt(crqf_add(P, E), thi)) return 0;
  }
  *pat = (uint32_t)(((uint32_t)(e + 149) << 23) + (uint32_t)N);
  return 1;
}

/* CRQ_NDefs.hornerE 48 (firstn n cs) W; 0 when a step leaves [0, 2^64) (the Coq value is then not computed here) */
static int crqf_horner(const uint64_t *cs, unsigned n, uint64_t W, uint64_t *out) {
  uint64_t g = cs[n - 1u];
  unsigned i;
  for (i = n - 1u; i > 0u; i--) {
    crqf_w t = crqf_mul(g, W);
    uint64_t d;
    if (t.hi >> 48) return 0;
    d = (t.hi << 16) | (t.lo >> 48);                        /* Z.shiftr (g * W) 48 */
    if (d > cs[i - 1u]) return 0;
    g = cs[i - 1u] - d;
  }
  *out = g;
  return 1;
}
static uint64_t crqf_w48(uint32_t un, int k) {             /* CRQ_NDefs.w48 un k, for k >= 24 */
  int s = 2 * k - 48;
  uint64_t q = (uint64_t)un * un;
  return s >= 64 ? 0u : q >> s;
}
/* un <= 2^(k - 3 - j) with 0 <= k - 3 - j: the range clause of nsin and ncos */
static int crqf_pre(unsigned j, uint32_t un, int k) {
  int r = k - 3 - (int)j;
  if (r < 0) return 0;
  return r >= 31 || un <= (1u << r);
}
/* CRQ_NDefs.nsin n j un k, with bs = 525 + rem48 A48 n j from the plan */
static int crqf_nsin(unsigned n, unsigned j, uint32_t bs, uint32_t un, int k, uint32_t *pat) {
  uint64_t g;
  if (!crqf_pre(j, un, k)) return 0;
  if (!crqf_horner(CRQF_A48, n, crqf_w48(un, k), &g)) return 0;
  return crqf_chk(crqf_mul((uint64_t)un, g), -48 - k, 2u * ((uint64_t)un * bs), pat);
}
/* CRQ_NDefs.ncos n j un k, with bc = 525 + rem48 B48 n j from the plan */
static int crqf_ncos(unsigned n, unsigned j, uint32_t bc, uint32_t un, int k, uint32_t *pat) {
  crqf_w P;
  uint64_t h;
  if (!crqf_pre(j, un, k)) return 0;
  if (!crqf_horner(CRQF_B48, n, crqf_w48(un, k), &h)) return 0;
  P.hi = 0u;
  P.lo = h;
  return crqf_chk(P, -48, 2u * (uint64_t)bc, pat);
}
static unsigned crqf_cell(uint32_t m) {                    /* m's place in CRQF_K26, 0 < m <= 2^23 */
  return m < 0x100000u ? (unsigned)crqf_log2(m) : 19u + (m >> 20);
}

/* tier 1: 1 when the results are set (a special input, an exact point, or both checks said yes), 0 for tier 2 */
static int crqf_fast(uint32_t p, uint32_t *ps, uint32_t *pc) {
  uint32_t sgn = p >> 31, E = (p >> 23) & 255u, F = p & 0x7FFFFFu;
  uint32_t m, n, q, n1, swap, un, f, sneg, cneg, mm, S = 0u, C = 0u;
  int ex, k, kk, ys, yc;
  const crqf_par *pr;
  if (E == 255u) { *ps = 0x7FC00000u; *pc = 0x7FC00000u; return 1; }
  m = E ? (F | 0x800000u) : F;
  ex = E ? (int)E - 150 : -149;                             /* x = m * 2^ex */
  if (m == 0u || ex >= 0) { *ps = sgn << 31; *pc = 0x3F800000u; return 1; }   /* a whole number of turns */
  k = -ex;                                                  /* 1 .. 149 */
  n = k < 24 ? (m & ((1u << k) - 1u)) : m;                  /* the turn fraction is n / 2^k */
  if (k == 1) { q = 2u * n; n1 = 0u; }
  else if (k - 2 >= 24) { q = 0u; n1 = n; }
  else { q = n >> (k - 2); n1 = n & ((1u << (k - 2)) - 1u); }
  swap = 0u;
  un = n1;                                                  /* u = un / 2^k in [0, 1/8] */
  if (k >= 3 && k - 3 < 24 && n1 > (1u << (k - 3))) { swap = 1u; un = (1u << (k - 2)) - n1; }
  f = swap ^ (q & 1u);                                      /* 1: the sine comes from cos(2 pi u) */
  sneg = sgn ^ (q >= 2u ? 1u : 0u);
  cneg = (q == 1u || q == 2u) ? 1u : 0u;
  if (un == 0u) {                                           /* exact points */
    *ps = f ? (0x3F800000u | (sneg << 31)) : (sgn << 31);
    *pc = f ? 0u : (0x3F800000u | (cneg << 31));
    return 1;
  }
  mm = un;
  kk = k;
  if (k <= 26) { mm = un << (26 - k); kk = 26; pr = &CRQF_K26[crqf_cell(mm)]; }   /* 0 < mm <= 2^23 */
  else if (k <= 43) pr = &CRQF_ROW[k - 26];
  else if (un >= 0x800000u) pr = &CRQF_ROW[18];             /* G: k = 44 .. 149 */
  else pr = &CRQF_ROW[19];                                  /* U: k = 149, a subnormal input */
  ys = crqf_nsin(pr->ns, pr->js, pr->bs, mm, kk, &S);
  yc = crqf_ncos(pr->nc, pr->jc, pr->bc, mm, kk, &C);
  if (!(ys && yc)) { ; return 0; }
  *ps = (f ? C : S) | (sneg << 31);
  *pc = (f ? S : C) | (cneg << 31);
  return 1;
}

void crqf_sincos(uint32_t p, uint32_t *s, uint32_t *c) {
  if (!crqf_fast(p, s, c)) {
    crql_r r = crql_sincos(p);
    *s = r.s;
    *c = r.c;
  }
}

/* tier 1 over a block of up to 256 inputs, then tier 2 for the block's misses */
void crqf_sincos_batch(const uint32_t *p, uint32_t *s, uint32_t *c, size_t n) {
  size_t i = 0u;
  while (i < n) {
    size_t blk = n - i < 256u ? n - i : 256u, nx = 0u, t;
    uint16_t miss[256];
    for (t = 0u; t < blk; t++) {
      if (!crqf_fast(p[i + t], &s[i + t], &c[i + t])) miss[nx++] = (uint16_t)t;
    }
    for (t = 0u; t < nx; t++) {
      crql_r r = crql_sincos(p[i + miss[t]]);
      s[i + miss[t]] = r.s;
      c[i + miss[t]] = r.c;
    }
    i += blk;
  }
}
