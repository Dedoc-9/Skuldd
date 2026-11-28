/* SPDX-License-Identifier: AGPL-3.0-only */
/* ib32_sweep.c: the sweep of all 32 output bits of floor32 and ceil32 through the integer-bit caller ib32_caller.c,
   on all 2^32 binary32 patterns, ruling IB-1 (a) for Skuldd's Push B. Written 2026-11-28 by an agent of the
   assistant, in the form of the A4 record sweep kernel/records/bits32/bits32_sweep.c (its design: SWEEP-SPEC
   sections 3 to 5). Frozen by sha256 in IB32-SWEEP-FROZEN.txt beside it before its first run; built and run only by
   run_ib32_sweep.sh, which compiles ib32_caller.c alone (to assembly, scanned, then assembled) and links it here.

   THE PROGRAM UNDER TEST. ib32_floor32 and ib32_ceil32 of ib32_caller.c: the input pattern widened to binary64 on
   integer bits, the C text that FCLINK states (the COQ TEXT lines of kernel/coq/fclink/sweep_fc2.c, which the runner
   copies into fc_text.h) applied, its result narrowed to binary32 on integer bits. A refusal of the caller counts as
   a mismatch in every row that compares its result.

   THE SPECIFICATION. spec32 below, SPEC32 of kernel/coq/bits32/BITS32_Statement.v transcribed in C unsigned 32-bit
   integers, is copied byte for byte from bits32_sweep.c, with that file's second integer text spec(), its integer
   reference iref() (which encodes with an integer-to-float conversion), its class function and its two bit copies;
   the runner compares each block by text with that file before any build. That spec32 is SPEC32 is ARGUED in
   kernel/records/bits32/TRANSCRIPTION.md (row B103 of BOUNDARIES.md), not proved.

   THE ROWS, all fixed in the want_ arrays below before the first run. For u from 0 to 2^32 - 1, floor32 and ceil32,
   counted per input class read from u's integer bits (finite, infinity, quiet NaN, signalling NaN): the class
   counts; the caller's result against spec32, all 32 bits; the caller's refusals, per code R1 to R4 (and a row for
   any other code, fixed at 0); the caller's result against the A4 record's path, the same C text called through C's
   (double)f and (float)d, written as bits32_sweep.c lines 164-167 write it (copied); ib32_widen32(u) against the 64
   bits of (double)f (floor32's pass only); spec32 against spec() on every pattern; spec32 against iref on every
   pattern that is not a NaN; and the environment row: MXCSR at start, rounding to nearest with DAZ and FTZ clear.
   OBSERVED, outside every verdict: the host floorf / ceilf against spec32 per class, and a table of chosen NaN inputs.

   PLANT (one build each). 0 none. 1 to 5: the caller built with IB32_PLANT 1 to 5 (its header says what each
   changes): 1 a zero result's sign dropped; 2 the input's NaN pattern returned instead of the canonical quiet
   pattern; 3 the narrowing's exponent one too large; 4 the callee's result perturbed in bit 0 (refusals R1 and R4);
   5 its exponent field moved out of binary32's range (refusals R2 and R3). 6: the caller as in 0, with
   denormals-are-zero and flush-to-zero set in MXCSR at start: the environment row must fail, and the comparison
   counts are those fixed for it below.
   Last line of each build: IB32 BUILD AS FIXED or IB32 BUILD NOT AS FIXED (exit 0 or 1); the runner's last line is
   the verdict.

   WHAT IT DOES NOT SHOW. That the C text is Coq's print of the shapes (FCLINK, a proof about its Coq model); that
   spec32 is SPEC32 (ARGUED, corroborated); anything for another compiler, flag set, processor, host, MXCSR state
   (but the one plant 6 sets) or binary; exception flags; that the caller's assumptions A1 and A2 hold anywhere but
   on the patterns and host it ran on. */
#include <float.h>
#include <math.h>
#include <stdint.h>
#include <stdio.h>
#include <string.h>
#include <xmmintrin.h>
#if !(defined(__x86_64__) || defined(_M_X64))
#error "x86-64 only: the environment row reads MXCSR"
#endif
#if !defined(FLT_EVAL_METHOD) || FLT_EVAL_METHOD != 0
#error "binary64 expressions must be evaluated in binary64 (FLT_EVAL_METHOD 0)"
#endif
#ifndef PLANT
#define PLANT 0
#endif
#if PLANT < 0 || PLANT > 6
#error "PLANT is 0 to 6"
#endif

