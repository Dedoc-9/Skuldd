/* dot32.h (UNPROVED scratch): the exact dot product of binary32 vectors, rounded once, in unsigned 32-bit words.
   Rulings TN-1 (a) and TN-2 (a) of 2026-12-23. By the lead (Claude Opus 5.6). RULES-dot32.md says what it gives and
   what the 75 words hold; it was hashed before this text was written. One text for C99 and for HLSL.

   HOW TO USE IT. Define D32_N, the count of terms of the WHOLE sum, before this file is included: 0 to 65535. If a sum
   is split into parts that are joined, D32_N counts the terms of all the parts together; the text cannot check that.
     d32_acc s = d32_zero();
     for each term:  s = d32_add(s, d32_term(x, y));       x and y are bit patterns
     result = d32_round(s);                                a bit pattern
   d32_join(a, b) joins two parts. A caller with many threads adds the four pieces of d32_term to shared words itself:
   word d32_base(t) + 0, 1, 2, 3 gets t.p0, t.p1, t.p2, t.p3, and word 74 gets t.bad.

   It is not the usual treatment of infinities: an infinity or a NaN in any input gives 0x7FC00000. */
#ifndef D32_H
#define D32_H
#ifndef D32_N
#error "dot32: D32_N, the count of terms of the whole sum, is missing"
#elif D32_N > 65535 || D32_N < 0
#error "dot32: D32_N must be from 0 to 65535"
#endif

#ifdef __HLSL_VERSION
#define D32_FN
typedef uint d32_u;
#else
#include <stdint.h>
#define D32_FN static inline
typedef uint32_t d32_u;
#endif

#define D32_COLS 37u      /* the columns of one sign */
#define D32_BAD 74u       /* the word that counts terms with a bad input */
#define D32_WORDS 75u

struct d32_acc { d32_u w[75]; };
struct d32_piece { d32_u bad; d32_u neg; d32_u col; d32_u p0; d32_u p1; d32_u p2; d32_u p3; };
struct d32_dig { d32_u d[39]; };      /* 37 digits of 16 bits, then two that stay 0 */
#ifndef __HLSL_VERSION
typedef struct d32_acc d32_acc;
typedef struct d32_piece d32_piece;
typedef struct d32_dig d32_dig;
#endif

D32_FN d32_acc d32_zero() {
  d32_acc r;
  d32_u i;
  for (i = 0u; i < D32_WORDS; i++) { r.w[i] = 0u; }
  return r;
}

/* one term: the 16-bit digits of the size of x times y, in units of 2^-298, and the column of the first one */
D32_FN d32_piece d32_term(d32_u x, d32_u y) {
  d32_piece r;
  d32_u ex = (x >> 23) & 255u;
  d32_u ey = (y >> 23) & 255u;
  r.neg = (x ^ y) >> 31;
  r.bad = 0u; r.col = 0u; r.p0 = 0u; r.p1 = 0u; r.p2 = 0u; r.p3 = 0u;
  if (ex == 255u || ey == 255u) {
    r.bad = 1u;
  } else {
    d32_u nx = (ex != 0u) ? 1u : 0u;
    d32_u ny = (ey != 0u) ? 1u : 0u;
    d32_u mx = (x & 0x7FFFFFu) | (nx << 23);
    d32_u my = (y & 0x7FFFFFu) | (ny << 23);
    d32_u s = (ex - nx) + (ey - ny);                  /* 0 to 506 */
    d32_u xl = mx & 0xFFFFu;
    d32_u xh = mx >> 16;
    d32_u yl = my & 0xFFFFu;
    d32_u yh = my >> 16;
    d32_u a = xl * yl;
    d32_u b = (a >> 16) + (xl * yh + xh * yl);
    d32_u l0 = a & 0xFFFFu;
    d32_u l1 = b & 0xFFFFu;
    d32_u l2 = (b >> 16) + xh * yh;                   /* below 2^16: the product is below 2^48 */
    d32_u n = s & 15u;
    d32_u m = 16u - n;                                /* 1 to 16 */
    r.col = s >> 4;                                   /* 0 to 31 */
    r.p0 = (l0 << n) & 0xFFFFu;
    r.p1 = ((l1 << n) & 0xFFFFu) | (l0 >> m);
    r.p2 = ((l2 << n) & 0xFFFFu) | (l1 >> m);
    r.p3 = l2 >> m;
  }
  return r;
}