/* The caller under test, compiled alone and linked with this file. */
uint64_t ib32_widen32(uint32_t u);
int ib32_floor32(uint32_t u, uint32_t *out);
int ib32_ceil32(uint32_t u, uint32_t *out);

/* The same four lines of kernel/coq/fclink/sweep_fc2.c, for the A4 record's path. */
#include "fc_text.h"

/* ---- verbatim: kernel/records/bits32/bits32_sweep.c lines 67-68 ---- */
static float bf(uint32_t u) { float f; memcpy(&f, &u, 4); return f; }
static uint32_t fb(float f) { uint32_t u; memcpy(&u, &f, 4); return u; }
/* ---- end verbatim ---- */
static uint64_t db(double d) { uint64_t b; memcpy(&b, &d, 8); return b; }

/* ---- verbatim: kernel/records/bits32/bits32_sweep.c lines 79-92 ---- */
static uint32_t iref(uint32_t u, int up) {
  uint32_t s = u >> 31, E = (u >> 23) & 0xFF, M = u & 0x7FFFFF;
  if (E == 0xFF) return u;                       /* infinity or NaN */
  if (E >= 150) return u;                        /* |x| >= 2^23: whole */
  if (E == 0 && M == 0) return u;                /* +0 or -0 */
  uint64_t m = (E == 0) ? M : (M | 0x800000u);   /* value = m * 2^(E' - 150), E' = max(E, 1) */
  int k = 150 - (E == 0 ? 1 : (int)E);           /* fractional bits, 1 .. 149 */
  uint64_t q = (k >= 64) ? 0 : (m >> k);
  int frac = (k >= 64) ? (m != 0) : ((m & ((1ull << k) - 1)) != 0);
  int away = frac && (up ? !s : s);              /* away from zero by one when the direction points away */
  uint64_t mag = q + (uint64_t)away;
  if (mag == 0) return s << 31;                  /* a zero result has the sign of x */
  return fb((float)mag) | (s << 31);             /* exact: mag <= 2^23 */
}
/* ---- end verbatim ---- */

/* ---- verbatim: kernel/records/bits32/bits32_sweep.c lines 96-110 ---- */
static uint32_t spec(uint32_t u, int up) {
  uint32_t s = u >> 31, E = (u >> 23) & 0xFFu, M = u & 0x7FFFFFu;
  if (E == 0xFFu) return (M == 0) ? u : (u | 0x400000u);   /* infinity unchanged; NaN: quiet bit set */
  if (E >= 150u) return u;                                  /* |x| >= 2^23: whole, unchanged */
  if (E == 0u && M == 0u) return u;                         /* +0, -0 unchanged */
  uint32_t m = (E == 0u) ? M : (M | 0x800000u);             /* |x| = m * 2^-k */
  uint32_t k = 150u - (E == 0u ? 1u : E);                   /* 1 .. 149 */
  uint32_t q = (k >= 24u) ? 0u : (m >> k);                  /* m < 2^24 */
  uint32_t frac = (k >= 24u) ? 1u : ((m & ((1u << k) - 1u)) != 0u);  /* m != 0 here */
  uint32_t away = frac & (up ? (s ^ 1u) : s);
  uint32_t mag = q + away;                                  /* 0 .. 2^23 */
  if (mag == 0u) return s << 31;
  uint32_t e = 0; while ((mag >> (e + 1u)) != 0u) e++;      /* e = floor(log2 mag), 0 .. 23 */
  return (s << 31) | ((e + 127u) << 23) | ((mag << (23u - e)) & 0x7FFFFFu);
}
/* ---- end verbatim ---- */

/* ---- verbatim: kernel/records/bits32/bits32_sweep.c lines 113-145 ---- */
/* SPEC32 of bits32/BITS32_Statement.v (sha256 c3e65cb7...3e53), line by line; ":n" is the statement's line n. P(n)
   is 2 ^ n, used only for n below 32. Z.div and Z.modulo by a power of two are / and %, exact on unsigned values. */
#define P(n) (1u << (n))
/* :88 join32 s m e = Bits.join_bits 23 8 s m e = Z.shiftl ((if s then 2 ^ 8 else 0) + e) 23 + m (Bits.v:37-38) */
static uint32_t join32(uint32_t s, uint32_t m, uint32_t e) { return ((s ? P(8) : 0u) + e) * P(23) + m; }
/* :87 split32 u = Bits.split_bits 23 8 u = (2 ^ 23 * 2 ^ 8 <=? u, u mod 2 ^ 23, (u / 2 ^ 23) mod 2 ^ 8)
   (Bits.v:77-80) */
static void split32(uint32_t u, uint32_t *s, uint32_t *mf, uint32_t *ef) {
  *s = (P(23) * P(8) <= u); *mf = u % P(23); *ef = (u / P(23)) % P(8);
}
/* Z.log2 z for z in 1 .. 2 ^ 23: the largest l with 2 ^ l <= z */
static uint32_t zlog2(uint32_t z) { uint32_t l = 0u; while ((z >> (l + 1u)) != 0u) l++; return l; }
/* :96-97 enc_int32 s mg = join32 s (mg * 2 ^ (23 - Z.log2 mg) - 2 ^ 23) (Z.log2 mg + 127) */
static uint32_t enc_int32(uint32_t s, uint32_t mg) {
  return join32(s, mg * P(23u - zlog2(mg)) - P(23), zlog2(mg) + 127u);
}
/* :99 SPEC32 up u; up = 0 is floor (false), up = 1 ceiling (true) */
static uint32_t spec32(int up, uint32_t u) {
  uint32_t s, mf, ef;
  split32(u, &s, &mf, &ef);                                              /* :100 */
  if (ef == 255u) return (mf == 0u) ? u : (u | P(22));                   /* :101 */
  else if (150u <= ef) return u;                                         /* :102 */
  else if (ef == 0u && mf == 0u) return u;                               /* :103 */
  else {
    uint32_t m = (ef == 0u) ? mf : mf + P(23);                           /* :105 */
    uint32_t k = 150u - (ef > 1u ? ef : 1u);                             /* :106 */
    uint32_t q = (k >= 24u) ? 0u : m / P(k);                             /* :107 (m < 2 ^ 24) */
    uint32_t r = (k >= 24u) ? m : m % P(k);                              /* :108, m mod 2 ^ k */
    int away = (r != 0u) && (up ? !s : s);                               /* :108 */
    uint32_t mg = q + (away ? 1u : 0u);                                  /* :109 */
    return (mg == 0u) ? join32(s, 0u, 0u) : enc_int32(s, mg);            /* :110 */
  }
}
/* ---- end verbatim ---- */

/* ---- verbatim: kernel/records/bits32/bits32_sweep.c lines 147-153 ---- */
enum { C_FIN, C_INF, C_QNAN, C_SNAN, NC };
static int cls(uint32_t u) {                     /* the class, from u's integer bits only */
  uint32_t E = (u >> 23) & 0xFFu, M = u & 0x7FFFFFu;
  if (E != 0xFFu) return C_FIN;
  if (M == 0u) return C_INF;
  return (M & 0x400000u) ? C_QNAN : C_SNAN;
}
/* ---- end verbatim ---- */

/* The A4 record's path: the same C text called through C's (double)f and (float)d. */
static uint32_t a4path(uint32_t u, int up) {
/* ---- verbatim: kernel/records/bits32/bits32_sweep.c lines 164-167 ---- */
  float f = bf(u);
  double x = (double)f;
  double d = up ? mk_ceil32(x) : mk_floor32(x); float p = (float)d;
  uint32_t pb = fb(p);
/* ---- end verbatim ---- */
  return pb;
}

static int caller(uint32_t u, int up, uint32_t *out) { return up ? ib32_ceil32(u, out) : ib32_floor32(u, out); }