D32_FN d32_u d32_base(d32_piece t) {
  return t.neg * D32_COLS + t.col;
}

D32_FN d32_acc d32_add(d32_acc s, d32_piece t) {
  d32_u k = d32_base(t);
  s.w[k] = s.w[k] + t.p0;
  s.w[k + 1u] = s.w[k + 1u] + t.p1;
  s.w[k + 2u] = s.w[k + 2u] + t.p2;
  s.w[k + 3u] = s.w[k + 3u] + t.p3;
  s.w[D32_BAD] = s.w[D32_BAD] + t.bad;
  return s;
}

D32_FN d32_acc d32_join(d32_acc a, d32_acc b) {
  d32_u i;
  for (i = 0u; i < D32_WORDS; i++) { a.w[i] = a.w[i] + b.w[i]; }
  return a;
}

/* the 37 columns from word k on as 16-bit digits: the only carry that is ever made */
D32_FN d32_dig d32_carry(d32_acc s, d32_u k) {
  d32_dig r;
  d32_u c = 0u;
  d32_u i;
  for (i = 0u; i < D32_COLS; i++) {
    d32_u v = s.w[k + i] + c;                         /* at most 65535 * 65535 + 65535 */
    r.d[i] = v & 0xFFFFu;
    c = v >> 16;
  }
  r.d[37] = 0u;
  r.d[38] = 0u;
  return r;
}

/* the number of bits of a digit from 1 to 65535 */
D32_FN d32_u d32_bits(d32_u v) {
  d32_u n = 1u;
  if (v >= 256u) { n = n + 8u; v = v >> 8; }
  if (v >= 16u) { n = n + 4u; v = v >> 4; }
  if (v >= 4u) { n = n + 2u; v = v >> 2; }
  if (v >= 2u) { n = n + 1u; }
  return n;
}

/* the one rounding: to nearest, a tie to even */
D32_FN d32_u d32_round(d32_acc s) {
  d32_u res = 0u;                                     /* an exact zero is +0 */
  if (s.w[D32_BAD] != 0u) {
    res = 0x7FC00000u;
  } else {
    d32_dig a = d32_carry(s, 0u);
    d32_dig b = d32_carry(s, D32_COLS);
    d32_dig z;
    d32_u diff = 0u;
    d32_u neg = 0u;
    d32_u i;
    for (i = 0u; i < D32_COLS; i++) {                 /* the highest digit that differs decides */
      if (a.d[i] != b.d[i]) { diff = 1u; neg = (a.d[i] < b.d[i]) ? 1u : 0u; }
    }
    if (diff != 0u) {
      d32_u out1 = 0u;                                /* what is borrowed */
      d32_u top = 0u;
      d32_u len;
      z.d[37] = 0u;
      z.d[38] = 0u;
      for (i = 0u; i < D32_COLS; i++) {
        d32_u big = (neg != 0u) ? b.d[i] : a.d[i];
        d32_u sml = (neg != 0u) ? a.d[i] : b.d[i];
        d32_u t = (65536u + big) - (sml + out1);
        z.d[i] = t & 0xFFFFu;
        out1 = 1u - (t >> 16);
        if (z.d[i] != 0u) { top = i; }
      }
      len = 16u * top + d32_bits(z.d[top]);           /* the size is from 2^(len-1) on, in units */
      if (len > 426u) {
        res = (neg << 31) | 0x7F800000u;              /* 2^128 or more */
      } else {
        d32_u low = (len > 173u) ? (len - 24u) : 149u;    /* the lowest bit that is kept */
        d32_u j = low >> 4;
        d32_u n = low & 15u;
        d32_u rb = low - 1u;           /* the first bit that is dropped */
        d32_u hj = rb >> 4;
        d32_u hn = rb & 15u;
        d32_u lost;
        d32_u m = (z.d[j] >> n) | (z.d[j + 1u] << (16u - n));
        d32_u up;
        if (n > 8u) { m = m | (z.d[j + 2u] << (32u - n)); }
        lost = z.d[hj] & ((1u << hn) - 1u);
        for (i = 0u; i < D32_COLS; i++) {
          if (i < hj) { lost = lost | z.d[i]; }
        }
        up = ((z.d[hj] >> hn) & 1u) & (((lost != 0u) ? 1u : 0u) | (m & 1u));
        res = (neg << 31) | (((low - 149u) << 23) + (m + up));
      }
    }
  }
  return res;
}
#endif