int main(void) {
  /* Fixed before the first run; PREDICTIONS-ib32-sweep-run1.txt derives every number. Per build PLANT, per function
     {floor32, ceil32}: want_mis, the caller against spec32, and want_a4, the caller against the A4 path, each per
     class {finite, infinity, quiet NaN, signalling NaN}; want_ref, the refusals per code {R1, R2, R3, R4}. Per
     build, per class: want_wid, ib32_widen32 against (double)f (floor32's pass). F is the number of finite patterns
     whose floor (or ceiling) is a nonzero number, the same for both functions. */
#define F 3212836863ull
  static const uint64_t want_mis[7][2][NC] = {
    { {0, 0, 0, 0},                  {0, 0, 0, 0} },                         /* 0 none */
    { {1, 0, 0, 0},                  {1065353216, 0, 0, 0} },                /* 1 zero sign dropped */
    { {0, 0, 0, 8388606},            {0, 0, 0, 8388606} },                   /* 2 input NaN returned */
    { {F, 0, 0, 0},                  {F, 0, 0, 0} },                         /* 3 exponent off by one */
    { {F, 0, 8388608, 8388606},      {F, 0, 8388608, 8388606} },             /* 4 bit 0 of r flipped */
    { {F, 0, 0, 0},                  {F, 0, 0, 0} },                         /* 5 exponent out of range */
    { {0, 0, 0, 0},                  {0, 0, 0, 0} } };                       /* 6 DAZ and FTZ set */
  static const uint64_t want_ref[7][2][4] = {
    { {0, 0, 0, 0},                  {0, 0, 0, 0} },
    { {0, 0, 0, 0},                  {0, 0, 0, 0} },
    { {0, 0, 0, 0},                  {0, 0, 0, 0} },
    { {0, 0, 0, 0},                  {0, 0, 0, 0} },
    { {16777214, 0, 0, F},           {16777214, 0, 0, F} },
    { {0, 1073741824, 2139095039, 0}, {0, 2139095039, 1073741824, 0} },
    { {0, 0, 0, 0},                  {0, 0, 0, 0} } };
  static const uint64_t want_a4[7][2][NC] = {
    { {0, 0, 0, 0},                  {0, 0, 0, 0} },
    { {1, 0, 0, 0},                  {1065353216, 0, 0, 0} },
    { {0, 0, 0, 8388606},            {0, 0, 0, 8388606} },
    { {F, 0, 0, 0},                  {F, 0, 0, 0} },
    { {F, 0, 8388608, 8388606},      {F, 0, 8388608, 8388606} },
    { {F, 0, 0, 0},                  {F, 0, 0, 0} },
    { {8388607, 0, 0, 0},            {8388607, 0, 0, 0} } };
  static const uint64_t want_wid[7][NC] = {
    {0, 0, 0, 0}, {0, 0, 0, 0}, {0, 0, 0, 0}, {0, 0, 0, 0}, {0, 0, 0, 0}, {0, 0, 0, 0}, {16777214, 0, 0, 0} };
#undef F
  static const uint64_t want_class[NC] = { 4278190080ull, 2, 8388608, 8388606 };
  const char *cname[NC] = { "finite", "inf", "qNaN", "sNaN" };
  const char *rc[4] = { "nearest", "down", "up", "toward zero" };
#if PLANT == 6
  _mm_setcsr(_mm_getcsr() | 0x8040u);            /* plant 6: flush-to-zero and denormals-are-zero */
#endif
  unsigned csr = _mm_getcsr();
  int env_ok = (csr & 0xE040u) == 0u;
  int env_want = (PLANT != 6);
  int ok_all = (env_ok == env_want);
  printf("ib32_sweep PLANT=%d\n", PLANT);
  printf("environment: MXCSR 0x%04x at start (rounding %s, DAZ %s, FTZ %s)\n", csr, rc[(csr >> 13) & 3u],
         (csr & 0x0040u) ? "set" : "clear", (csr & 0x8000u) ? "set" : "clear");
  printf("  row nearest, DAZ and FTZ clear: %s | %s\n", env_ok ? "holds" : "fails",
         (env_ok == env_want) ? "as fixed" : "NOT AS FIXED");
  for (int up = 0; up < 2; up++) {
    uint64_t n = 0, ncls[NC] = {0}, mis[NC] = {0}, a4[NC] = {0}, wid[NC] = {0}, host[NC] = {0}, ref[5] = {0};
    uint64_t xs = 0, xi = 0;
    uint32_t first[NC] = {0}; int has[NC] = {0};
    uint32_t u = 0;
    do {
      int c = cls(u);
      uint32_t o = 0, w = spec32(up, u), pa = a4path(u, up);
      int why = caller(u, up, &o);
      ncls[c]++;
      if (why != 0) ref[(why >= 1 && why <= 4) ? why : 0]++;
      if (why != 0 || o != w) { mis[c]++; if (!has[c]) { first[c] = u; has[c] = 1; } }
      if (why != 0 || o != pa) a4[c]++;
      if (!up && ib32_widen32(u) != db((double)bf(u))) wid[c]++;
      if (w != spec(u, up)) xs++;
      if (c <= C_INF && w != iref(u, up)) xi++;
      { float f = bf(u); if (fb(up ? ceilf(f) : floorf(f)) != w) host[c]++; }
      n++;
    } while (++u != 0u);
    int ok = (n == 4294967296ull) && (xs == 0) && (xi == 0) && (ref[0] == 0);
    for (int c = 0; c < NC; c++) {
      ok = ok && (ncls[c] == want_class[c]) && (mis[c] == want_mis[PLANT][up][c]) && (a4[c] == want_a4[PLANT][up][c]);
      if (!up) ok = ok && (wid[c] == want_wid[PLANT][c]);
    }
    for (int k = 1; k <= 4; k++) ok = ok && (ref[k] == want_ref[PLANT][up][k - 1]);
    ok_all &= ok;
    printf("%s inputs %llu\n  caller vs spec32, all 32 bits:", up ? "ceil32" : "floor32", (unsigned long long)n);
    for (int c = 0; c < NC; c++)
      printf(" %s %llu/%llu", cname[c], (unsigned long long)mis[c], (unsigned long long)ncls[c]);
    printf("\n  refusals R1 %llu R2 %llu R3 %llu R4 %llu other %llu\n", (unsigned long long)ref[1],
           (unsigned long long)ref[2], (unsigned long long)ref[3], (unsigned long long)ref[4],
           (unsigned long long)ref[0]);
    printf("  caller vs A4 path:");
    for (int c = 0; c < NC; c++) printf(" %s %llu", cname[c], (unsigned long long)a4[c]);
    if (!up) {
      printf("\n  widening vs (double)f, all 64 bits:");
      for (int c = 0; c < NC; c++) printf(" %s %llu", cname[c], (unsigned long long)wid[c]);
    }
    printf("\n  spec32 vs spec(): %llu | spec32 vs iref (non-NaN): %llu | %s\n", (unsigned long long)xs,
           (unsigned long long)xi, ok ? "as fixed" : "NOT AS FIXED");
    for (int c = 0; c < NC; c++) if (has[c]) printf("  first %s mismatch at 0x%08x\n", cname[c], first[c]);
    printf("  OBSERVED (no verdict): host %s vs spec32:", up ? "ceilf " : "floorf");
    for (int c = 0; c < NC; c++) printf(" %s %llu", cname[c], (unsigned long long)host[c]);
    printf("\n");
  }
  static const uint32_t pl[] = { 0x000001u, 0x000002u, 0x155555u, 0x2AAAAAu, 0x3FFFFFu, 0x200000u, 0x000000u };
  printf("  OBSERVED NaN table: input, function -> caller (its code) | spec32 | A4 path | host floorf or ceilf\n");
  for (int s = 0; s < 2; s++) for (int q = 0; q < 2; q++) for (unsigned i = 0; i < sizeof pl / sizeof pl[0]; i++) {
    if (!q && pl[i] == 0u) continue;             /* that pattern is an infinity */
    uint32_t u = ((uint32_t)s << 31) | 0x7F800000u | ((uint32_t)q << 22) | pl[i];
    float f = bf(u);
    for (int up = 0; up < 2; up++) {
      uint32_t o = 0;
      int why = caller(u, up, &o);
      printf("  0x%08x %s%s %s -> 0x%08x (%d) | 0x%08x | 0x%08x | 0x%08x\n", u, s ? "-" : "+", q ? "qNaN" : "sNaN",
             up ? "ceil32 " : "floor32", o, why, spec32(up, u), a4path(u, up), fb(up ? ceilf(f) : floorf(f)));
    }
  }
  printf("%s (PLANT=%d)\n", ok_all ? "IB32 BUILD AS FIXED" : "IB32 BUILD NOT AS FIXED", PLANT);
  return ok_all ? 0 : 1;
}
